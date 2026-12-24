// Top module
// sel: 00 = add, 01 = sub, 10 = mul, 11 = div
module calculator(input [3:0] A, input [3:0] B, input [1:0] sel,
                  output [7:0] result);
  wire [4:0] sum, diff;
  wire [7:0] product, q;

  full_adder  add(A, B, sum);
  substractor sub(A, B, diff);
  multiplier  mul(A, B, product);
  divider     div(A, B, q);

  assign result = (sel == 2'b00) ? {3'b000, sum}  :
                  (sel == 2'b01) ? {3'b000, diff} :
                  (sel == 2'b10) ? product : q;
endmodule

// 4-bit adder: sum[4] is the carry
module full_adder(input [3:0] a, input [3:0] b, output [4:0] sum);
  wire c1, c2, c3;
  fa1 f0(a[0], b[0], 1'b0, sum[0], c1);
  fa1 f1(a[1], b[1], c1,   sum[1], c2);
  fa1 f2(a[2], b[2], c2,   sum[2], c3);
  fa1 f3(a[3], b[3], c3,   sum[3], sum[4]);
endmodule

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

// 4-bit divider: q[3:0] = quotient, q[7:4] = remainder
module divider(input [3:0] a, input [3:0] b,
                output [7:0] q);
  wire [3:0] r3, r2, r1;
  div_step s3(4'b0000, a[3], b, r3, q[3]);
  div_step s2(r3, a[2], b, r2, q[2]);
  div_step s1(r2, a[1], b, r1, q[1]);
  div_step s0(r1, a[0], b, q[7:4], q[0]);
endmodule

// 1-bit full adder (basic block)
module fa1(input a, input b, input cin, output sum, output cout);
  wire x, c1, c2;
  xor (x, a, b);
  xor (sum, x, cin);
  and (c1, a, b);
  and (c2, x, cin);
  or  (cout, c1, c2);
endmodule

// 2:1 multiplexer: y = sel ? d1 : d0
module mux2(input d0, input d1, input sel, output y);
  wire ns, w0, w1;
  not (ns, sel);
  and (w0, d0, ns);
  and (w1, d1, sel);
  or  (y, w0, w1);
endmodule