`timescale 1ns / 1ps
module Memory(
	input clock,
	input [9:0] Addr,
	input [31:0] Data_in,
	input wr,	//Write/Read (0: Read, 1: Write)
	output [31:0] Data_out
);

	//(* ram_style = "block" *) 
	reg [31:0] Memory_Cell [0:1023];//Force synthesizer to use FPGA block rams instead of LUT's
	//WARNING: this design will not be implemented on BRAM's even though we specifically told the synthesizer to do so.
	//This is because out memory reading functions must be synchronus for us to be able to implement them on an FPGA's BRAM's.
	assign Data_out = Memory_Cell[Addr];		//Always assign Memory_Cell[Addr] to Data_out.
	
	always @(posedge clock) begin
		if (wr) begin
		// Write the Data_in Memory_Cell[Addr]
		// at the specified address
		Memory_Cell[Addr] <= Data_in;
		end
	end
	
	initial begin: Initialization
		//Fill memory cells.
		//integer i;
		//for (i = 0; i < 1024; i = i + 1) begin :gen_mem
		//	Memory_Cell[i] = i;
		//end
		$readmemb("Data_init.mem", Memory_Cell);	// Fill memory from file.
		//
		//									Assembly Code: Division
		/*Memory_Cell[0] = 32'b110000_00000_00001_0000000001100100;	//addi (R1, R0, 100)
		Memory_Cell[1] = 32'b000000_00000_00001_00100_00000_100000;	//add (R4, R0, R1)
		Memory_Cell[2] = 32'b110000_00000_00010_0000000000001011;	//addi (R2, R0, 11)
		Memory_Cell[3] = 32'b110000_00000_00011_0000000000000000;	//addi (R3, R0, 0)
		Memory_Cell[4] = 32'b110000_00000_00101_0000000000000001;	//addi (R5, R0, 1)
		Memory_Cell[5] = 32'b011100_00010_00000_0000000000001000;	//beq (R2, R0, Exit (8))
		Memory_Cell[6] = 32'b011100_00100_00010_0000000000000101;	//beq (R4, R2, Last_Div (5))
		Memory_Cell[7] = 32'b000000_00100_00010_00101_00000_100101;	//slt (R5, R4, R2)
		Memory_Cell[8] = 32'b011101_00101_00000_0000000000000101;	//bnq (R5, R0, Exit (5))
		Memory_Cell[9] = 32'b000000_00100_00010_00100_00000_100001;	//sub (R4, R4, R2)
		Memory_Cell[10] = 32'b110000_00011_00011_0000000000000001;	//addi (R3, R3, 1)
		Memory_Cell[11] = 32'b011110_00000000000000000000000110;		//j (DIVIDE)
		Memory_Cell[12] = 32'b000000_00100_00010_00100_00000_100001;//sub (R4, R4, R2)
		Memory_Cell[13] = 32'b110000_00011_00011_0000000000000001;	//addi (R3, R3, 1)
		Memory_Cell[14] = 32'b011010_00000000000000000000010001;		//jal (Save)
		Memory_Cell[15] = 32'b011000_00000_01010_0000000000000000;	//lw (R0, R10, 0)
		Memory_Cell[16] = 32'b011000_00000_01011_0000000000000001;	//lw (R0, R11, 1)
		Memory_Cell[17] = 32'b011001_00000_00011_0000000000000000;	//sw (R0, R3, 0)
		Memory_Cell[18] = 32'b011001_00000_00100_0000000000000001;	//sw (R0, R4, 1)
		Memory_Cell[19] = 32'b011011_00000000000000000000000000;		//jr*/
		//				Fill memory with Loop
		//integer i;
		//for (i = 0; i < 1024; i = i + 1) begin
		//	Memory_Cell[i] = 3*i;
		//end
		//				Fill memory via file
		//$readmemb("MIPS_Test_Instruction.mem", Memory_Cell);
		//				Simple test
		//Memory_Cell[0] = 32'b110000_00000_00010_0000000000000001;	//addi (R2, R0, 1) (START)
		//Memory_Cell[1] = 32'b000000_00000_00000_00100_00000_100000;	//add (R4, R0, R0)
		//Memory_Cell[2] = 32'b011100_00010_00000_0000000000000100;	//beq (R2, R0, EXIT)
		//Memory_Cell[3] = 32'b000000_00100_00010_00101_00000_100101;	//slt (R5, R4, R2)
		//Memory_Cell[4] = 32'b011101_00101_00000_0000000000000010;	//bnq (R5, R0, EXIT)
		//Memory_Cell[5] = 32'b000000_00100_00010_00100_00000_100001;	//sub (R4, R4, R2)
		//Memory_Cell[6] = 32'b011110_00000000000000000000000000;		//j (START)
		//Memory_Cell[7] = 32'b011010_00000000000000000000001001;		//jal (Save) (EXIT)
		//Memory_Cell[8] = 32'b011000_00000_01010_0000000000001011;	//lw (R0, R10, 11)
		//Memory_Cell[9] = 32'b011001_00000_00011_0000000000001011;	//sw (R0, R3, 11) (SAVE)
		//Memory_Cell[10] = 32'b011011_00000000000000000000000000;		//jr
		//				Test in Lab
		/*Memory_Cell[0] = 32'b110000_00000_00100_0000000000000001;	//addi	(R4, R0, 1)
		Memory_Cell[1] = 32'b110000_00000_00101_0000000000000011;	//addi	(R5, R0, 3)
		Memory_Cell[2] = 32'b110000_00000_00110_0000000000000011;	//addi	(R6, R0, 3)
		Memory_Cell[3] = 32'b000000_00101_00100_00101_00000_100001;	//sub		(R5, R5, R4)
		Memory_Cell[4] = 32'b011001_00000_00101_0000000000001011;	//sw		(R5, 11, R0)
		Memory_Cell[5] = 32'b011000_00000_00111_0000000000001011;	//lw		(R7, R0, 11)
		Memory_Cell[6] = 32'b110000_00111_00111_0000000000000000;	//addi	(R7, R7, 0)
		Memory_Cell[7] = 32'b000000_00110_00100_00110_00000_100001;	//sub		(R6, R6, R4)
		Memory_Cell[8] = 32'b011101_00000_00110_1111111111111010;	//bnq		(R6, R0, sub)
		Memory_Cell[9] = 32'b011110_00000000000000000000000000;		//j		(MEM_CELL[0])	//Start over
		Memory_Cell[10] = 32'h00000000;
		Memory_Cell[11] = 32'h00000000;*/
	end
endmodule
