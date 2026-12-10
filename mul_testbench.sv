`timescale 1ns/1ps

module multiplication_testbench();
	int N = 5;

    logic clk, reset;
    logic [31:0] WriteData, DataAdr;
    logic MemWrite;
    logic signed [63:0] expected, actual;

    top dut(clk, reset, WriteData, DataAdr, MemWrite);

    initial begin
        reset <= 1; #22; reset <= 0;
    end

    always begin
        clk <= 1; #5; clk <= 0; #5;
    end

    initial begin
        #30000; // Allow time for five full-width products.
        $fatal(1, "FAIL: Program did not reach the final instruction");
    end

    initial begin
        $dumpfile("multiplication.vcd");
        $dumpvars(0, dut);
		
		// wait until the program execution has completed and resume on the
		// very next negedge 
        wait (dut.Instr === 32'h0000006f); // done: jal x0, done
        @(negedge clk);

        // check qword result at 2*N + 2*i where i is the first pointer and N+i is the
		// second array pointer
        for (int i = 0; i < N; i++) begin
            expected = $signed(dut.dmem.RAM[i]) * $signed(dut.dmem.RAM[N+i]);
            actual = {dut.dmem.RAM[2*N + 2*i + 1], dut.dmem.RAM[2*N + 2*i]};
            if (actual !== expected)
                $fatal(1, "FAIL: [%0d]: expected %0d, got %0d", i+1, expected, actual);
            $display("[%0d]: %0d", i+1, actual);
        end
        $display("PASS: all %0d products matched", N);
        $finish;
    end
endmodule
