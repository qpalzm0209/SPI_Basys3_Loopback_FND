`timescale 1ns / 1ps

module sevenseg_scanner (
    input  logic        clk,
    input  logic        reset,
    input  logic [15:0] digits,
    output logic [6:0]  seg,
    output logic        dp,
    output logic [3:0]  an
);
    logic [16:0] refresh_cnt;
    logic [1:0]  scan_sel;
    logic [3:0]  active_digit;

    hex_to_7seg seg_decoder (
        .hex_digit (active_digit),
        .seg_n     (seg)
    );

    always_ff @(posedge clk, posedge reset) begin
        if (reset) begin
            refresh_cnt <= '0;
        end else begin
            refresh_cnt <= refresh_cnt + 1'b1;
        end
    end

    assign scan_sel = refresh_cnt[16:15];
    assign dp       = 1'b1;

    always_comb begin
        case (scan_sel)
            2'd0: begin
                active_digit = digits[3:0];
                an           = 4'b1110;
            end
            2'd1: begin
                active_digit = digits[7:4];
                an           = 4'b1101;
            end
            2'd2: begin
                active_digit = digits[11:8];
                an           = 4'b1011;
            end
            2'd3: begin
                active_digit = digits[15:12];
                an           = 4'b0111;
            end
            default: begin
                active_digit = 4'h0;
                an           = 4'b1111;
            end
        endcase
    end
endmodule
