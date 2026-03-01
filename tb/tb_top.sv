`timescale 1ns/1ps

module tb_top;
  logic [31:0] OA;
  logic [31:0] OB;
  logic [3:0]  OP;
  logic        UN;
  logic        AL;
  logic        CAi;

  logic [31:0] Rslt;
  logic [2:0]  CR;
  logic        CA;
  logic        OV;
  logic signed [31:0] Rslt_s;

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

  logic [3:0] op_seq [0:17];
  logic       cai_seq[0:17];
  logic       al_seq [0:17];
  logic       un_seq [0:17];
  int i;

  initial begin
    $dumpfile("wave.vcd");
    $dumpvars(0, tb_top);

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

    $display("OP    Rslt(dec)      Rslt(bin)                          CR#  CA OV");
    $monitor("%b %12d %032b %03b   %b  %b",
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
