// 2-input AND gate
module and_gate (
    input  wire a,
    input  wire b,
    output wire y
);
    and g1 (y, a, b);
endmodule
