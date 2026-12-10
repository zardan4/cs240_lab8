module ss_cpu (
	input logic clk, reset,
	input logic [31:0] Instr,
	input logic [31:0] ReadData,
	output logic [31:0] PC,
	output logic MemWrite,
	output logic [31:0] ALUResult, WriteData
);
	logic ALUSrc, RegWrite, Jump, Zero, Sign, Overflow;
	logic [1:0] ResultSrc, ImmSrc;
	logic [2:0] ALUControl;

	controlunit c(Instr[6:0], Instr[14:12], Instr[30], Zero, Sign, Overflow, ResultSrc, MemWrite, PCSrc, ALUSrc, RegWrite, Jump, ImmSrc, ALUControl);
	datapath dp(clk, reset, ResultSrc, PCSrc, ALUSrc, RegWrite, ImmSrc, ALUControl, Zero, Sign, Overflow, PC, Instr, ALUResult, WriteData, ReadData);
endmodule
