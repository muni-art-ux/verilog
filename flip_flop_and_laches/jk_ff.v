// JK flip-flop with asynchronous active-high reset
// J=0 K=0 hold, J=0 K=1 reset, J=1 K=0 set, J=1 K=1 toggle
module jk_ff (
    input  wire clk,
    input  wire rst,
    input  wire j,
    input  wire k,
    output reg  q
);
    always @(posedge clk or posedge rst) begin
        if (rst)
            q <= 1'b0;
        else
            case ({j, k})
                2'b00: q <= q;
                2'b01: q <= 1'b0;
                2'b10: q <= 1'b1;
                2'b11: q <= ~q;
            endcase
    end
endmodule
