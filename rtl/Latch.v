`timescale 1ns / 1ps
module Latch(
	input clock,
	input reset,
	input Write,
	input [31:0] Data_in,
	output [31:0] Data_out
);
	reg [31:0] Data;	//Internal register
	
	always @(posedge clock) begin
		if (reset) begin
			Data <= 32'b0;
		end else if (Write) begin	//Only write from input to the internal register when the write signal is 1.
			Data <= Data_in;
		end
	end
	
	assign Data_out = Data;	//Always output the value of the internal register.
	
endmodule
