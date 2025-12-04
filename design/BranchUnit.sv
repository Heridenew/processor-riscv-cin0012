`timescale 1ns / 1ps

module BranchUnit #(
    parameter PC_W = 9
) (
    input logic [PC_W-1:0] Cur_PC,
    input logic [31:0] Imm,
    input logic Branch,
    input logic [31:0] AluResult,
    input logic [2:0] Funct3,      // tipo de branch 
    output logic [31:0] PC_Imm,
    output logic [31:0] PC_Four,
    output logic [31:0] BrPC,
    output logic PcSel
);

  logic Branch_Sel;
  logic [31:0] PC_Full;

  assign PC_Full = {23'b0, Cur_PC};

  assign PC_Imm = PC_Full + Imm;
  assign PC_Four = PC_Full + 32'b100;

  always_comb begin
    Branch_Sel = 1'b0;

    if (Branch) begin
      unique case (Funct3)
        3'b000: Branch_Sel = (AluResult[0] == 1'b1); // BEQ:  branch se rs1 == rs2
        3'b001: Branch_Sel = (AluResult[0] == 1'b0); // BNE:  branch se rs1 != rs2
        3'b100: Branch_Sel = (AluResult[0] == 1'b1); // BLT:  branch se rs1 <  rs2
        3'b101: Branch_Sel = (AluResult[0] == 1'b0); // BGE:  branch se rs1 >= rs2
        default: Branch_Sel = 1'b0;
      endcase
    end
  end

  assign BrPC = Branch_Sel ? PC_Imm : 32'b0;  // Branch -> PC+Imm   // Otherwise, BrPC value is not important
  assign PcSel = Branch_Sel;  // 1:branch is taken; 0:branch is not taken(choose pc+4)

endmodule
