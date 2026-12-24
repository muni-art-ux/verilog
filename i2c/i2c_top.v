module i2c_top
(
    input wire clk,
    input wire rst,
    input wire start,
    input wire rw,
    input wire [6:0] addr,
    input wire [7:0] wdata,
    input wire [7:0] tx_data,

    output wire [7:0] rdata,
    output wire [7:0] rx_data,
    output wire busy,
    output wire done,
    output wire ack_err,
    output wire rx_valid,
    output wire scl
);

    wire sda_master_low;
    wire sda_slave_low;
    wire sda_line;

    assign sda_line = ~(sda_master_low | sda_slave_low);

    // I2C Master
    i2c_master #(
        .DIV(125)
    ) MASTER_INST
    (
        .clk(clk),
        .rst(rst),
        .start(start),
        .rw(rw),
        .addr(addr),
        .wdata(wdata),
        .sda_in(sda_line),
        .scl(scl),
        .sda_low(sda_master_low),
        .rdata(rdata),
        .busy(busy),
        .done(done),
        .ack_err(ack_err)
    );

    // I2C Slave
    i2c_slave #(
        .ADDR(7'h50)
    ) SLAVE_INST
    (
        .clk(clk),
        .rst(rst),
        .scl(scl),
        .sda_in(sda_line),
        .tx_data(tx_data),
        .sda_low(sda_slave_low),
        .rx_data(rx_data),
        .rx_valid(rx_valid)
    );

endmodule