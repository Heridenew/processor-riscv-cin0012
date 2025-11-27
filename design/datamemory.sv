`timescale 1ns / 1ps

module datamemory #(
    parameter DM_ADDRESS = 9,
    parameter DATA_W = 32
) (
    input logic clk,
    input logic MemRead,  // comes from control unit
    input logic MemWrite,  // Comes from control unit
    input logic [DM_ADDRESS - 1:0] a,  // Read / Write address - 9 LSB bits of the ALU output
    input logic [DATA_W - 1:0] wd,  // Write Data
    input logic [2:0] Funct3,  // bits 12 to 14 of the instruction
    output logic [DATA_W - 1:0] rd  // Read Data
);

  logic [31:0] raddress;
  logic [31:0] waddress;
  logic [31:0] Datain;
  logic [31:0] Dataout;
  logic [3:0]  Wr;
  logic [1:0]  byte_offset;
  logic [7:0]  selected_byte;
  logic [15:0] selected_half;

  Memoria32Data mem32 (
      .raddress(raddress),
      .waddress(waddress),
      .Clk(~clk),
      .Datain(Datain),
      .Dataout(Dataout),
      .Wr(Wr)
  );

  assign raddress = {{22{1'b0}}, a};
  assign waddress = {{22{1'b0}}, {a[8:2], {2{1'b0}}}};
  assign byte_offset = a[1:0];

  always_comb begin
    Datain = wd;
    Wr = 4'b0000;
    rd = 32'b0;
    selected_byte = 8'b0;
    selected_half = 16'b0;

    if (MemRead) begin
      unique case (Funct3)
        3'b000: begin  // LB
          unique case (byte_offset)
            2'b00: selected_byte = Dataout[7:0];
            2'b01: selected_byte = Dataout[15:8];
            2'b10: selected_byte = Dataout[23:16];
            2'b11: selected_byte = Dataout[31:24];
          endcase
          rd = {{24{selected_byte[7]}}, selected_byte};
        end
        3'b001: begin  // LH
          selected_half = (byte_offset[1] == 1'b0) ? Dataout[15:0] : Dataout[31:16];
          rd = {{16{selected_half[15]}}, selected_half};
        end
        3'b010: rd = Dataout;  // LW
        3'b100: begin  // LBU
          unique case (byte_offset)
            2'b00: selected_byte = Dataout[7:0];
            2'b01: selected_byte = Dataout[15:8];
            2'b10: selected_byte = Dataout[23:16];
            2'b11: selected_byte = Dataout[31:24];
          endcase
          rd = {24'b0, selected_byte};
        end
        default: rd = Dataout;
      endcase
    end

    if (MemWrite) begin
      unique case (Funct3)
        3'b000: begin  // SB
          case (byte_offset)
            2'b00: begin
              Wr = 4'b0001;
              Datain = {Dataout[31:8], wd[7:0]};
            end
            2'b01: begin
              Wr = 4'b0010;
              Datain = {Dataout[31:16], wd[7:0], Dataout[7:0]};
            end
            2'b10: begin
              Wr = 4'b0100;
              Datain = {Dataout[31:24], wd[7:0], Dataout[15:0]};
            end
            2'b11: begin
              Wr = 4'b1000;
              Datain = {wd[7:0], Dataout[23:0]};
            end
          endcase
        end
        3'b001: begin  // SH
          if (byte_offset[1] == 1'b0) begin
            Wr = 4'b0011;
            Datain = {Dataout[31:16], wd[15:0]};
          end else begin
            Wr = 4'b1100;
            Datain = {wd[15:0], Dataout[15:0]};
          end
        end
        3'b010: begin  // SW
          Wr = 4'b1111;
          Datain = wd;
        end
        default: begin
          Wr = 4'b0000;
        end
      endcase
    end
  end

endmodule
