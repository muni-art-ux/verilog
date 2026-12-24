module spi_top #(parameter CLK_DIV = 4) (
    input  wire       clk,
    input  wire       rst,
    input  wire       start,
    input  wire [7:0] master_tx_data,
    input  wire [7:0] slave_tx_data,
    output wire [7:0] master_rx_data,
    output wire [7:0] slave_rx_data,
    output wire       master_done,
    output wire       slave_valid
);

    // Internal SPI wires connecting Master and Slave
    wire sclk;
    wire mosi;
    wire miso;
    wire cs_n;

    // SPI Master Instance
    spi_master #(
        .CLK_DIV(CLK_DIV)
    ) u_master (
        .clk     (clk),
        .rst     (rst),
        .start   (start),
        .tx_data (master_tx_data),
        .miso    (miso),
        .sclk    (sclk),
        .mosi    (mosi),
        .cs_n    (cs_n),
        .rx_data (master_rx_data),
        .done    (master_done)
    );

    // SPI Slave Instance
    spi_slave u_slave (
        .clk     (clk),
        .rst     (rst),
        .sclk    (sclk),
        .mosi    (mosi),
        .cs_n    (cs_n),
        .tx_data (slave_tx_data),
        .miso    (miso),
        .rx_data (slave_rx_data),
        .valid   (slave_valid)
    );

endmodule