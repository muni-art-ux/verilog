// 4-bit divider: q[3:0] = quotient, q[7:4] = remainder
module divider(input [3:0] a, input [3:0] b,
                output [7:0] q);
  wire [3:0] r3, r2, r1;
  div_step s3(4'b0000, a[3], b, r3, q[3]);
  div_step s2(r3, a[2], b, r2, q[2]);
  div_step s1(r2, a[1], b, r1, q[1]);
  div_step s0(r1, a[0], b, q[7:4], q[0]);
endmodule
