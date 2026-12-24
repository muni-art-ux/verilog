// One restoring division step
module div_step(input [3:0] r_in, input bit_in, input [3:0] b,
                output [3:0] r_out, output q);
  wire [4:0] s, nb, d;
  wire [4:0] c;
  assign s = {r_in, bit_in};   // shift left (wiring only)

  genvar i;
  generate
    for (i = 0; i < 4; i = i + 1) begin : inv
      not (nb[i], b[i]);
    end
  endgenerate
  assign nb[4] = 1'b1;

  fa1 f0(s[0], nb[0], 1'b1, d[0], c[0]);
  fa1 f1(s[1], nb[1], c[0], d[1], c[1]);
  fa1 f2(s[2], nb[2], c[1], d[2], c[2]);
  fa1 f3(s[3], nb[3], c[2], d[3], c[3]);
  fa1 f4(s[4], nb[4], c[3], d[4], c[4]);

  buf (q, c[4]);               // 1 when s >= b
  mux2 m0(s[0], d[0], q, r_out[0]);
  mux2 m1(s[1], d[1], q, r_out[1]);
  mux2 m2(s[2], d[2], q, r_out[2]);
  mux2 m3(s[3], d[3], q, r_out[3]);
endmodule
