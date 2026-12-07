`timescale 1ns / 1ps
module Data_Path(
	input clock,
	input reset,
	input PCWrite,							//Comes in from the CU. Goes into PC (BLOCK 1)
	input Branch,							//Comes in from the CU. Used in comb logic for PC_Write_Enable (BLOCK 8)
	input BranchNotEqual,				//Comes in from the CU. Used in comb logic for PC_Write_Enable (BLOCK 8)
	input IorD,								//Comes in from the CU. Used to decide where Memory_Addr_w10 comes from. (BLOCK 1)
	input MemWrite,						//Comes in from the CU. Decides whether to read or write from Memory. (BLOCK 1)
	input IRWrite,							//Comes in from the CU. Decides whether to write to IR Latch or not. (BLOCK 2)
	input RegSrc1,							//Comes in from the CU. Decides input for Register File's Read_Addr1_w5. Added to implement jr. (BLOCK 2)
	input [1:0] RegDst,					//Comes in from the CU. Decides input for Register File's Write_Addr_w5. Extended to implement jal. (BLOCK 2)
	input [1:0] RegWriteData,			//Comes in from the CU. Decides input for Register File's Write_Data_w32. Extended to implement jal. Replaces MemtoReg. (BLOCK 2)
	input RegWrite,						//Comes in from the CU. Decides whether to write to Register File or not. (BLOCK 2)
	input ALUSrcA,							//Comes in from the CU. Decides whether the ALU's A input comes from PC or Register File. (BLOCK 3)
	input [1:0] ALUSrcB,					//Comes in from the CU. Decides for the ALU's B input from 3 (or 4) possible inputs. (BLOCK 3)
	input [5:0] ALUOp,					//Comes in from the CU. Decides the ALU's operation for non R-type instructions. (BLOCK 7)
	input [1:0] PCSource,				//Comes in from the CU. Decides for the PC's next input from 4 possible inputs. (BLOCK 4)
	output [5:0] Opcode,					//Goes into the CU, so it can decide on all the required flag to complete an instruction. (BLOCK 2)
	output [31:0] Mem_in,				//Goes out of the datapath, for testing.
	output [31:0] Mem_out,				//Goes out of the datapath, for testing.
	output [31:0] Instruction_out,	//Goes out of the datapath, for testing.
	output [31:0] ALU_out,				//Goes out of the datapath, for testing.
	output [9:0] PC_out					//Goes out of the datapath, for testing.
);
	assign Opcode = Instruction_w32[31:26];
	assign Mem_in = Memory_Write_Data_w32;
	assign Mem_out = Memory_Out_w32;
	assign Instruction_out = Instruction_w32;
	assign ALU_out = ALU_Result_w32;
	assign PC_out = PC_w32[9:0];
	 
	///////////////////BLOCK 1://////////////////////////
	wire [31:0] PC_Next_w32;				//Assigned to in BLOCK 4
	wire [31:0] PC_w32;
	wire PC_Write_Enable_Flag;				//Assigned to in BLOCK 8
	
	//Instantiate the Program Counter
	Program_Counter P (
	.clock(clock), 
	.reset(reset), 
	.Write_Enable_Flag(PC_Write_Enable_Flag), 
	.PC_in(PC_Next_w32), 
	.PC_out(PC_w32)
	);
	
	wire [9:0] Memory_Addr_w10;
	wire [31:0] Memory_Write_Data_w32;
	wire [31:0] Memory_Out_w32;
	assign Memory_Addr_w10 = (IorD) ? Write_Back_w32[9:0] : PC_w32[9:0];
	assign Memory_Write_Data_w32 = B_Latch_w32;
	//Instantiate the Memory
	Memory M (
	.clock(clock), 
	.Addr(Memory_Addr_w10), 
	.Data_in(Memory_Write_Data_w32), 
	.wr(MemWrite), 
	.Data_out(Memory_Out_w32)
	);
	
	//////////////BLOCK 2:////////////////////////////////
	wire [31:0] Instruction_w32;
	//Instantiate Latch IR
	Latch IR (
	.clock(clock), 
	.reset(reset), 
	.Write(IRWrite), 
	.Data_in(Memory_Out_w32), 
	.Data_out(Instruction_w32)
	);
	
	wire [31:0] MDR_Out_w32;
	//Instantiate Latch MDR
	Latch MDR (
	.clock(clock), 
	.reset(reset), 
	.Write(1'b1), 
	.Data_in(Memory_Out_w32), 
	.Data_out(MDR_Out_w32)
	);
	
	wire [4:0] Read_Addr1_w5;
	wire [4:0] Read_Addr2_w5;
	wire [4:0] Write_Addr_w5;
	wire [31:0] Write_Data_w32;
	wire [31:0] Read_Data1_w32;
	wire [31:0] Read_Data2_w32;
	
	assign Read_Addr1_w5 = (RegSrc1) ? 5'd31 : Instruction_w32[25:21];//If the instruction is Jump Register (RegSrc1 = 1), Choose R31.
	assign Read_Addr2_w5 = Instruction_w32[20:16];
	assign Write_Addr_w5 = (RegDst == 2'b10) ? 5'd31 : ((RegDst == 2'b01) ? Instruction_w32[15:11] : Instruction_w32[20:16]); 	//(3x1MUX)
	assign Write_Data_w32 = (RegWriteData == 2'b10) ? PC_w32 : ((RegWriteData == 2'b01) ? MDR_Out_w32 : Write_Back_w32);			//(3x1MUX)
	//Instantiate the Register File
	Register_File R (
	.clock(clock), 
	.reset(reset), 
	.Read_Addr_1(Read_Addr1_w5), 
	.Read_Addr_2(Read_Addr2_w5), 
	.Write_Addr(Write_Addr_w5), 
	.Write_Data(Write_Data_w32), 
	.Reg_Write(RegWrite), 
	.Read_Data_1(Read_Data1_w32), 
	.Read_Data_2(Read_Data2_w32)
	);
	
	/////////////////////////////BLOCK 3://////////////////////////
	wire [31:0] A_Latch_w32;
	//Instantiate A Latch
	Latch A (
	.clock(clock), 
	.reset(reset), 
	.Write(1'b1), 
	.Data_in(Read_Data1_w32), 
	.Data_out(A_Latch_w32)
	);
	 
	wire [31:0] B_Latch_w32;
	 //Instantiate B Latch
	Latch B (
	.clock(clock), 
	.reset(reset), 
	.Write(1'b1), 
	.Data_in(Read_Data2_w32), 
	.Data_out(B_Latch_w32)
	);
	
	///////////////////////////BLOCK 4://////////////////////////////
	assign PC_Next_w32 = (PCSource == 2'b11) ? Read_Data1_w32 //Jump Register (Choice 3)
								: ((PCSource == 2'b10) ? {PC_w32[31:26],Instruction_w32[25:0]}	//Jump (Choice 2)
								: ((PCSource == 2'b01) ? Write_Back_w32	//Branch Target (Choice 1)
								: ALU_Result_w32));	//PC + 1 (Choice 0)
								
	//////////////////////////BLOCK 5:///////////////////////////////
	wire [31:0] ALU_Input1_w32;
	wire [31:0] ALU_Input2_w32;
	wire [4:0] ALU_Shamnt_w5;
	wire [5:0] ALU_Control_w6;
	wire [31:0] ALU_Result_w32;
	wire Zero_Flag;
	wire Err_Flag;
	
	assign ALU_Input1_w32 = (ALUSrcA) ? A_Latch_w32 : PC_w32;
	assign ALU_Input2_w32 = (ALUSrcB == 2'b10) ? Instruction_Immediate_Signextend_w32
									: ((ALUSrcB == 2'b01) ? 32'h00000001
									: B_Latch_w32);
	assign ALU_Shamnt_w5 = Instruction_w32[10:6];
	
	//Instantiate the ALU
	ALU AL (
	.A(ALU_Input1_w32), 
	.B(ALU_Input2_w32), 
	.Function(ALU_Control_w6), 
	.Shamnt(ALU_Shamnt_w5), 
	.Result(ALU_Result_w32), 
	.Err(Err_Flag), 
	.Zero(Zero_Flag)
	);
	
	wire [31:0] Write_Back_w32;
	//Instantiate the ALUOut Latch
	Latch ALUOut (
    .clock(clock), 
    .reset(reset), 
    .Write(1'b1), 
    .Data_in(ALU_Result_w32), 
    .Data_out(Write_Back_w32)
    );
	 
	 ///////////////////////////////BLOCK 6://///////////////////////////
	wire [15:0] Instruction_Immediate_w16;
	wire [31:0] Instruction_Immediate_Signextend_w32;
	assign Instruction_Immediate_w16 = Instruction_w32[15:0];
	assign Instruction_Immediate_Signextend_w32 = {{16{Instruction_Immediate_w16[15]}},Instruction_Immediate_w16};
	
	////////////////////////////////BLOCK 7://////////////////////////////
	 assign ALU_Control_w6 = (ALUOp == 6'b000000) ? Instruction_w32[5:0] : ALUOp;
	///////////////////////////////BLOCK 8://///////////////////////////
	wire BranchHit_Flag;
	wire BranchNotEqualHit_Flag;
	wire PCWriteCond_Flag;
	assign BranchHit_Flag = Branch && Zero_Flag;
	assign BranchNotEqualHit_Flag = BranchNotEqual && (~Zero_Flag);
	assign PCWriteCond_Flag = BranchHit_Flag | BranchNotEqualHit_Flag;
	assign PC_Write_Enable_Flag = PCWrite | PCWriteCond_Flag;
endmodule
