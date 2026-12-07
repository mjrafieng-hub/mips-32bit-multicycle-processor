`timescale 1ns / 1ps
module MIPS_MultiCycle(
	input clock,
	input reset,
	output [31:0] Mem_in,
	output [31:0] Mem_out,
	output [31:0] Instruction_out,
	output [31:0] ALU_out,
	output [9:0] PC_out,
	output [3:0] CurrentState_Out,
	output [3:0] NextState_Out
);
	wire [5:0] Opcode_Out;
	wire PCWrite_Flag;
	wire Branch_Flag;
	wire BranchNotEqual_Flag;
	wire IorD_Flag;
	wire MemWrite_Flag;
	wire IRWrite_Flag;
	wire RegSrc1_Flag;
	wire [1:0] RegDst_Switch;
	wire [1:0] RegWriteData_Switch;
	wire RegWrite_Flag;
	wire ALUSrcA_Flag;
	wire [1:0] ALUSrcB_Switch;
	wire [5:0] ALU_Function;
	wire [1:0] PCSource_Switch;
	
	Data_Path DataPath (
	.clock(clock), 
	.reset(reset), 
	.PCWrite(PCWrite_Flag), 
	.Branch(Branch_Flag), 
	.BranchNotEqual(BranchNotEqual_Flag), 
	.IorD(IorD_Flag), 
	.MemWrite(MemWrite_Flag), 
	.IRWrite(IRWrite_Flag), 
	.RegSrc1(RegSrc1_Flag), 
	.RegDst(RegDst_Switch), 
	.RegWriteData(RegWriteData_Switch), 
	.RegWrite(RegWrite_Flag), 
	.ALUSrcA(ALUSrcA_Flag), 
	.ALUSrcB(ALUSrcB_Switch), 
	.ALUOp(ALU_Function), 
	.PCSource(PCSource_Switch), 
	.Opcode(Opcode_Out), 
	.Mem_in(Mem_in), 
	.Mem_out(Mem_out), 
	.Instruction_out(Instruction_out), 
	.ALU_out(ALU_out), 
	.PC_out(PC_out)
	);
	
	Control_Unit ControlUnit (
	.clock(clock), 
	.reset(reset), 
	.Opcode(Opcode_Out), 
	.PCWrite(PCWrite_Flag), 
	.Branch(Branch_Flag), 
	.BranchNotEqual(BranchNotEqual_Flag), 
	.IorD(IorD_Flag), 
	.MemWrite(MemWrite_Flag), 
	.IRWrite(IRWrite_Flag), 
	.RegSrc1(RegSrc1_Flag), 
	.RegWrite(RegWrite_Flag), 
	.ALUSrcA(ALUSrcA_Flag), 
	.RegDst(RegDst_Switch), 
	.RegWriteData(RegWriteData_Switch), 
	.ALUSrcB(ALUSrcB_Switch), 
	.PCSource(PCSource_Switch), 
	.ALUOp(ALU_Function),
	.CurrentState_Out(CurrentState_Out), 
	.NextState_Out(NextState_Out)
	);
	
endmodule
