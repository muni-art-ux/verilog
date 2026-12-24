// 2-input NOR gate
module nor_gate (
    input  wire a,
    input  wire b,
    output wire y
);
    nor g1 (y, a, b);
endmodule
