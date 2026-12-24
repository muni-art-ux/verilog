// 4-bit synchronous up/down binary counter
// rst: asynchronous active-high reset, en: count enable, up: 1 = up, 0 = down
module counter_4bit (
    input  wire       clk,
    input  wire       rst,
    input  wire       en,
    input  wire       up,
    output reg  [3:0] count
);
    always @(posedge clk or posedge rst) begin
        if (rst)
            count <= 4'b0000;
        else if (en) begin
            if (up)
                count <= count + 1'b1;
            else
                count <= count - 1'b1;
        end
    end
endmodule
