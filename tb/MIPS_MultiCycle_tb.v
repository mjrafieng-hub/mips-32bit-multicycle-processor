`timescale 1ns / 1ps
module MIPS_MultiCycle_tb;

	reg clock;
	reg reset;

	wire [31:0] Mem_in;
	wire [31:0] Mem_out;
	wire [31:0] Instruction_out;
	wire [31:0] ALU_out;
	wire [9:0] PC_out;
	wire [3:0] CurrentState_Out;
	wire [3:0] NextState_Out;

	MIPS_MultiCycle uut (
		.clock(clock), 
		.reset(reset), 
		.Mem_in(Mem_in), 
		.Mem_out(Mem_out), 
		.Instruction_out(Instruction_out), 
		.ALU_out(ALU_out), 
		.PC_out(PC_out), 
		.CurrentState_Out(CurrentState_Out), 
		.NextState_Out(NextState_Out)
	);
	always begin
	#25 clock = ~clock;
	end
	
	initial begin
		clock = 0;
		reset = 1;
		#100;
		reset = 0;
	end
      
endmodule

