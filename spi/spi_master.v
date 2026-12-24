// SPI mode 0 (CPOL=0, CPHA=0), MSB first
module spi_master #(parameter CLK_DIV = 4) (
    input  wire       clk,
    input  wire       rst,
    input  wire       start,
    input  wire [7:0] tx_data,
    input  wire       miso,
    output reg        sclk,
    output wire       mosi,
    output reg        cs_n,
    output reg  [7:0] rx_data,
    output reg        done
);

    localparam IDLE     = 2'd0,
               TRANSFER = 2'd1,
               FINISH   = 2'd2;

    reg [1:0]  state;
    reg [15:0] cnt;
    reg [2:0]  bit_cnt;
    reg [7:0]  tx_shift, rx_shift;

    assign mosi = tx_shift[7];

    always @(posedge clk) begin
        if (rst) begin
            state    <= IDLE;
            sclk     <= 0;
            cs_n     <= 1;
            done     <= 0;
            cnt      <= 0;
            bit_cnt  <= 0;
            tx_shift <= 0;
            rx_shift <= 0;
            rx_data  <= 0;
        end else begin
            done <= 0;
            case (state)
                IDLE: begin
                    sclk    <= 0;
                    cs_n    <= 1;
                    cnt     <= 0;
                    bit_cnt <= 0;
                    if (start) begin
                        cs_n     <= 0;
                        tx_shift <= tx_data;
                        state    <= TRANSFER;
                    end
                end

                TRANSFER: begin
                    if (cnt == CLK_DIV - 1) begin
                        cnt  <= 0;
                        sclk <= ~sclk;
                        if (!sclk) begin
                            rx_shift <= {rx_shift[6:0], miso};
                        end else begin
                            if (bit_cnt == 3'd7) begin
                                state <= FINISH;
                            end else begin
                                tx_shift <= {tx_shift[6:0], 1'b0};
                                bit_cnt  <= bit_cnt + 1'b1;
                            end
                        end
                    end else begin
                        cnt <= cnt + 1'b1;
                    end
                end

                FINISH: begin
                    if (cnt == CLK_DIV - 1) begin
                        cs_n    <= 1;
                        rx_data <= rx_shift;
                        done    <= 1;
                        state   <= IDLE;
                    end else begin
                        cnt <= cnt + 1'b1;
                    end
                end

                default: state <= IDLE;
            endcase
        end
    end
endmodule