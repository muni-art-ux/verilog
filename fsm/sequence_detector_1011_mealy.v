// Mealy FSM: overlapping "1011" sequence detector
// detect goes high combinationally in the cycle the final bit is sampled
module sequence_detector_1011_mealy (
    input  wire clk,
    input  wire rst,
    input  wire din,
    output wire detect
);
    localparam S0 = 2'd0,   // no progress
               S1 = 2'd1,   // matched "1"
               S2 = 2'd2,   // matched "10"
               S3 = 2'd3;   // matched "101"

    reg [1:0] state, next_state;

    always @(posedge clk or posedge rst) begin
        if (rst)
            state <= S0;
        else
            state <= next_state;
    end

    always @(*) begin
        next_state = S0;
        case (state)
            S0: next_state = din ? S1 : S0;
            S1: next_state = din ? S1 : S2;
            S2: next_state = din ? S3 : S0;
            S3: next_state = din ? S1 : S2;
            default: next_state = S0;
        endcase
    end

    assign detect = (state == S3) && din;
endmodule
