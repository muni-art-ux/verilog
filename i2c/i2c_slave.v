module i2c_slave #(parameter [6:0] ADDR = 7'h50)
(
    input wire clk,
    input wire rst,
    input wire scl,
    input wire sda_in,
    input wire [7:0] tx_data,
    output reg sda_low,
    output reg [7:0] rx_data,
    output reg rx_valid
);

localparam IDLE     = 3'd0,
           GET_ADDR = 3'd1,
           ADDR_ACK = 3'd2,
           RECV     = 3'd3,
           RECV_ACK = 3'd4,
           SEND     = 3'd5;

reg [2:0] scl_s, sda_s;

always @(posedge clk) begin
    if (rst) begin
        scl_s <= 3'b111;
        sda_s <= 3'b111;
    end
    else begin
        scl_s <= {scl_s[1:0], scl};
        sda_s <= {sda_s[1:0], sda_in};
    end
end

wire scl_rise = (scl_s[2:1] == 2'b01);
wire scl_fall = (scl_s[2:1] == 2'b10);

wire start_c = scl_s[1] & scl_s[2] & (sda_s[2:1] == 2'b10);
wire stop_c  = scl_s[1] & scl_s[2] & (sda_s[2:1] == 2'b01);

reg [2:0] state;
reg [3:0] n;
reg [7:0] sh;
reg rd;

always @(posedge clk) begin
    if (rst) begin
        state <= IDLE;
        n <= 0;
        sh <= 0;
        rd <= 0;
        sda_low <= 0;
        rx_data <= 0;
        rx_valid <= 0;
    end
    else begin
        rx_valid <= 0;

        if (start_c) begin
            state <= GET_ADDR;
            n <= 0;
            sda_low <= 0;
        end
        else if (stop_c) begin
            state <= IDLE;
            sda_low <= 0;
        end
        else case (state)

            GET_ADDR: begin
                if (scl_rise) begin
                    sh <= {sh[6:0], sda_s[1]};
                    n <= n + 1'b1;
                end

                if (scl_fall && n == 8) begin
                    if (sh[7:1] == ADDR) begin
                        rd <= sh[0];
                        sda_low <= 1;
                        state <= ADDR_ACK;
                    end
                    else state <= IDLE;
                end
            end

            ADDR_ACK: if (scl_fall) begin
                n <= 0;
                if (rd) begin
                    sh <= tx_data;
                    sda_low <= ~tx_data[7];
                    state <= SEND;
                end
                else begin
                    sda_low <= 0;
                    state <= RECV;
                end
            end

            RECV: begin
                if (scl_rise) begin
                    sh <= {sh[6:0], sda_s[1]};
                    n <= n + 1'b1;
                end

                if (scl_fall && n == 8) begin
                    rx_data <= sh;
                    rx_valid <= 1;
                    sda_low <= 1;
                    state <= RECV_ACK;
                end
            end

            RECV_ACK: if (scl_fall) begin
                sda_low <= 0;
                n <= 0;
                state <= RECV;
            end

            SEND: if (scl_fall) begin
                if (n == 7) begin
                    sda_low <= 0;
                    state <= IDLE;
                end
                else begin
                    sda_low <= ~sh[6];
                    sh <= {sh[6:0], 1'b0};
                    n <= n + 1'b1;
                end
            end

            default: ;

        endcase
    end
end

endmodule