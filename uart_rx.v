//============================================================
// UART RECEIVER
// Baud-tick-only implementation
//============================================================

module uart_rx #(
    parameter DATA_BITS = 8
)(
    input wire clk,
    input wire rst_n,
    input wire baud_tick,

    input wire rx_pin,
    input wire rx_ready,

    output reg [DATA_BITS-1:0] rx_data,
    output reg rx_valid,
    output reg rx_frame_err
);

    localparam [1:0]
        IDLE = 2'd0,
        DATA = 2'd1,
        STOP = 2'd2;

    reg [1:0] state;

    reg [2:0] bit_count;

    reg [DATA_BITS-1:0] rx_shift;

    // Simple synchronizer
    reg rx_sync1;
    reg rx_sync2;


    //========================================================
    // Synchronize RX input
    //========================================================

    always @(posedge clk or negedge rst_n) begin

        if (!rst_n) begin
            rx_sync1 <= 1'b1;
            rx_sync2 <= 1'b1;
        end

        else begin
            rx_sync1 <= rx_pin;
            rx_sync2 <= rx_sync1;
        end

    end


    //========================================================
    // Receiver FSM
    //========================================================

    always @(posedge clk or negedge rst_n) begin

        if (!rst_n) begin

            state        <= IDLE;
            bit_count    <= 0;
            rx_shift     <= 0;
            rx_data      <= 0;
            rx_valid     <= 1'b0;
            rx_frame_err <= 1'b0;

        end

        else begin

            rx_frame_err <= 1'b0;


            // Clear valid after receiver accepts data
            if (rx_valid && rx_ready)
                rx_valid <= 1'b0;


            case (state)

                //================================================
                // IDLE
                //================================================

                IDLE: begin

                    // Start bit detected
                    if (baud_tick && !rx_sync2) begin

                        bit_count <= 0;

                        state <= DATA;

                    end
                end


                //================================================
                // DATA
                //================================================

                DATA: begin

                    if (baud_tick) begin

                        // UART sends LSB first
                        rx_shift[bit_count] <= rx_sync2;


                        if (bit_count == DATA_BITS-1) begin

                            state <= STOP;

                        end

                        else begin

                            bit_count <= bit_count + 1'b1;

                        end
                    end
                end


                //================================================
                // STOP
                //================================================

                STOP: begin

                    if (baud_tick) begin

                        // Stop bit should be HIGH
                        if (rx_sync2) begin

                            rx_data  <= rx_shift;
                            rx_valid <= 1'b1;

                        end

                        else begin

                            rx_frame_err <= 1'b1;

                        end

                        state <= IDLE;

                    end
                end

            endcase
        end
    end

endmodule
