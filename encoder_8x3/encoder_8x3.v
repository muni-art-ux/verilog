// 8-to-3 one-hot priority-free encoder
// d[7:0] must be one-hot; valid is high only for a one-hot input
module encoder_8x3 (
    input  wire [7:0] d,
    output reg  [2:0] y,
    output wire       valid
);
    always @(*) begin
        case (d)
            8'b00000001: y = 3'd0;
            8'b00000010: y = 3'd1;
            8'b00000100: y = 3'd2;
            8'b00001000: y = 3'd3;
            8'b00010000: y = 3'd4;
            8'b00100000: y = 3'd5;
            8'b01000000: y = 3'd6;
            8'b10000000: y = 3'd7;
            default:     y = 3'd0;
        endcase
    end

    assign valid = (d != 8'b00000000) && ((d & (d - 8'b00000001)) == 8'b00000000);
endmodule
