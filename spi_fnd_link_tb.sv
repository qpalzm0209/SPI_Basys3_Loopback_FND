`timescale 1ns / 1ps

module spi_fnd_link_tb;
    logic        clk;
    logic        reset;
    logic [15:0] hex_value;
    logic        start_frame;
    logic        master_busy;
    logic        master_done;
    logic        spi_sclk;
    logic        spi_mosi;
    tri          spi_miso;
    logic        spi_cs_n;
    logic [15:0] digits;
    logic [7:0]  last_packet;
    logic        miso_data;
    logic        miso_oe;

    spi_hex_master_core master_core (
        .clk         (clk),
        .reset       (reset),
        .clk_div     (8'd1),
        .cpol        (1'b0),
        .cpha        (1'b0),
        .start_frame (start_frame),
        .hex_value   (hex_value),
        .busy        (master_busy),
        .done        (master_done),
        .sclk        (spi_sclk),
        .mosi        (spi_mosi),
        .miso        (spi_miso),
        .cs_n        (spi_cs_n)
    );

    assign spi_miso = miso_oe ? miso_data : 1'bz;

    spi_fnd_slave_core slave_core (
        .clk           (clk),
        .reset         (reset),
        .spi_sclk      (spi_sclk),
        .spi_mosi      (spi_mosi),
        .spi_cs_n      (spi_cs_n),
        .spi_miso_data (miso_data),
        .spi_miso_oe   (miso_oe),
        .digits        (digits),
        .last_packet   (last_packet)
    );

    initial clk = 1'b0;
    always #5 clk = ~clk;

    task automatic send_and_check(input logic [15:0] value);
        begin
            hex_value    = value;
            start_frame  = 1'b1;
            @(posedge clk);
            start_frame  = 1'b0;

            wait (master_done == 1'b1);
            repeat (8) @(posedge clk);

            if (digits !== value) begin
                $error("Digit update mismatch: expected %04h, got %04h", value, digits);
                $fatal;
            end
        end
    endtask

    initial begin
        reset       = 1'b1;
        hex_value   = 16'h0000;
        start_frame = 1'b0;

        #30;
        reset = 1'b0;
        repeat (4) @(posedge clk);

        send_and_check(16'h1234);
        send_and_check(16'hBEEF);
        send_and_check(16'h0ACE);

        $display("PASS: SPI FND link updated digits correctly");
        $finish;
    end
endmodule
