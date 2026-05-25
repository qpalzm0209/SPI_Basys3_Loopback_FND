`timescale 1ns / 1ps

module hex_digit_registers (
    input  logic       clk,
    input  logic       reset,
    input  logic       write_en,
    input  logic [1:0] digit_index,
    input  logic [3:0] digit_value,
    output logic [15:0] digits
);
    always_ff @(posedge clk, posedge reset) begin
        if (reset) begin
            digits <= 16'h0000;
        end else if (write_en) begin
            case (digit_index)
                2'd0: digits[3:0]    <= digit_value;
                2'd1: digits[7:4]    <= digit_value;
                2'd2: digits[11:8]   <= digit_value;
                2'd3: digits[15:12]  <= digit_value;
                default: digits       <= digits;
            endcase
        end
    end
endmodule
