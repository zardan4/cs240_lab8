module top(
	input logic clk, reset,
	output logic [31:0] WriteData, DataAdr,
	output logic MemWrite
);
	logic [31:0] PC, Instr, ReadData;

	ss_cpu cpu(clk, reset, Instr, ReadData, PC, MemWrite, DataAdr, WriteData);
	imem imem(PC, Instr);
	dmem dmem(clk, MemWrite, DataAdr, WriteData, ReadData);
endmodule
