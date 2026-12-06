module baud_gen #(
    parameter integer CLK_FREQ = 50_000_000,
    parameter integer BAUD_RATE = 115_200
)(
    input  wire clk,
    input  wire rst_n,
    output reg  baud_tick
);

    localparam integer CLKS_PER_BIT = CLK_FREQ / BAUD_RATE;
    localparam integer COUNT_WIDTH =
                    (CLKS_PER_BIT <= 2) ? 1 : $clog2(CLKS_PER_BIT);

    reg [COUNT_WIDTH-1:0] count;

    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            count     <= 0;
            baud_tick <= 1'b0;
        end
        else if (count == CLKS_PER_BIT-1) begin
            count     <= 0;
            baud_tick <= 1'b1;
        end
        else begin
            count     <= count + 1'b1;
            baud_tick <= 1'b0;
        end
    end

endmodule
