`timescale 1ns / 1ps
module Register_File(
	input clock,
	input reset,
	input [4:0] Read_Addr_1,
	input [4:0] Read_Addr_2,
	input [4:0] Write_Addr,
	input [31:0] Write_Data,
	input Reg_Write,
	output [31:0] Read_Data_1,
	output [31:0] Read_Data_2
);
	
	reg [31:0] Registers [31:0];
	assign Read_Data_1 = Registers[Read_Addr_1];
	assign Read_Data_2 = Registers[Read_Addr_2];

	always @(posedge clock) begin
		if (reset) begin: Reset_Block
			integer i;
			for (i = 0; i < 32; i = i + 1) begin
				Registers[i] <= i;
			end
		end else begin
			if (Reg_Write) begin
				Registers[Write_Addr] <= Write_Data;
			end
		end
	end
endmodule
