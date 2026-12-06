//============================================================
// COMPLETE UART
//============================================================

module uart #(
    parameter CLK_FREQ = 50_000_000,
    parameter BAUD_RATE = 115_200,
    parameter DATA_BITS = 8
)(
    input clk,
    input rst_n,

    input tx_valid,
    input rx_ready,

    input rx_pin,
    input cts_n,

    input [DATA_BITS-1:0] tx_data,

    output tx_ready,
    output rx_valid,
    output rx_frame_err,

    output tx_pin,
    output rts_n,

    output [DATA_BITS-1:0] rx_data
);

    wire baud_tick;


    // RTS
    assign rts_n = ~rx_ready;


    //========================================================
    // Baud generator
    //========================================================

    baud_gen #(
        .CLK_FREQ(CLK_FREQ),
        .BAUD_RATE(BAUD_RATE)
    ) bg (
        .clk(clk),
        .rst_n(rst_n),
        .baud_tick(baud_tick)
    );


    //========================================================
    // Transmitter
    //========================================================

    uart_tx #(
        .DATA_BITS(DATA_BITS)
    ) tx (
        .clk(clk),
        .rst_n(rst_n),
        .baud_tick(baud_tick),

        .tx_data(tx_data),
        .tx_valid(tx_valid),
        .tx_ready(tx_ready),

        .cts_n(cts_n),

        .tx_pin(tx_pin),
        .tx_busy()
    );


    //========================================================
    // Receiver
    //========================================================

    uart_rx #(
        .DATA_BITS(DATA_BITS)
    ) rx (
        .clk(clk),
        .rst_n(rst_n),
        .baud_tick(baud_tick),

        .rx_pin(rx_pin),

        .rx_data(rx_data),
        .rx_valid(rx_valid),
        .rx_ready(rx_ready),

        .rx_frame_err(rx_frame_err)
    );

endmodule