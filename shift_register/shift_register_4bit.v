// 4-bit bidirectional shift register with parallel load
// rst: asynchronous active-high reset
// load: 1 = parallel load, en: shift enable
// dir: 0 = shift right (serial_in -> q[3]), 1 = shift left (serial_in -> q[0])
module shift_register_4bit (
    input  wire       clk,
    input  wire       rst,
    input  wire       en,
    input  wire       load,
    input  wire       dir,
    input  wire       serial_in,
    input  wire [3:0] parallel_in,
    output reg  [3:0] q,
    output wire       serial_out
);
    always @(posedge clk or posedge rst) begin
        if (rst)
            q <= 4'b0000;
        else if (load)
            q <= parallel_in;
        else if (en) begin
            if (dir)
                q <= {q[2:0], serial_in};
            else
                q <= {serial_in, q[3:1]};
        end
    end

    assign serial_out = dir ? q[3] : q[0];
endmodule
