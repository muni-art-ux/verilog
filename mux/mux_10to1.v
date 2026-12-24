// 10-to-1 multiplexer built from 4-to-1 multiplexers
// sel = 0..9 selects i0..i9; sel > 9 gives 0
module mux_10to1 #(parameter WIDTH = 1) (
    input  wire [WIDTH-1:0] i0, i1, i2, i3, i4,
    input  wire [WIDTH-1:0] i5, i6, i7, i8, i9,
    input  wire [3:0]       sel,
    output wire [WIDTH-1:0] y
);
    wire [WIDTH-1:0] w0, w1, w2;

    mux_4to1 #(.WIDTH(WIDTH)) u0 (
        .i0(i0), .i1(i1), .i2(i2), .i3(i3), .sel(sel[1:0]), .y(w0)
    );
    mux_4to1 #(.WIDTH(WIDTH)) u1 (
        .i0(i4), .i1(i5), .i2(i6), .i3(i7), .sel(sel[1:0]), .y(w1)
    );
    mux_4to1 #(.WIDTH(WIDTH)) u2 (
        .i0(i8), .i1(i9), .i2({WIDTH{1'b0}}), .i3({WIDTH{1'b0}}),
        .sel(sel[1:0]), .y(w2)
    );
    mux_4to1 #(.WIDTH(WIDTH)) u3 (
        .i0(w0), .i1(w1), .i2(w2), .i3({WIDTH{1'b0}}),
        .sel(sel[3:2]), .y(y)
    );
endmodule
