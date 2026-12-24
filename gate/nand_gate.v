// 2-input NAND gate
module nand_gate (
    input  wire a,
    input  wire b,
    output wire y
);
    nand g1 (y, a, b);
endmodule
