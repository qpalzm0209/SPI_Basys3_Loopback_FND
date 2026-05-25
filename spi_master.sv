`timescale 1ns / 1ps

module spi_master (
    input  logic       clk,
    input  logic       reset,
    input  logic [7:0] clk_div,
    input  logic       cpol,
    input  logic       cpha,
    input  logic       start,
    input  logic [7:0] tx_data,
    output logic [7:0] rx_data,
    output logic       done,
    output logic       busy,
    output logic       sclk,
    output logic       mosi,
    input  logic       miso,
    output logic       cs_n
);
    typedef enum logic [1:0] {
        IDLE  = 2'b00,
        START = 2'b01,
        DATA  = 2'b10,
        STOP  = 2'b11
    } spi_state_e;

    spi_state_e state;

    logic [7:0] div_cnt;
    logic       half_tick;
    logic [7:0] tx_shift_reg;
    logic [7:0] rx_shift_reg;
    logic [2:0] bit_cnt;
    logic       sclk_r;
    logic       edge_is_leading;
    logic       sample_edge;

    assign sclk            = sclk_r;
    assign edge_is_leading = (sclk_r == cpol);
    assign sample_edge     = (cpha == 1'b0) ? edge_is_leading : ~edge_is_leading;

    always_ff @(posedge clk, posedge reset) begin
        if (reset) begin
            div_cnt   <= '0;
            half_tick <= 1'b0;
        end else if (state == DATA) begin
            half_tick <= 1'b0;
            if (div_cnt == clk_div) begin
                div_cnt   <= '0;
                half_tick <= 1'b1;
            end else begin
                div_cnt <= div_cnt + 1'b1;
            end
        end else begin
            div_cnt   <= '0;
            half_tick <= 1'b0;
        end
    end

    always_ff @(posedge clk, posedge reset) begin
        if (reset) begin
            state        <= IDLE;
            mosi         <= 1'b1;
            cs_n         <= 1'b1;
            busy         <= 1'b0;
            done         <= 1'b0;
            tx_shift_reg <= '0;
            rx_shift_reg <= '0;
            bit_cnt      <= '0;
            rx_data      <= '0;
            sclk_r       <= 1'b0;
        end else begin
            done <= 1'b0;

            case (state)
                IDLE: begin
                    mosi   <= 1'b1;
                    cs_n   <= 1'b1;
                    sclk_r <= cpol;
                    busy   <= 1'b0;

                    if (start) begin
                        tx_shift_reg <= tx_data;
                        rx_shift_reg <= '0;
                        bit_cnt      <= '0;
                        busy         <= 1'b1;
                        cs_n         <= 1'b0;
                        state        <= START;
                    end
                end

                START: begin
                    sclk_r <= cpol;

                    if (cpha == 1'b0) begin
                        mosi         <= tx_shift_reg[7];
                        tx_shift_reg <= {tx_shift_reg[6:0], 1'b0};
                    end

                    state <= DATA;
                end

                DATA: begin
                    if (half_tick) begin
                        sclk_r <= ~sclk_r;

                        if (sample_edge) begin
                            rx_shift_reg <= {rx_shift_reg[6:0], miso};

                            if (bit_cnt == 3'd7) begin
                                rx_data <= {rx_shift_reg[6:0], miso};

                                if (cpha == 1'b1) begin
                                    state <= STOP;
                                end
                            end else if (cpha == 1'b1) begin
                                bit_cnt <= bit_cnt + 1'b1;
                            end
                        end else begin
                            if (cpha == 1'b1) begin
                                mosi         <= tx_shift_reg[7];
                                tx_shift_reg <= {tx_shift_reg[6:0], 1'b0};
                            end else if (bit_cnt < 3'd7) begin
                                mosi         <= tx_shift_reg[7];
                                tx_shift_reg <= {tx_shift_reg[6:0], 1'b0};
                                bit_cnt      <= bit_cnt + 1'b1;
                            end else begin
                                state <= STOP;
                            end
                        end
                    end
                end

                STOP: begin
                    sclk_r <= cpol;
                    cs_n   <= 1'b1;
                    done   <= 1'b1;
                    busy   <= 1'b0;
                    mosi   <= 1'b1;
                    state  <= IDLE;
                end

                default: begin
                    state <= IDLE;
                end
            endcase
        end
    end

endmodule
