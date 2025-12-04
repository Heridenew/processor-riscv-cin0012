`timescale 1ns / 1ps

module alu#(
        parameter DATA_WIDTH = 32,
        parameter OPCODE_LENGTH = 4
        )
        (
        input logic [DATA_WIDTH-1:0]    SrcA,
        input logic [DATA_WIDTH-1:0]    SrcB,

        input logic [OPCODE_LENGTH-1:0]    Operation,
        output logic[DATA_WIDTH-1:0] ALUResult
        );
    
        always_comb
        begin
            case(Operation)
            4'b0000:        // AND
                    ALUResult = SrcA & SrcB;
            4'b0001:        // OR
                    ALUResult = SrcA | SrcB;
            4'b0010:        // ADD
                    ALUResult = SrcA + SrcB;
            4'b0011:        // SUB
                    ALUResult = SrcA - SrcB;
            4'b0100:        // SLT (signed)
                    ALUResult = ($signed(SrcA) < $signed(SrcB)) ? 32'd1 : 32'd0;
            4'b0101:        // XOR
                    ALUResult = SrcA ^ SrcB;
            4'b0110:        // SLL (SLL)
                    ALUResult = SrcA << SrcB[4:0];
            4'b0111:        // SRL (SRL)
                    ALUResult = SrcA >> SrcB[4:0];
            4'b1000:        // SRA (SRA)
                    ALUResult = $signed(SrcA) >>> SrcB[4:0];
            4'b1001:        // Equal
                    ALUResult = (SrcA == SrcB) ? 32'd1 : 32'd0;
            default:
                    ALUResult = 0;
            endcase
        end
endmodule

    