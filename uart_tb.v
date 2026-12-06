`timescale 1ns/1ps
module uart_tb;

    parameter DATA_BITS = 8;

    reg clk = 0;
    reg rst_n;

    always #10 clk = ~clk;       // 50 MHz


    //========================================================
    // UART A
    //========================================================

    reg [7:0] A_tx_data;
    reg       A_tx_valid;
    reg       A_rx_ready;

    wire [7:0] A_rx_data;
    wire       A_tx_ready;
    wire       A_rx_valid;
    wire       A_tx_pin;
    wire       A_rx_pin;
    wire       A_rts_n;
    wire       A_cts_n;
    wire       A_rx_frame_err;


    //========================================================
    // UART B
    //========================================================

    reg [7:0] B_tx_data;
    reg       B_tx_valid;
    reg       B_rx_ready;

    wire [7:0] B_rx_data;
    wire       B_tx_ready;
    wire       B_rx_valid;
    wire       B_tx_pin;
    wire       B_rx_pin;
    wire       B_rts_n;
    wire       B_cts_n;
    wire       B_rx_frame_err;


    //========================================================
    // UART CABLE CONNECTIONS
    //========================================================

    assign B_rx_pin = A_tx_pin;
    assign A_rx_pin = B_tx_pin;

    assign A_cts_n = B_rts_n;
    assign B_cts_n = A_rts_n;


    //========================================================
    // UART A INSTANCE
    //========================================================

    uart UART_A (
        .clk(clk),
        .rst_n(rst_n),

        .tx_data(A_tx_data),
        .tx_valid(A_tx_valid),
        .tx_ready(A_tx_ready),

        .rx_data(A_rx_data),
        .rx_valid(A_rx_valid),
        .rx_ready(A_rx_ready),

        .tx_pin(A_tx_pin),
        .rx_pin(A_rx_pin),

        .rts_n(A_rts_n),
        .cts_n(A_cts_n),

        .rx_frame_err(A_rx_frame_err)
    );


    //========================================================
    // UART B INSTANCE
    //========================================================

    uart UART_B (
        .clk(clk),
        .rst_n(rst_n),

        .tx_data(B_tx_data),
        .tx_valid(B_tx_valid),
        .tx_ready(B_tx_ready),

        .rx_data(B_rx_data),
        .rx_valid(B_rx_valid),
        .rx_ready(B_rx_ready),

        .tx_pin(B_tx_pin),
        .rx_pin(B_rx_pin),

        .rts_n(B_rts_n),
        .cts_n(B_cts_n),

        .rx_frame_err(B_rx_frame_err)
    );


    //========================================================
    // TESTBENCH
    //========================================================

    initial begin

        A_tx_data  = 0;
        B_tx_data  = 0;

        A_tx_valid = 0;
        B_tx_valid = 0;

        A_rx_ready = 1;
        B_rx_ready = 1;

        rst_n = 0;

        #200;
        rst_n = 1;

        repeat (5) @(posedge clk);


        //====================================================
        // TEST 1: A -> B : 55
        //====================================================

        $display("\\n[TEST 1] A -> B : 55");

        wait (A_tx_ready);
        @(negedge clk);
        A_tx_data  = 8'h55;
        A_tx_valid = 1'b1;

        @(negedge clk);
        A_tx_valid = 1'b0;

        wait (B_rx_valid);
        #1;

        if (B_rx_data === 8'h55)
            $display("PASS: B received %02h", B_rx_data);
        else
            $display("FAIL: B expected 55, got %02h", B_rx_data);

        @(negedge clk);


        //====================================================
        // TEST 2: B -> A : AA
        //====================================================

        $display("\\n[TEST 2] B -> A : AA");

        wait (B_tx_ready);
        @(negedge clk);
        B_tx_data  = 8'hAA;
        B_tx_valid = 1'b1;

        @(negedge clk);
        B_tx_valid = 1'b0;

        wait (A_rx_valid);
        #1;

        if (A_rx_data === 8'hAA)
            $display("PASS: A received %02h", A_rx_data);
        else
            $display("FAIL: A expected AA, got %02h", A_rx_data);

        @(negedge clk);


        //====================================================
        // TEST 3: A -> B : 00
        //====================================================

        $display("\\n[TEST 3] A -> B : 00");

        wait (A_tx_ready);
        @(negedge clk);
        A_tx_data  = 8'h00;
        A_tx_valid = 1'b1;

        @(negedge clk);
        A_tx_valid = 1'b0;

        wait (B_rx_valid);
        #1;

        if (B_rx_data === 8'h00)
            $display("PASS: B received %02h", B_rx_data);
        else
            $display("FAIL: B expected 00, got %02h", B_rx_data);

        @(negedge clk);


        //====================================================
        // TEST 4: B -> A : FF
        //====================================================

        $display("\\n[TEST 4] B -> A : FF");

        wait (B_tx_ready);
        @(negedge clk);
        B_tx_data  = 8'hFF;
        B_tx_valid = 1'b1;

        @(negedge clk);
        B_tx_valid = 1'b0;

        wait (A_rx_valid);
        #1;

        if (A_rx_data === 8'hFF)
            $display("PASS: A received %02h", A_rx_data);
        else
            $display("FAIL: A expected FF, got %02h", A_rx_data);

        @(negedge clk);


        //====================================================
        // TEST 5: A -> B : A5
        //====================================================

        $display("\\n[TEST 5] A -> B : A5");

        wait (A_tx_ready);
        @(negedge clk);
        A_tx_data  = 8'hA5;
        A_tx_valid = 1'b1;

        @(negedge clk);
        A_tx_valid = 1'b0;

        wait (B_rx_valid);
        #1;

        if (B_rx_data === 8'hA5)
            $display("PASS: B received %02h", B_rx_data);
        else
            $display("FAIL: B expected A5, got %02h", B_rx_data);

        @(negedge clk);


        //====================================================
        // TEST 6: FULL DUPLEX : 3C / C3
        //====================================================

        $display("\\n[TEST 6] FULL DUPLEX : 3C / C3");

        // Start transmission from A
        wait (A_tx_ready);
        @(negedge clk);
        A_tx_data  = 8'h3C;
        A_tx_valid = 1'b1;

        @(negedge clk);
        A_tx_valid = 1'b0;

        // Start transmission from B while A is transmitting
        wait (B_tx_ready);
        @(negedge clk);
        B_tx_data  = 8'hC3;
        B_tx_valid = 1'b1;

        @(negedge clk);
        B_tx_valid = 1'b0;

        // Check byte received by B
        wait (B_rx_valid);
        #1;

        if (B_rx_data === 8'h3C)
            $display("PASS: B received %02h", B_rx_data);
        else
            $display("FAIL: B expected 3C, got %02h", B_rx_data);

        // Check byte received by A
        wait (A_rx_valid);
        #1;

        if (A_rx_data === 8'hC3)
            $display("PASS: A received %02h", A_rx_data);
        else
            $display("FAIL: A expected C3, got %02h", A_rx_data);

        @(negedge clk);


        //====================================================
        // TEST 7: TWO SEQUENTIAL BYTES : 12, 34
        //====================================================

        $display("\\n[TEST 7] TWO SEQUENTIAL BYTES : 12, 34");

        // First byte: 12
        wait (A_tx_ready);
        @(negedge clk);
        A_tx_data  = 8'h12;
        A_tx_valid = 1'b1;

        @(negedge clk);
        A_tx_valid = 1'b0;

        wait (B_rx_valid);
        #1;

        if (B_rx_data === 8'h12)
            $display("PASS: B received %02h", B_rx_data);
        else
            $display("FAIL: B expected 12, got %02h", B_rx_data);

        @(negedge clk);

        // Second byte: 34
        wait (A_tx_ready);
        @(negedge clk);
        A_tx_data  = 8'h34;
        A_tx_valid = 1'b1;

        @(negedge clk);
        A_tx_valid = 1'b0;

        wait (B_rx_valid);
        #1;

        if (B_rx_data === 8'h34)
            $display("PASS: B received %02h", B_rx_data);
        else
            $display("FAIL: B expected 34, got %02h", B_rx_data);

        @(negedge clk);


        //====================================================
        // TEST 8: RTS / CTS FLOW CONTROL
        //====================================================

        $display("\\n[TEST 8] RTS / CTS FLOW CONTROL");

        B_rx_ready = 1'b0;

        repeat (2) @(negedge clk);

        if ((B_rts_n == 1'b1) && (A_tx_ready == 1'b0))
            $display("PASS: Flow control active");
        else
            $display("FAIL: Flow control");

        B_rx_ready = 1'b1;

        repeat (2) @(negedge clk);

        // Verify communication after flow control is released
        wait (A_tx_ready);
        @(negedge clk);
        A_tx_data  = 8'h5A;
        A_tx_valid = 1'b1;

        @(negedge clk);
        A_tx_valid = 1'b0;

        wait (B_rx_valid);
        #1;

        if (B_rx_data === 8'h5A)
            $display("PASS: B received %02h", B_rx_data);
        else
            $display("FAIL: B expected 5A, got %02h", B_rx_data);

        @(negedge clk);


        //====================================================
        // TEST 9: FRAME ERROR
        //====================================================

        $display("\\n[TEST 9] FRAME ERROR");

        // Force the receive line LOW
        force B_rx_pin = 1'b0;

        // Wait for the receiver to detect a framing error
        wait (B_rx_frame_err);
        release B_rx_pin;

        $display("PASS: Frame error detected");
	#10000;
	
        //====================================================
        // SIMULATION COMPLETE
        //====================================================

        $display("\\n====================================");
        $display("       ALL 9 TESTS COMPLETED");
        $display("====================================");

        $finish;

    end

endmodule

