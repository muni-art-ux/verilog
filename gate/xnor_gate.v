// 2-input XNOR gate
module xnor_gate (
    input  wire a,
    input  wire b,
    output wire y
);
    xnor g1 (y, a, b);
endmodule
