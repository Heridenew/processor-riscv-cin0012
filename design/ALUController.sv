`timescale 1ns / 1ps

module ALUController (
    //Inputs
    input logic [1:0] ALUOp,  // 2-bit opcode field from the Controller--00: LW/SW/AUIPC; 01:Branch; 10: Rtype/Itype; 11:JAL/LUI
    input logic [6:0] Funct7,  // bits 25 to 31 of the instruction
    input logic [2:0] Funct3,  // bits 12 to 14 of the instruction

    //Output
    output logic [3:0] Operation  // operation selection for ALU
);

  localparam logic [3:0] OP_AND = 4'b0000;
  localparam logic [3:0] OP_OR  = 4'b0001;
  localparam logic [3:0] OP_ADD = 4'b0010;
  localparam logic [3:0] OP_SUB = 4'b0011;
  localparam logic [3:0] OP_SLT = 4'b0100;
  localparam logic [3:0] OP_XOR = 4'b0101;
  localparam logic [3:0] OP_SLL = 4'b0110;
  localparam logic [3:0] OP_SRL = 4'b0111;
  localparam logic [3:0] OP_SRA = 4'b1000;
  localparam logic [3:0] OP_EQ  = 4'b1001;

  always_comb begin
    Operation = OP_ADD;

    unique case (ALUOp)
      2'b00: Operation = OP_ADD;  // LW/SW/AUIPC (só soma endereço ou imediato)
      2'b01: begin
        // escolhe operação da ALU de acordo com funct3
        // BEQ/BNE usa igualdade, blt/bge usa comparação signed <
        unique case (Funct3)
          3'b000, 3'b001: Operation = OP_EQ;  // BEQ / BNE
          3'b100, 3'b101: Operation = OP_SLT; // BLT / BGE
          default:        Operation = OP_EQ;
        endcase
      end
      2'b10: begin // aritméticas, lógicas e shift compartilham a mesma decodificação
        unique case (Funct3)
          3'b000: Operation = (Funct7 == 7'b0100000) ? OP_SUB : OP_ADD;  // SUB vs ADD / ADDI
          3'b001: Operation = OP_SLL;  // SLL / SLLI
          3'b010: Operation = OP_SLT;  // SLT / SLTI
          3'b100: Operation = OP_XOR;  // XOR / XORI
          3'b101: Operation = (Funct7 == 7'b0100000) ? OP_SRA : OP_SRL;  // SRA/SRAI vs SRL/SRLI
          3'b110: Operation = OP_OR;   // OR / ORI
          3'b111: Operation = OP_AND;  // AND / ANDI
          default: Operation = OP_ADD;
        endcase
      end
      default: Operation = OP_ADD;
    endcase
  end
endmodule
