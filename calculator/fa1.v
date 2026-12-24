// 1-bit full adder (basic block)
module fa1(input a, input b, input cin, output sum, output cout);
  wire x, c1, c2;
  xor (x, a, b);
  xor (sum, x, cin);
  and (c1, a, b);
  and (c2, x, cin);
  or  (cout, c1, c2);
endmodule
