`timescale 1ns / 1ps

module hex_packet_decoder (
    input  logic [7:0] packet,
    output logic       write_en,
    output logic [1:0] digit_index,
    output logic [3:0] digit_value
);
    assign digit_index = packet[7:6];
    assign write_en    = (packet[5:4] == 2'b00);
    assign digit_value = packet[3:0];
endmodule
