`timescale 1ns/1ps

module i2c_tb;

    reg clk;
    reg rst;
    reg start;
    reg rw;
    reg [6:0] addr;
    reg [7:0] wdata;
    reg [7:0] tx_data;

    wire [7:0] rdata;
    wire [7:0] rx_data;
    wire busy;
    wire done;
    wire ack_err;
    wire rx_valid;
    wire scl;

    // DUT Instantiation
    i2c_top DUT
    (
        .clk(clk),
        .rst(rst),
        .start(start),
        .rw(rw),
        .addr(addr),
        .wdata(wdata),
        .tx_data(tx_data),
        .rdata(rdata),
        .rx_data(rx_data),
        .busy(busy),
        .done(done),
        .ack_err(ack_err),
        .rx_valid(rx_valid),
        .scl(scl)
    );

    // Clock Generation
    always #5 clk = ~clk;

    // Test Sequence
    initial begin

        clk = 0;
        rst = 1;
        start = 0;
        rw = 0;
        addr = 7'h50;
        wdata = 8'hA5;
        tx_data = 8'h5A;

        #100;
        rst = 0;

        // WRITE Operation
        #50;
        rw = 0;
        start = 1;
        #10;
        start = 0;

        wait(done);
        #100;

        // READ Operation
        rw = 1;
        start = 1;
        #10;
        start = 0;

        wait(done);
        #100;

        $finish;

    end

    // Monitor
    initial begin
        $monitor("Time=%0t | START=%b | SCL=%b | BUSY=%b | DONE=%b | ACK_ERR=%b | RDATA=%h | RX_DATA=%h",
                 $time, start, scl, busy, done, ack_err, rdata, rx_data);
    end

endmodule