`timescale 1ns / 1ps

module spi_hex_master_core (
    input  logic        clk,
    input  logic        reset,
    input  logic [7:0]  clk_div,
    input  logic        cpol,
    input  logic        cpha,
    input  logic        start_frame,
    input  logic [15:0] hex_value,
    output logic        busy,
    output logic        done,
    output logic        sclk,
    output logic        mosi,
    input  logic        miso,
    output logic        cs_n
);
    typedef enum logic [1:0] {
        FRAME_IDLE  = 2'b00,
        FRAME_START = 2'b01,
        FRAME_WAIT  = 2'b10,
        FRAME_DONE  = 2'b11
    } frame_state_e;

    frame_state_e state;

    logic [15:0] frame_latched;
    logic [1:0]  byte_index;
    logic [7:0]  tx_packet;
    logic        spi_start;
    logic [7:0]  unused_rx;
    logic        spi_done;
    logic        spi_busy;

    hex_packet_formatter formatter (
        .hex_value   (frame_latched),
        .digit_index (byte_index),
        .packet      (tx_packet)
    );

    spi_master master_byte (
        .clk     (clk),
        .reset   (reset),
        .clk_div (clk_div),
        .cpol    (cpol),
        .cpha    (cpha),
        .start   (spi_start),
        .tx_data (tx_packet),
        .rx_data (unused_rx),
        .done    (spi_done),
        .busy    (spi_busy),
        .sclk    (sclk),
        .mosi    (mosi),
        .miso    (miso),
        .cs_n    (cs_n)
    );

    assign busy = (state != FRAME_IDLE);

    always_ff @(posedge clk, posedge reset) begin
        if (reset) begin
            state        <= FRAME_IDLE;
            frame_latched <= 16'h0000;
            byte_index   <= 2'd0;
            spi_start    <= 1'b0;
            done         <= 1'b0;
        end else begin
            spi_start <= 1'b0;
            done      <= 1'b0;

            case (state)
                FRAME_IDLE: begin
                    if (start_frame) begin
                        frame_latched <= hex_value;
                        byte_index    <= 2'd0;
                        state         <= FRAME_START;
                    end
                end

                FRAME_START: begin
                    spi_start <= 1'b1;
                    state     <= FRAME_WAIT;
                end

                FRAME_WAIT: begin
                    if (spi_done) begin
                        if (byte_index == 2'd3) begin
                            state <= FRAME_DONE;
                        end else begin
                            byte_index <= byte_index + 1'b1;
                            state      <= FRAME_START;
                        end
                    end
                end

                FRAME_DONE: begin
                    done  <= 1'b1;
                    state <= FRAME_IDLE;
                end

                default: begin
                    state <= FRAME_IDLE;
                end
            endcase
        end
    end
endmodule
