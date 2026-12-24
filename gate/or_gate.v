// 2-input OR gate
module or_gate (
    input  wire a,
    input  wire b,
    output wire y
);
    or g1 (y, a, b);
endmodule
