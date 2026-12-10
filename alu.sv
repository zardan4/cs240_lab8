module alu (
    input logic [31:0] op1, op2,
    input logic [2:0] control,
    output logic [31:0] res,
    output logic [3:0] flags
);
    logic [31:0] and_res;
    logic [31:0] or_res;
    logic [31:0] sll_res;
    logic [31:0] srl_res;
	logic [31:0] op2_processed;
    logic [31:0] sum;
    logic carry_bit;

    assign and_res = op1 & op2;
    assign or_res = op1 | op2;
	assign sll_res = op1 << op2[4:0];
   	assign srl_res = op1 >> op2[4:0];

    assign op2_processed = (control[0] ? ~op2 : op2);
    assign {carry_bit, sum} = op1 + op2_processed + control[0];
    
    // overflow flag
    assign flags[3] = !control[1] && // the addition or subtraction is being performed
        (
            (!(op1[31] ^ op2[31]) && !control[0]) || // if addition is being performed, signs are equal
            ((op1[31] ^ op2[31]) && control[0]) // if subtraction is being performed, signs are different
        )
        && (sum[31] ^ op1[31]); // first operand and the result have different signs

    // result logic
    always_comb begin

        case (control) 

            3'b000: res = sum;
            3'b001: res = sum;
            3'b010: res = and_res;
            3'b011: res = or_res;
            3'b101: res = 32'(flags[3] ^ sum[31]); // hilarious syntax for zero extension
			3'b110: res = sll_res;
			3'b111: res = srl_res;
            default: res = 32'b0; // not recognized operation

        endcase

    end

    // flags logic
    assign flags[0] = res == 0;
    assign flags[1] = res[31];
    assign flags[2] = carry_bit && !control[1]; // carry bit and the arithmetic operation is being performed
endmodule
