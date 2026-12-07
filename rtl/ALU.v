`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date:    13:39:36 12/03/2025 
// Design Name: 
// Module Name:    ALU 
// Project Name: 
// Target Devices: 
// Tool versions: 
// Description: 
//
// Dependencies: 
//
// Revision: 
// Revision 0.01 - File Created
// Additional Comments: 
//
//////////////////////////////////////////////////////////////////////////////////
module ALU(
	input [31:0] A,
	input [31:0] B,
	input [5:0] Function,
	input [4:0] Shamnt,
	output reg [31:0] Result,
	output reg Err,
	output Zero
);

	//R-Type Instructions.
	localparam Add	= 6'b100000;	//Result = A + B (Signed)
	localparam Sub	= 6'b100001;	//Result = A - B (Signed)
	localparam And	= 6'b101000;	//Result = A & B
	localparam Or	= 6'b101001;	//Result = A | B
	localparam Shl	= 6'b101100;	//Result = A << Shamnt
	localparam Shr	= 6'b101101;	//Result = A >> Shamnt
	localparam Shra= 6'b101110;	//Result = A >>> Shamnt
	localparam Rot	= 6'b101111;	//Result = {A[0],A[31:1]}
	localparam Xor	= 6'b101010;	//Result = A ^ B
	localparam Xnor= 6'b101011;	//Result = ~(A ^ B)
	localparam Slt	= 6'b100101;	//Result = (A < B) ? 32'h00000001 : 32'h00000000;
	
	always @(*) begin
		Result = 0;
		Err = 0;
		case (Function)
			Add: begin	//Overflow only occurs when the sum of two same-sign numbers cause a result of different sign
				Result = A + B;
				Err = (A[31] == B[31]) && (Result[31] != A[31]);	//4bit example: A = 0111 (7) + B = 0001 (1) => Result = 1000 (-8) #
			end
			
			Sub: begin //Overflow only occurs when the sub of two different-sign numbers cause a result with a different sign than the first number
				Result = A - B;
				Err = (A[31] != B[31]) && (Result[31] != A[31]);	//4bit example: A = 1000 (-8) - B = 0001 (1) => Result = 0111 (7) #
			end
			
			And: begin
				Result = A & B;
				Err = 0;
			end
			
			Or: begin
				Result = A | B;
				Err = 0;
			end
			
			Shl: begin
				Result = A << Shamnt;
				Err = 0;
			end
			
			Shr: begin
				Result = A >> Shamnt;
				Err = 0;	//Error will never happen because Shamnt is restricted to 5 bits (0-31)
			end
			
			Shra: begin
				Result = A >>> Shamnt;
				Err = 0;	//Error will never happen because Shamnt is restricted to 5 bits (0-31)
			end
			
			Rot: begin
				Err = 0;	//Error will never happen because Shamnt is restricted to 5 bits (0-31)
				Result = {A[0],A[31:1]};
			end
			
			Xor: begin
				Result = A ^ B;
				Err = 0;
			end
			
			Xnor: begin
				Result = ~(A ^ B);
				Err = 0;
			end
			
			Slt: begin
				Result = (A < B) ? 32'h00000001:32'h00000000;
				Err = 0;
			end
		endcase
	end
	assign Zero = (Result == 0);
endmodule
