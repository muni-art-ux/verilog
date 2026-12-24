// 2-input XOR gate
module xor_gate (
    input  wire a,
    input  wire b,
    output wire y
);
    xor g1 (y, a, b);
endmodule
