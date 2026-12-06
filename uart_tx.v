//============================================================
// UART TRANSMITTER
//============================================================

module uart_tx #(
    parameter DATA_BITS = 8
)(
    input  wire clk,
    input  wire rst_n,
    input  wire baud_tick,
    input  wire cts_n,

    input  wire [DATA_BITS-1:0] tx_data,
    input  wire tx_valid,

    output wire tx_ready,
    output reg  tx_pin,
    output wire tx_busy
);

    localparam [1:0]
        IDLE  = 2'd0,
        START = 2'd1,
        DATA  = 2'd2,
        STOP  = 2'd3;

    reg [1:0] state;
    reg [2:0] bit_count;
    reg [DATA_BITS-1:0] tx_shift;

    assign tx_busy  = (state != IDLE);
    assign tx_ready = (state == IDLE) && !cts_n;

    always @(posedge clk or negedge rst_n) begin

        if (!rst_n) begin
            state     <= IDLE;
            tx_pin    <= 1'b1;
            bit_count <= 0;
            tx_shift  <= 0;
        end

        else begin

            case (state)

                // -----------------------------------------
                // IDLE
                // -----------------------------------------
                IDLE: begin

                    tx_pin <= 1'b1;

                    if (tx_valid && tx_ready) begin
                        tx_shift <= tx_data;

                        // Start bit immediately
                        tx_pin <= 1'b0;

                        state <= START;
                    end
                end


                // -----------------------------------------
                // START
                // -----------------------------------------
                START: begin

                    if (baud_tick) begin

                        tx_pin <= tx_shift[0];

                        bit_count <= 0;

                        state <= DATA;
                    end
                end


                // -----------------------------------------
                // DATA
                // -----------------------------------------
                DATA: begin

                    if (baud_tick) begin

                        if (bit_count == DATA_BITS-1) begin

                            tx_pin <= 1'b1;

                            state <= STOP;
                        end

                        else begin

                            tx_shift <= tx_shift >> 1;

                            tx_pin <= tx_shift[1];

                            bit_count <= bit_count + 1'b1;
                        end
                    end
                end


                // -----------------------------------------
                // STOP
                // -----------------------------------------
                STOP: begin

                    if (baud_tick)
                        state <= IDLE;

                end

            endcase
        end
    end

endmodule
