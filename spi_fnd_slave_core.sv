`timescale 1ns / 1ps

module spi_fnd_slave_core (
    input  logic        clk,
    input  logic        reset,
    input  logic        spi_sclk,
    input  logic        spi_mosi,
    input  logic        spi_cs_n,
    output logic        spi_miso_data,
    output logic        spi_miso_oe,
    output logic [15:0] digits,
    output logic [7:0]  last_packet
);
    logic [7:0] packet_sclk;
    logic       packet_toggle_sclk;
    logic       packet_pulse_sys;
    logic [7:0] packet_sys;
    logic       write_en;
    logic [1:0] digit_index;
    logic [3:0] digit_value;

    spi_mode0_slave_rx spi_rx (
        .reset        (reset),
        .sclk         (spi_sclk),
        .cs_n         (spi_cs_n),
        .mosi         (spi_mosi),
        .packet_byte  (packet_sclk),
        .packet_toggle(packet_toggle_sclk),
        .miso_data    (spi_miso_data),
        .miso_oe      (spi_miso_oe)
    );

    toggle_bus_sync #(
        .WIDTH(8)
    ) packet_cdc (
        .clk        (clk),
        .reset      (reset),
        .src_toggle (packet_toggle_sclk),
        .src_data   (packet_sclk),
        .dst_pulse  (packet_pulse_sys),
        .dst_data   (packet_sys)
    );

    hex_packet_decoder decoder (
        .packet      (packet_sys),
        .write_en    (write_en),
        .digit_index (digit_index),
        .digit_value (digit_value)
    );

    hex_digit_registers digit_bank (
        .clk         (clk),
        .reset       (reset),
        .write_en    (packet_pulse_sys && write_en),
        .digit_index (digit_index),
        .digit_value (digit_value),
        .digits      (digits)
    );

    always_ff @(posedge clk, posedge reset) begin
        if (reset) begin
            last_packet <= 8'h00;
        end else if (packet_pulse_sys) begin
            last_packet <= packet_sys;
        end
    end
endmodule
