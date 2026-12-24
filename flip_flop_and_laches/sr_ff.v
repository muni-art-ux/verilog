// SR flip-flop with asynchronous active-high reset
module sr_ff (
    input  wire clk,
    input  wire rst,
    input  wire s,
    input  wire r,
    output reg  q
);
    always @(posedge clk or posedge rst) begin
        if (rst)
            q <= 1'b0;
        else if (s && !r)
            q <= 1'b1;
        else if (!s && r)
            q <= 1'b0;
        else if (s && r)
            q <= 1'bx;  // forbidden state
    end
endmodule
