`timescale 1ns / 1ps

module toggle_bus_sync #(
    parameter integer WIDTH = 8
) (
    input  logic             clk,
    input  logic             reset,
    input  logic             src_toggle,
    input  logic [WIDTH-1:0] src_data,
    output logic             dst_pulse,
    output logic [WIDTH-1:0] dst_data
);
    (* ASYNC_REG = "TRUE" *) logic toggle_meta;
    (* ASYNC_REG = "TRUE" *) logic toggle_sync;
    logic toggle_sync_d;

    always_ff @(posedge clk, posedge reset) begin
        if (reset) begin
            toggle_meta   <= 1'b0;
            toggle_sync   <= 1'b0;
            toggle_sync_d <= 1'b0;
            dst_pulse     <= 1'b0;
            dst_data      <= '0;
        end else begin
            toggle_meta   <= src_toggle;
            toggle_sync   <= toggle_meta;
            toggle_sync_d <= toggle_sync;
            dst_pulse     <= toggle_sync ^ toggle_sync_d;

            if (toggle_sync ^ toggle_sync_d) begin
                dst_data <= src_data;
            end
        end
    end
endmodule
