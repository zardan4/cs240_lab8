module controlunit (
	input logic [6:0] op,
	input logic [2:0] funct3,
	input logic funct7b5,
	input logic Zero,
	input logic Sign,
	input logic Overflow,
	output logic [1:0] ResultSrc,
	output logic MemWrite,
	output logic PCSrc, ALUSrc,
	output logic RegWrite, Jump,
	output logic [1:0] ImmSrc,
	output logic [2:0] ALUControl
);
	logic [1:0] ALUOp;
	logic Branch;
	logic BranchConditionMet;

	maindec md(op, ResultSrc, MemWrite, Branch,	ALUSrc, RegWrite, Jump, ImmSrc, ALUOp);
	aludec ad(op[5], funct3, funct7b5, ALUOp, ALUControl);

	always_comb begin
		case (funct3)
			3'b00: BranchConditionMet = Zero; // beq
			3'b001: BranchConditionMet = !Zero; // bne 
			3'b100: BranchConditionMet =  Overflow ^ Sign; // blt
			default: BranchConditionMet = 0;
		endcase
	end

	assign PCSrc = Branch & BranchConditionMet | Jump;

endmodule
