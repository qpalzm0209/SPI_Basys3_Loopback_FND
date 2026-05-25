`timescale 1ns / 1ps

module hex_packet_formatter (
    input  logic [15:0] hex_value,
    input  logic [1:0]  digit_index,
    output logic [7:0]  packet
);
    logic [3:0] digit_value;

    always_comb begin
        case (digit_index)
            2'd0: digit_value = hex_value[3:0];
            2'd1: digit_value = hex_value[7:4];
            2'd2: digit_value = hex_value[11:8];
            2'd3: digit_value = hex_value[15:12];
            default: digit_value = 4'h0;
        endcase

        packet = {digit_index, 2'b00, digit_value};
    end
endmodule
