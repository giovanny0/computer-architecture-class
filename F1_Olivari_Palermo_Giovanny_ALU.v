`timescale 1ns/1ps

// =========================================================
// ALU
// =========================================================
module alu (
  input  [31:0] OA,
  input  [31:0] OB,
  input  [3:0]  OP,
  input         CAi,
  output reg [31:0] Rslt,
  output reg        CA,
  output reg        OV
);
  reg [32:0] uext;
  reg signed [32:0] sext;

  localparam signed [32:0] S32_MAX = 33'sd2147483647;
  localparam signed [32:0] S32_MIN = -33'sd2147483648;

  always @* begin
    Rslt = 32'h0000_0000;
    CA   = 1'b0;
    OV   = 1'b0;
    uext = 33'h0;
    sext = 33'sd0;

    case (OP)
      4'b0000: Rslt = OA << OB[4:0];
      4'b0001: Rslt = OA >> OB[4:0];
      4'b0010: Rslt = $signed(OA) >>> OB[5:0];

      4'b0011: begin
        uext = {1'b0, OA} + {1'b0, OB};
        sext = $signed({OA[31], OA}) + $signed({OB[31], OB});
        Rslt = uext[31:0];
        CA   = uext[32];
        OV   = (sext > S32_MAX) || (sext < S32_MIN);
      end

      4'b0100: begin
        uext = {1'b0, OA} + {1'b0, OB} + {32'b0, CAi};
        sext = $signed({OA[31], OA}) + $signed({OB[31], OB}) + $signed({32'b0, CAi});
        Rslt = uext[31:0];
        CA   = uext[32];
        OV   = (sext > S32_MAX) || (sext < S32_MIN);
      end

      4'b0101: begin
        uext = {1'b0, OB} - {1'b0, OA};
        sext = $signed({OB[31], OB}) - $signed({OA[31], OA});
        Rslt = uext[31:0];
        CA   = uext[32];
        OV   = (sext > S32_MAX) || (sext < S32_MIN);
      end

      4'b0110: begin
        uext = {1'b0, OB} - {1'b0, OA} + {32'b0, CAi};
        sext = $signed({OB[31], OB}) - $signed({OA[31], OA}) + $signed({32'b0, CAi});
        Rslt = uext[31:0];
        CA   = uext[32];
        OV   = (sext > S32_MAX) || (sext < S32_MIN);
      end

      4'b0111: Rslt = OA & OB;
      4'b1000: Rslt = OA | OB;
      4'b1001: Rslt = OA ^ OB;
      4'b1010: Rslt = ~(OA | OB);
      4'b1011: Rslt = ~(OA & OB);
      4'b1100: Rslt = OA;
      4'b1101: Rslt = OB;
      default: Rslt = 32'h0000_0000;
    endcase
  end
endmodule

// =========================================================
// Comparador
// =========================================================
module comparator (
  input  [31:0] OA,
  input  [31:0] OB,
  input  [31:0] Rslt,
  input         UN,
  input         AL,
  output reg [2:0]  CR
);
  always @* begin
    if (AL) begin
      if ($signed(Rslt) < 0) begin
        CR = 3'b100;
      end else if ($signed(Rslt) > 0) begin
        CR = 3'b010;
      end else begin
        CR = 3'b001;
      end
    end else if (UN) begin
      if (OA < OB) begin
        CR = 3'b100;
      end else if (OA > OB) begin
        CR = 3'b010;
      end else begin
        CR = 3'b001;
      end
    end else begin
      if ($signed(OA) < $signed(OB)) begin
        CR = 3'b100;
      end else if ($signed(OA) > $signed(OB)) begin
        CR = 3'b010;
      end else begin
        CR = 3'b001;
      end
    end
  end
endmodule

// =========================================================
// Top-level Structural Block (combina mi ALU con el comparador)
// =========================================================
module top_sb (
  input  [31:0] OA,
  input  [31:0] OB,
  input  [3:0]  OP,
  input         UN,
  input         AL,
  input         CAi,
  output [31:0] Rslt,
  output [2:0]  CR,
  output        CA,
  output        OV
);
  alu u_alu (
    .OA(OA),
    .OB(OB),
    .OP(OP),
    .CAi(CAi),
    .Rslt(Rslt),
    .CA(CA),
    .OV(OV)
  );

  comparator u_comparator (
    .OA(OA),
    .OB(OB),
    .Rslt(Rslt),
    .UN(UN),
    .AL(AL),
    .CR(CR)
  );
endmodule

// =========================================================
// Testbench
// =========================================================
module tb_top;
  reg [31:0] OA;
  reg [31:0] OB;
  reg [3:0]  OP;
  reg        UN;
  reg        AL;
  reg        CAi;

  wire [31:0] Rslt;
  wire [2:0]  CR;
  wire        CA;
  wire        OV;
  wire signed [31:0] Rslt_s;

  assign Rslt_s = Rslt;

  top_sb dut (
    .OA(OA),
    .OB(OB),
    .OP(OP),
    .UN(UN),
    .AL(AL),
    .CAi(CAi),
    .Rslt(Rslt),
    .CR(CR),
    .CA(CA),
    .OV(OV)
  );

  reg [3:0] op_seq [0:17];
  reg       cai_seq[0:17];
  reg       al_seq [0:17];
  reg       un_seq [0:17];
  integer i;

  initial begin
    OA = 32'b10011100000000000000000000111000;
    OB = 32'b01110000000000000000000000000011;

    op_seq[0]  = 4'b0000; cai_seq[0]  = 1'b0; al_seq[0]  = 1'b0; un_seq[0]  = 1'b0;
    op_seq[1]  = 4'b0001; cai_seq[1]  = 1'b0; al_seq[1]  = 1'b0; un_seq[1]  = 1'b0;
    op_seq[2]  = 4'b0010; cai_seq[2]  = 1'b0; al_seq[2]  = 1'b0; un_seq[2]  = 1'b0;
    op_seq[3]  = 4'b0011; cai_seq[3]  = 1'b0; al_seq[3]  = 1'b0; un_seq[3]  = 1'b0;
    op_seq[4]  = 4'b0100; cai_seq[4]  = 1'b0; al_seq[4]  = 1'b0; un_seq[4]  = 1'b1;
    op_seq[5]  = 4'b0101; cai_seq[5]  = 1'b0; al_seq[5]  = 1'b0; un_seq[5]  = 1'b1;
    op_seq[6]  = 4'b0110; cai_seq[6]  = 1'b0; al_seq[6]  = 1'b0; un_seq[6]  = 1'b1;
    op_seq[7]  = 4'b0111; cai_seq[7]  = 1'b0; al_seq[7]  = 1'b0; un_seq[7]  = 1'b1;
    op_seq[8]  = 4'b1000; cai_seq[8]  = 1'b0; al_seq[8]  = 1'b1; un_seq[8]  = 1'b0;
    op_seq[9]  = 4'b1001; cai_seq[9]  = 1'b0; al_seq[9]  = 1'b1; un_seq[9]  = 1'b0;
    op_seq[10] = 4'b1010; cai_seq[10] = 1'b0; al_seq[10] = 1'b1; un_seq[10] = 1'b0;
    op_seq[11] = 4'b1011; cai_seq[11] = 1'b0; al_seq[11] = 1'b1; un_seq[11] = 1'b0;
    op_seq[12] = 4'b1100; cai_seq[12] = 1'b0; al_seq[12] = 1'b1; un_seq[12] = 1'b1;
    op_seq[13] = 4'b1101; cai_seq[13] = 1'b0; al_seq[13] = 1'b1; un_seq[13] = 1'b1;
    op_seq[14] = 4'b0011; cai_seq[14] = 1'b1; al_seq[14] = 1'b1; un_seq[14] = 1'b1;
    op_seq[15] = 4'b0100; cai_seq[15] = 1'b1; al_seq[15] = 1'b1; un_seq[15] = 1'b1;
    op_seq[16] = 4'b0101; cai_seq[16] = 1'b1; al_seq[16] = 1'b1; un_seq[16] = 1'b1;
    op_seq[17] = 4'b0110; cai_seq[17] = 1'b1; al_seq[17] = 1'b1; un_seq[17] = 1'b1;

    OP  = op_seq[0];
    CAi = cai_seq[0];
    AL  = al_seq[0];
    UN  = un_seq[0];

    $display("OP   | Rslt(dec)   | Rslt(bin)                        | CR# | CA | OV");
    $monitor("%b | %11d | %032b | %03b |  %b |  %b",
             OP, Rslt_s, Rslt, CR, CA, OV);

    #1;
    for (i = 0; i < 18; i = i + 1) begin
      OP  = op_seq[i];
      CAi = cai_seq[i];
      AL  = al_seq[i];
      UN  = un_seq[i];
      #4;
    end

    #4;
    $finish;
  end
endmodule
