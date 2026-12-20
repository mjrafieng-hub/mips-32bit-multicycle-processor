`timescale 1ns / 1ps
module Control_Unit(
    input clock,
	input reset,
	input [5:0] Opcode,
    output reg PCWrite,
	output reg Branch,
	output reg BranchNotEqual,
	output reg IorD,
	output reg MemWrite,
	output reg IRWrite,
    output reg RegSrc1,
	output reg RegWrite,
    output reg ALUSrcA,
    output reg [1:0] RegDst,
	output reg [1:0] RegWriteData,
	output reg [1:0] ALUSrcB,
	output reg [1:0] PCSource,
    output reg [5:0] ALUOp,
    output [3:0] CurrentState_Out, NextState_Out
);
    localparam [3:0] 
							S0 = 4'd0, //fetch
							S1 = 4'd1, //decode
							S2 = 4'd2, //lw,sw address
							S3 = 4'd3, //lw memory read 
							S4 = 4'd4, //lw write back 
							S5 = 4'd5, // sw memory write 
                            S6 = 4'd6, // r_type execute 
							S7 = 4'd7, // write back 
							S8 = 4'd8, //bne 
							S9 = 4'd9, // i_type exe
							S10 = 4'd10, // i_type wb
							S11 = 4'd11, //J
                            S12 = 4'd12, //beq
                            S13 = 4'd13, //jal
                            S14 = 4'd14; //jr
localparam [5:0]
        OP_R    = 6'b000000,
        OP_ADDI = 6'b110000,
        OP_ANDI = 6'b111000, // *
        OP_ORI  = 6'b111001, // *
        OP_SLTI = 6'b110101, // *
        OP_LW   = 6'b011000,
        OP_SW   = 6'b011001,
        OP_BEQ  = 6'b011100, // *
        OP_BNE  = 6'b011101,
        OP_J    = 6'b011110,
        OP_JAL  = 6'b011010, // *
        OP_JR   = 6'b011011; // *
	 
	 reg [3:0] state, next_state;
    assign CurrentState_Out = state;
    assign NextState_Out = next_state;

    always @(posedge clock) begin
        if (reset) state <= S0;
        else       state <= next_state;
    end


    always @(*) begin
        PCWrite = 1'b0;
        Branch = 1'b0;
        BranchNotEqual = 1'b0;
        IorD = 1'b0;
        MemWrite = 1'b0;
        IRWrite = 1'b0;
        RegSrc1 = 1'b0;
        RegWrite = 1'b0;
        ALUSrcA = 1'b0;
        RegDst = 2'b00;
        RegWriteData = 2'b00;
        ALUSrcB = 2'b00;
        PCSource = 2'b00;
        ALUOp = 6'b100000;
        next_state = S0;

        if (!reset) begin
            case (state)
                S0: begin // fetch
                    IorD = 1'b0;
                    IRWrite = 1'b1;
                    ALUSrcA = 1'b0;
                    ALUSrcB = 2'b01;
                    ALUOp = 6'b100000;
                    PCSource = 2'b00;
                    PCWrite = 1'b1;
                    next_state = S1;
                end
                
                S1: begin // decode
                    ALUSrcA = 1'b0;
                    ALUSrcB = 2'b10;
                    ALUOp = 6'b100000;
                    case (Opcode)
                        OP_LW, OP_SW: next_state = S2;
                        OP_R:         next_state = S6;
                        OP_BNE:       next_state = S8;
                        OP_ADDI,
                        OP_ANDI,
                        OP_ORI,
                        OP_SLTI:      next_state = S9;
                        OP_J:         next_state = S11;
                        OP_BEQ:       next_state = S12;
                        OP_JAL:       next_state = S13;
                        OP_JR:        next_state = S14;
                        default:      next_state = S0;
                    endcase
                end

                S2: begin //lw,sw address
                    ALUSrcA = 1'b1;
                    ALUSrcB = 2'b10;
                    ALUOp = 6'b100000;
                    case (Opcode)
                        OP_LW:   next_state = S3;
                        OP_SW:   next_state = S5;
                        default: next_state = S0;
                    endcase
                end

                S3: begin //lw memory read
                    IorD = 1'b1;
                    next_state = S4;
                end

                S4: begin //lw write back
                    RegDst = 2'b00;
                    RegWriteData = 2'b01;
                    RegWrite = 1'b1;
                    next_state = S0;
                end

                S5: begin // sw memory write
                    IorD = 1'b1;
                    MemWrite = 1'b1;
                    next_state = S0;
                end

                S6: begin // r_type execute
                    ALUSrcA = 1'b1;
                    ALUSrcB = 2'b00;
                    ALUOp = 6'b000000;
                    next_state = S7;
                end

                S7: begin //r_type write back
                    RegDst = 2'b01;
                    RegWriteData = 2'b00;
                    RegWrite = 1'b1;
                    next_state = S0;
                end

                S8: begin //bne
                    ALUSrcA = 1'b1;
                    ALUSrcB = 2'b00;
                    ALUOp = 6'b100001;
                    PCSource = 2'b01;
                    BranchNotEqual = 1'b1;
                    next_state = S0;
                end

                S9: begin // i_type exe(ADDI, ANDI, ORI, SLTI)
                    ALUSrcA = 1'b1;
                    ALUSrcB = 2'b10;
                    case (Opcode)
                        OP_ADDI: ALUOp = 6'b100000; // Add
                        OP_ANDI: ALUOp = 6'b101000; // And
                        OP_ORI:  ALUOp = 6'b101001; // Or
                        OP_SLTI: ALUOp = 6'b100101; // Slt
                        default: ALUOp = 6'b100000;
                    endcase
                    next_state = S10;
                end

                S10: begin // i_type wb
                    RegDst = 2'b00;
                    RegWriteData = 2'b00;
                    RegWrite = 1'b1;
                    next_state = S0;
                end

                S11: begin // J
                    PCSource = 2'b10;
                    PCWrite = 1'b1;
                    next_state = S0;
                end

                S12: begin // beq (*)
                    ALUSrcA = 1'b1;
                    ALUSrcB = 2'b00;
                    ALUOp = 6'b100001;
                    PCSource = 2'b01;
                    Branch = 1'b1;
                    next_state = S0;
                end

                S13: begin // jal (*)
                    RegDst = 2'b10;       // r31
                    RegWriteData = 2'b10; // pc (already pc + 1)
                    RegWrite = 1'b1;
                    PCSource = 2'b10;     // jump target
                    PCWrite = 1'b1;
                    next_state = S0;
                end

                S14: begin // jr (*)
                    RegSrc1 = 1'b1;       // r31
                    PCSource = 2'b11;     // read_Data_1
                    PCWrite = 1'b1;
                    next_state = S0;
                end

                default: next_state = S0;
            endcase
        end
    end
endmodule
