// design/Controller.sv
`timescale 1ns / 1ps

module Controller (
    //Input
    input logic [6:0] Opcode,
    //7-bit opcode field from the instruction

    //Outputs
    output logic ALUSrc,
    //0: The second ALU operand comes from the second register file output (Read data 2); 
    //1: The second ALU operand is the sign-extended, lower 16 bits of the instruction.
    output logic MemtoReg,
    //0: The value fed to the register Write data input comes from the ALU.
    //1: The value fed to the register Write data input comes from the data memory.
    output logic RegWrite, //The register on the Write register input is written with the value on the Write data input 
    output logic MemRead,  //Data memory contents designated by the address input are put on the Read data output
    output logic MemWrite, //Data memory contents designated by the address input are replaced by the value on the Write data input.
    output logic [1:0] ALUOp,  //00: LW/SW; 01:Branch; 10: Rtype
    output logic Branch  //0: branch is not taken; 1: branch is taken
);

  // Definições de opcodes RISC-V
  localparam logic [6:0] R_TYPE  = 7'b0110011;  // ADD, SUB, SLT, XOR, OR, AND, SLL, SRL, SRA
  localparam logic [6:0] I_TYPE  = 7'b0010011;  // ADDI, SLTI, SLTIU, XORI, ORI, ANDI, SLLI, SRLI, SRAI
  localparam logic [6:0] LW      = 7'b0000011;  // LB, LH, LW, LBU, LHU
  localparam logic [6:0] SW      = 7'b0100011;  // SB, SH, SW
  localparam logic [6:0] BR      = 7'b1100011;  // BEQ, BNE, BLT, BGE
  localparam logic [6:0] JAL     = 7'b1101111;  // JAL
  localparam logic [6:0] JALR    = 7'b1100111;  // JALR

  always_comb begin
    // Valores padrão
    ALUSrc = 1'b0;
    MemtoReg = 1'b0;
    RegWrite = 1'b0;
    MemRead = 1'b0;
    MemWrite = 1'b0;
    ALUOp = 2'b00;
    Branch = 1'b0;

    case (Opcode)
      R_TYPE: begin  // Instruções tipo R: ADD, SUB, SLT, XOR, OR, AND
        RegWrite = 1'b1;
        ALUOp = 2'b10;  // Modo R-type/I-type no ALUController
      end

      I_TYPE: begin  // Instruções tipo I aritméticas/lógicas/imediatas (ADDI, SLTI, SLLI, SRLI, SRAI, ...)
        ALUSrc = 1'b1;   // segundo operando vem do imediato
        RegWrite = 1'b1; // escreve no registrador destino
        MemtoReg = 1'b0; // resultado vem da ALU
        ALUOp = 2'b10;   // mesmo modo de decodificação da ALU que R-type
      end
      
      LW: begin      // loads
        ALUSrc = 1'b1;
        MemtoReg = 1'b1;
        RegWrite = 1'b1;
        MemRead = 1'b1;
        ALUOp = 2'b00;  // ADD para cálculo de endereço
      end
      
      SW: begin      // stores
        ALUSrc = 1'b1;
        MemWrite = 1'b1;
        ALUOp = 2'b00;  // ADD para cálculo de endereço
      end
      
      BR: begin      // branches
        ALUOp = 2'b01;  // Modo branch no ALUController
        Branch = 1'b1;
      end

      JAL: begin      // jmp e link
        RegWrite = 1'b1;
        MemtoReg = 1'b0;
      end

      JALR: begin     // jmp e link
        ALUSrc   = 1'b1;   
        RegWrite = 1'b1;   
        MemtoReg = 1'b0;   
        ALUOp    = 2'b00; 
      end
      
      default: begin // Instrução não reconhecida
        // Todos os sinais permanecem em 0 (safe state)
      end
    endcase
  end
endmodule