`timescale 1ns / 1ps

module basys3_spi_slave_top (
    input  logic       clk,
    input  logic       btnC,
    output logic [15:0] led,
    output logic [6:0] seg,
    output logic       dp,
    output logic [3:0] an,
    input  logic       spi_sclk,
    input  logic       spi_mosi,
    inout  wire        spi_miso,
    input  logic       spi_cs_n
);
    logic [15:0] digits;
    logic [7:0]  last_packet;
    logic        miso_data;
    logic        miso_oe;

    assign spi_miso = miso_oe ? miso_data : 1'bz;
    assign led      = digits;

    spi_fnd_slave_core slave_core (
        .clk           (clk),
        .reset         (btnC),
        .spi_sclk      (spi_sclk),
        .spi_mosi      (spi_mosi),
        .spi_cs_n      (spi_cs_n),
        .spi_miso_data (miso_data),
        .spi_miso_oe   (miso_oe),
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
endmodule
