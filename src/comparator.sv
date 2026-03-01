module comparator (
  input  logic [31:0] OA,
  input  logic [31:0] OB,
  input  logic [31:0] Rslt,
  input  logic        UN,
  input  logic        AL,
  output logic [2:0]  CR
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
