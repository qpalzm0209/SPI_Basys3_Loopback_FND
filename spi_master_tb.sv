`timescale 1ns / 1ps

module spi_master_tb;
    logic       clk;
    logic       reset;
    logic [7:0] clk_div;
    logic       cpol;
    logic       cpha;
    logic       start;
    logic [7:0] tx_data;
    logic       miso;
    logic [7:0] rx_data;
    logic       done;
    logic       busy;
    logic       sclk;
    logic       mosi;
    logic       cs_n;

    logic [7:0] expected_rx;
    logic [7:0] miso_shift;
    logic [7:0] observed_tx;
    integer     tx_bit_idx;
    integer     mode;

    spi_master dut (
        .clk     (clk),
        .reset   (reset),
        .clk_div (clk_div),
        .cpol    (cpol),
        .cpha    (cpha),
        .start   (start),
        .tx_data (tx_data),
        .miso    (miso),
        .rx_data (rx_data),
        .done    (done),
        .busy    (busy),
        .sclk    (sclk),
        .mosi    (mosi),
        .cs_n    (cs_n)
    );

    initial clk = 1'b0;
    always #5 clk = ~clk;

    task automatic run_transfer (
        input logic mode_cpol,
        input logic mode_cpha,
        input logic [7:0] tx_byte,
        input logic [7:0] rx_byte
    );
        begin
            cpol        = mode_cpol;
            cpha        = mode_cpha;
            tx_data     = tx_byte;
            expected_rx = rx_byte;
            miso_shift  = rx_byte;
            observed_tx = '0;
            tx_bit_idx  = 7;
            miso        = 1'b0;

            repeat (2) @(posedge clk);

            if (sclk !== cpol || cs_n !== 1'b1 || busy !== 1'b0) begin
                $error("Idle mismatch before start: cpol=%0b cpha=%0b sclk=%0b cs_n=%0b busy=%0b",
                       cpol, cpha, sclk, cs_n, busy);
                $fatal;
            end

            start = 1'b1;
            @(posedge clk);
            start = 1'b0;

            wait (done == 1'b1);
            @(posedge clk);

            if (rx_data !== expected_rx) begin
                $error("RX mismatch: mode=%0d expected %02h, got %02h",
                       {cpol, cpha}, expected_rx, rx_data);
                $fatal;
            end

            if (observed_tx !== tx_data) begin
                $error("TX mismatch: mode=%0d expected %02h, got %02h",
                       {cpol, cpha}, tx_data, observed_tx);
                $fatal;
            end

            if (busy !== 1'b0 || cs_n !== 1'b1 || sclk !== cpol) begin
                $error("Bus did not return to idle cleanly: mode=%0d sclk=%0b cs_n=%0b busy=%0b",
                       {cpol, cpha}, sclk, cs_n, busy);
                $fatal;
            end

            $display("PASS: mode=%0d tx=%02h rx=%02h", {cpol, cpha}, observed_tx, rx_data);
        end
    endtask

    initial begin
        reset       = 1'b1;
        clk_div     = 8'd1;
        cpol        = 1'b0;
        cpha        = 1'b0;
        start       = 1'b0;
        tx_data     = 8'h00;
        expected_rx = 8'h00;
        miso_shift  = 8'h00;
        observed_tx = '0;
        tx_bit_idx  = 7;
        miso        = 1'b0;

        #30;
        reset = 1'b0;

        for (mode = 0; mode < 4; mode = mode + 1) begin
            run_transfer(mode[1], mode[0], 8'hA5 ^ mode[7:0], 8'h3C ^ {6'b0, mode[1:0]});
        end

        $display("ALL MODES PASS");
        $finish;
    end

    always @(negedge cs_n) begin
        if (cpha == 1'b0) begin
            miso      <= miso_shift[7];
            miso_shift <= {miso_shift[6:0], 1'b0};
        end
    end

    always @(posedge sclk or negedge sclk) begin
        if (!cs_n) begin
            if ((cpha == 1'b0 && sclk != cpol) || (cpha == 1'b1 && sclk == cpol)) begin
                observed_tx[tx_bit_idx] <= mosi;
                if (tx_bit_idx > 0) begin
                    tx_bit_idx <= tx_bit_idx - 1;
                end
            end else begin
                miso      <= miso_shift[7];
                miso_shift <= {miso_shift[6:0], 1'b0};
            end
        end
    end
endmodule
