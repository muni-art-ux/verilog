// 4-bit subtractor (2's complement): diff[4] = 1 means a < b
module substractor(input [3:0] a, input [3:0] b, output [4:0] diff);
  wire [3:0] nb;
  wire c1, c2, c3, c4;
  not (nb[0], b[0]);
  not (nb[1], b[1]);
  not (nb[2], b[2]);
  not (nb[3], b[3]);
  fa1 f0(a[0], nb[0], 1'b1, diff[0], c1);
  fa1 f1(a[1], nb[1], c1,   diff[1], c2);
  fa1 f2(a[2], nb[2], c2,   diff[2], c3);
  fa1 f3(a[3], nb[3], c3,   diff[3], c4);
  not (diff[4], c4);
endmodule
