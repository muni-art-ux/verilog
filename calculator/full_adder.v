// 4-bit adder: sum[4] is the carry
module full_adder(input [3:0] a, input [3:0] b, output [4:0] sum);
  wire c1, c2, c3;
  fa1 f0(a[0], b[0], 1'b0, sum[0], c1);
  fa1 f1(a[1], b[1], c1,   sum[1], c2);
  fa1 f2(a[2], b[2], c2,   sum[2], c3);
  fa1 f3(a[3], b[3], c3,   sum[3], sum[4]);
endmodule
