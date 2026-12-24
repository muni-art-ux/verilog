module uart_rx #(parameter CLKS_PER_BIT = 434) (
    input  wire       clk,
    input  wire       rst,
    input  wire       rx,
    output reg  [7:0] data,
    output reg        valid,
    output reg        frame_err
);

    localparam IDLE  = 2'd0,
               START = 2'd1,
               DATA  = 2'd2,
               STOP  = 2'd3;

    reg [1:0]  state;
    reg [15:0] cnt;
    reg [2:0]  idx;

    // 2 flip-flop synchronizer (rx is asynchronous)
    reg rx_meta, rx_sync;
    always @(posedge clk) begin
        if (rst) begin
            rx_meta <= 1'b1;
            rx_sync <= 1'b1;
        end else begin
            rx_meta <= rx;
            rx_sync <= rx_meta;
        end
    end

    always @(posedge clk) begin
        if (rst) begin
            state     <= IDLE;
            valid     <= 1'b0;
            frame_err <= 1'b0;
            cnt       <= 0;
            idx       <= 0;
            data      <= 8'd0;
        end else begin
            valid     <= 1'b0;
            frame_err <= 1'b0;
            case (state)
                IDLE: begin
                    cnt <= 0;
                    idx <= 0;
                    if (!rx_sync)
                        state <= START;
                end

                START: begin
                    if (cnt == (CLKS_PER_BIT - 1) / 2) begin
                        cnt   <= 0;
                        state <= rx_sync ? IDLE : DATA;
                    end else begin
                        cnt <= cnt + 1'b1;
                    end
                end

                DATA: begin
                    if (cnt == CLKS_PER_BIT - 1) begin
                        cnt       <= 0;
                        data[idx] <= rx_sync;
                        if (idx == 3'd7)
                            state <= STOP;
                        else
                            idx <= idx + 1'b1;
                    end else begin
                        cnt <= cnt + 1'b1;
                    end
                end

                STOP: begin
                    if (cnt == CLKS_PER_BIT - 1) begin
                        cnt   <= 0;
                        state <= IDLE;
                        if (rx_sync)
                            valid <= 1'b1;
                        else
                            frame_err <= 1'b1;
                    end else begin
                        cnt <= cnt + 1'b1;
                    end
                end
            endcase
        end
    end

endmodule