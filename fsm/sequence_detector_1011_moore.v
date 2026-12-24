// Moore FSM: overlapping "1011" sequence detector
// detect is high for one clock cycle after "1011" is matched
module sequence_detector_1011_moore (
    input  wire clk,
    input  wire rst,
    input  wire din,
    output wire detect
);
    localparam S0 = 3'd0,   // no progress
               S1 = 3'd1,   // matched "1"
               S2 = 3'd2,   // matched "10"
               S3 = 3'd3,   // matched "101"
               S4 = 3'd4;   // matched "1011"

    reg [2:0] state, next_state;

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
            S3: next_state = din ? S4 : S2;
            S4: next_state = din ? S1 : S2;
            default: next_state = S0;
        endcase
    end

    assign detect = (state == S4);
endmodule
