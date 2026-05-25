`timescale 1ns / 1ps

module spi_mode0_slave_rx (
    input  logic       reset,
    input  logic       sclk,
    input  logic       cs_n,
    input  logic       mosi,
    output logic [7:0] packet_byte,
    output logic       packet_toggle,
    output logic       miso_data,
    output logic       miso_oe
);
    logic [7:0] rx_shift_reg;
    logic [2:0] bit_cnt;

    assign miso_data = 1'b0;
    assign miso_oe   = ~cs_n;

    always_ff @(posedge sclk, posedge cs_n, posedge reset) begin
        if (reset) begin
            rx_shift_reg  <= 8'h00;
            bit_cnt       <= 3'd0;
            packet_byte   <= 8'h00;
            packet_toggle <= 1'b0;
        end else if (cs_n) begin
            rx_shift_reg <= 8'h00;
            bit_cnt      <= 3'd0;
        end else begin
            if (bit_cnt == 3'd7) begin
                packet_byte   <= {rx_shift_reg[6:0], mosi};
                packet_toggle <= ~packet_toggle;
                rx_shift_reg  <= 8'h00;
                bit_cnt       <= 3'd0;
            end else begin
                rx_shift_reg <= {rx_shift_reg[6:0], mosi};
                bit_cnt      <= bit_cnt + 1'b1;
            end
        end
    end
endmodule
