// SPI mode 0 slave, oversampled with system clock (clk >> sclk)
module spi_slave (
    input  wire       clk,
    input  wire       rst,
    input  wire       sclk,
    input  wire       mosi,
    input  wire       cs_n,
    input  wire [7:0] tx_data,
    output wire       miso,
    output reg  [7:0] rx_data,
    output reg        valid
);

    reg [2:0] sclk_s, cs_s;
    reg [1:0] mosi_s;
    reg [2:0] bit_cnt;
    reg [7:0] tx_shift;
    reg [6:0] rx_shift;

    always @(posedge clk) begin
        if (rst) begin
            sclk_s <= 3'b000;
            cs_s   <= 3'b111;
            mosi_s <= 2'b00;
        end else begin
            sclk_s <= {sclk_s[1:0], sclk};
            cs_s   <= {cs_s[1:0], cs_n};
            mosi_s <= {mosi_s[0], mosi};
        end
    end

    wire sclk_rise = (sclk_s[2:1] == 2'b01);
    wire sclk_fall = (sclk_s[2:1] == 2'b10);
    wire cs_start  = (cs_s[2:1] == 2'b10);
    wire cs_active = ~cs_s[1];

    // On a real shared bus, drive miso to 1'bz when cs_n is high
    assign miso = tx_shift[7];

    always @(posedge clk) begin
        if (rst) begin
            bit_cnt  <= 0;
            tx_shift <= 0;
            rx_shift <= 0;
            rx_data  <= 0;
            valid    <= 0;
        end else begin
            valid <= 0;
            if (cs_start) begin
                tx_shift <= tx_data;
                bit_cnt  <= 0;
            end else if (cs_active) begin
                if (sclk_rise) begin
                    rx_shift <= {rx_shift[5:0], mosi_s[1]};
                    bit_cnt  <= bit_cnt + 1'b1;
                    if (bit_cnt == 3'd7) begin
                        rx_data <= {rx_shift[6:0], mosi_s[1]};
                        valid   <= 1'b1;
                    end
                end
                if (sclk_fall) begin
                    tx_shift <= {tx_shift[6:0], 1'b0};
                end
            end
        end
    end
endmodule