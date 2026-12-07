`timescale 1ns / 1ps
module Program_Counter(
	input clock,
	input reset,
	input Write_Enable_Flag,
	input [31:0] PC_in,
	output [31:0] PC_out
);
	reg [31:0] PC;
	always @(posedge clock) begin
		if (reset) begin
			PC <= 0;
		end else if (Write_Enable_Flag) begin
			PC <= PC_in;
		end else begin
			PC <= PC;
		end
	end
	assign PC_out = PC;
endmodule
