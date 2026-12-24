// Single-byte I2C master (7-bit address)
// No clock stretching, single master.

module i2c_master #(parameter DIV = 125)
(
    input wire clk,
    input wire rst,
    input wire start,
    input wire rw,          // 0 = write, 1 = read
    input wire [6:0] addr,
    input wire [7:0] wdata,
    input wire sda_in,

    output reg scl,
    output reg sda_low,
    output reg [7:0] rdata,
    output reg busy,
    output reg done,
    output reg ack_err
);

localparam IDLE  = 3'd0,
           START = 3'd1,
           ADDR  = 3'd2,
           ACK1  = 3'd3,
           DATA  = 3'd4,
           ACK2  = 3'd5,
           STOP  = 3'd6;

reg [2:0] state;
reg [15:0] cnt;
reg [1:0] phase;
reg [2:0] idx;
reg [7:0] abyte, wbyte;
reg rd;

wire tick = (cnt == DIV-1);

always @(posedge clk) begin
    if (rst) begin
        state <= IDLE;
        cnt <= 0;
        phase <= 0;
        idx <= 7;
        abyte <= 0;
        wbyte <= 0;
        rd <= 0;
        rdata <= 0;
        busy <= 0;
        done <= 0;
        ack_err <= 0;
    end
    else begin

        done <= 0;

        if (state == IDLE) begin
            cnt <= 0;
            phase <= 0;

            if (start) begin
                abyte <= {addr, rw};
                wbyte <= wdata;
                rd <= rw;
                busy <= 1;
                ack_err <= 0;
                idx <= 7;
                state <= START;
            end
        end

        else if (tick) begin
            cnt <= 0;
            phase <= phase + 1'b1;

            // Sample SDA in the middle of the SCL high period
            if (phase == 2'd1) begin
                if ((state == ACK1 ||
                    (state == ACK2 && !rd)) && sda_in)
                    ack_err <= 1;

                if (state == DATA && rd)
                    rdata[idx] <= sda_in;
            end

            if (phase == 2'd3) begin
                case (state)

                    START:
                        state <= ADDR;

                    ADDR:
                        if (idx == 0)
                            state <= ACK1;
                        else
                            idx <= idx - 1'b1;

                    ACK1: begin
                        idx <= 7;
                        state <= ack_err ? STOP : DATA;
                    end

                    DATA:
                        if (idx == 0)
                            state <= ACK2;
                        else
                            idx <= idx - 1'b1;

                    ACK2:
                        state <= STOP;

                    STOP: begin
                        state <= IDLE;
                        busy <= 0;
                        done <= 1;
                    end

                    default:
                        state <= IDLE;

                endcase
            end
        end
        else begin
            cnt <= cnt + 1'b1;
        end
    end
end

always @(*) begin

    scl = (phase != 2'd3);
    sda_low = 1'b0;

    case (state)

        IDLE:
            scl = 1'b1;

        START: begin
            scl = (phase != 2'd3);
            sda_low = phase[1];
        end

        ADDR:
            sda_low = ~abyte[idx];

        DATA:
            sda_low = ~rd & ~wbyte[idx];

        STOP: begin
            scl = (phase != 2'd0);
            sda_low = ~phase[1];
        end

        default: begin
            // ACK1: release
            // ACK2: release (NACK after a read)
        end

    endcase

end

endmodule