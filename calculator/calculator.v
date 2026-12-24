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
