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
  localparam logic [6:0] R_TYPE  = 7'b0110011;  // ADD, SUB, SLT, XOR, OR, AND
  localparam logic [6:0] I_TYPE  = 7'b0010011;  // ADDI, SLTI, XORI, ORI, ANDI
  localparam logic [6:0] LW      = 7'b0000011;  // LW
  localparam logic [6:0] SW      = 7'b0100011;  // SW
  localparam logic [6:0] BR      = 7'b1100011;  // BEQ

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
        ALUOp = 2'b10;  // Modo R-type no ALUController
      end
      
      LW: begin      // Load Word
        ALUSrc = 1'b1;
        MemtoReg = 1'b1;
        RegWrite = 1'b1;
        MemRead = 1'b1;
        ALUOp = 2'b00;  // ADD para cálculo de endereço
      end
      
      SW: begin      // Store Word
        ALUSrc = 1'b1;
        MemWrite = 1'b1;
        ALUOp = 2'b00;  // ADD para cálculo de endereço
      end
      
      BR: begin      // Branch Equal
        ALUOp = 2'b01;  // Modo branch no ALUController
        Branch = 1'b1;
      end
      
      default: begin // Instrução não reconhecida
        // Todos os sinais permanecem em 0 (safe state)
      end
    endcase
  end
endmodule