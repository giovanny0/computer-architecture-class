module alu (
  input  logic [31:0] OA,
  input  logic [31:0] OB,
  input  logic [3:0]  OP,
  input  logic        CAi,
  output logic [31:0] Rslt,
  output logic        CA,
  output logic        OV
);
  logic [32:0] uext;
  logic signed [32:0] sext;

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
