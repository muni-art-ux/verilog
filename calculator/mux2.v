// 2:1 multiplexer: y = sel ? d1 : d0
module mux2(input d0, input d1, input sel, output y);
  wire ns, w0, w1;
  not (ns, sel);
  and (w0, d0, ns);
  and (w1, d1, sel);
  or  (y, w0, w1);
endmodule
