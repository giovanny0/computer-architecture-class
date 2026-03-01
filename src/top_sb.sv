module top_sb (
  input  logic [31:0] OA,
  input  logic [31:0] OB,
  input  logic [3:0]  OP,
  input  logic        UN,
  input  logic        AL,
  input  logic        CAi,
  output logic [31:0] Rslt,
  output logic [2:0]  CR,
  output logic        CA,
  output logic        OV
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
