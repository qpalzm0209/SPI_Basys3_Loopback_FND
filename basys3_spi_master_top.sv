`timescale 1ns / 1ps

module basys3_spi_master_top (
    input  logic        clk,
    input  logic        btnC,
    input  logic [15:0] sw,
    output logic [15:0] led,
    output logic        spi_sclk,
    output logic        spi_mosi,
    input  logic        spi_miso,
    output logic        spi_cs_n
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

    assign led = sw_sync;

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
        .sclk        (spi_sclk),
        .mosi        (spi_mosi),
        .miso        (spi_miso),
        .cs_n        (spi_cs_n)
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
