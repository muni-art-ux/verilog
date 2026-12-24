// 4-to-16 decoder with active-high enable and active-high outputs
module decoder_4x16 (
    input  wire       en,
    input  wire [3:0] a,
    output reg  [15:0] y
);
    always @(*) begin
        if (!en)
            y = 16'h0000;
        else
            case (a)
                4'd0:  y = 16'h0001;
                4'd1:  y = 16'h0002;
                4'd2:  y = 16'h0004;
                4'd3:  y = 16'h0008;
                4'd4:  y = 16'h0010;
                4'd5:  y = 16'h0020;
                4'd6:  y = 16'h0040;
                4'd7:  y = 16'h0080;
                4'd8:  y = 16'h0100;
                4'd9:  y = 16'h0200;
                4'd10: y = 16'h0400;
                4'd11: y = 16'h0800;
                4'd12: y = 16'h1000;
                4'd13: y = 16'h2000;
                4'd14: y = 16'h4000;
                4'd15: y = 16'h8000;
                default: y = 16'h0000;
            endcase
    end
endmodule
