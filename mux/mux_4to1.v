// Parameterized 4-to-1 multiplexer
module mux_4to1 #(parameter WIDTH = 1) (
    input  wire [WIDTH-1:0] i0,
    input  wire [WIDTH-1:0] i1,
    input  wire [WIDTH-1:0] i2,
    input  wire [WIDTH-1:0] i3,
    input  wire [1:0]       sel,
    output reg  [WIDTH-1:0] y
);
    always @(*) begin
        case (sel)
            2'b00: y = i0;
            2'b01: y = i1;
            2'b10: y = i2;
            2'b11: y = i3;
            default: y = {WIDTH{1'bx}};
        endcase
    end
endmodule
