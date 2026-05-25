`timescale 1ns / 1ps

module basys3_spi_loopback_top (
    input  logic        clk,
    input  logic        btnC,
    input  logic [15:0] sw,
    output logic [15:0] led,
    output logic [6:0]  seg,
    output logic        dp,
    output logic [3:0]  an,
    output logic        ja_sclk,
    output logic        ja_mosi,
    input  logic        ja_miso,
    output logic        ja_cs_n,
    input  logic        jb_sclk,
    input  logic        jb_mosi,
    output logic        jb_miso,
    input  logic        jb_cs_n
);
    localparam logic [7:0] CLK_DIV = 8'd24;
    localparam logic       CPOL    = 1'b0;
    localparam logic       CPHA    = 1'b0;

    logic [15:0] sw_meta;
    logic [15:0] sw_sync;
    logic [15:0] queued_value;
    logic [15:0] last_seen_value;
    logic        send_pending;
    logic        start_frame;
    logic        frame_busy;
    logic        frame_done;

    logic [15:0] digits;
    logic [7:0]  last_packet;
    logic        slave_miso_data;
    logic        slave_miso_oe;

    assign jb_miso = slave_miso_oe ? slave_miso_data : 1'b0;
    assign led     = digits;

    spi_hex_master_core master_core (
        .clk         (clk),
        .reset       (btnC),
        .clk_div     (CLK_DIV),
        .cpol        (CPOL),
        .cpha        (CPHA),
        .start_frame (start_frame),
        .hex_value   (queued_value),
        .busy        (frame_busy),
        .done        (frame_done),
        .sclk        (ja_sclk),
        .mosi        (ja_mosi),
        .miso        (ja_miso),
        .cs_n        (ja_cs_n)
    );

    spi_fnd_slave_core slave_core (
        .clk           (clk),
        .reset         (btnC),
        .spi_sclk      (jb_sclk),
        .spi_mosi      (jb_mosi),
        .spi_cs_n      (jb_cs_n),
        .spi_miso_data (slave_miso_data),
        .spi_miso_oe   (slave_miso_oe),
        .digits        (digits),
        .last_packet   (last_packet)
    );

    sevenseg_scanner display_scan (
        .clk    (clk),
        .reset  (btnC),
        .digits (digits),
        .seg    (seg),
        .dp     (dp),
        .an     (an)
    );

    always_ff @(posedge clk, posedge btnC) begin
        if (btnC) begin
            sw_meta         <= 16'h0000;
            sw_sync         <= 16'h0000;
            queued_value    <= 16'h0000;
            last_seen_value <= 16'hFFFF;
            send_pending    <= 1'b0;
            start_frame     <= 1'b0;
        end else begin
            sw_meta     <= sw;
            sw_sync     <= sw_meta;
            start_frame <= 1'b0;

            if (sw_sync != last_seen_value) begin
                last_seen_value <= sw_sync;
                queued_value    <= sw_sync;
                send_pending    <= 1'b1;
            end

            if (!frame_busy && send_pending) begin
                start_frame  <= 1'b1;
                send_pending <= 1'b0;
            end
        end
    end
endmodule
