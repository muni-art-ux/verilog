// 4x4 array multiplier
module multiplier(input [3:0] a, input [3:0] b, output [7:0] product);
  wire [3:0] pp0, pp1, pp2, pp3, s1, s2, s3;
  wire c1, c2, c3;

  genvar i;
  generate
    for (i = 0; i < 4; i = i + 1) begin : partial
      and (pp0[i], a[i], b[0]);
      and (pp1[i], a[i], b[1]);
      and (pp2[i], a[i], b[2]);
      and (pp3[i], a[i], b[3]);
    end
  endgenerate

  buf (product[0], pp0[0]);
  full_adder r1({1'b0, pp0[3:1]}, pp1, {c1, s1});
  buf (product[1], s1[0]);
  full_adder r2({c1, s1[3:1]}, pp2, {c2, s2});
  buf (product[2], s2[0]);
  full_adder r3({c2, s2[3:1]}, pp3, {c3, s3});
  buf (product[3], s3[0]);
  buf (product[4], s3[1]);
  buf (product[5], s3[2]);
  buf (product[6], s3[3]);
  buf (product[7], c3);
endmodule
