`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 2026/04/14 16:18:47
// Design Name: 
// Module Name: tb_spi_master
// Project Name: 
// Target Devices: 
// Tool Versions: 
// Description: 
// 
// Dependencies: 
// 
// Revision:
// Revision 0.01 - File Created
// Additional Comments:
// 
//////////////////////////////////////////////////////////////////////////////////


module tb_spi_master ();

    logic       clk;
    logic       reset;
    logic [7:0] clk_div;
    logic       start;
    logic       tx_data;
    logic [7:0] rx_data;
    logic       done;
    logic       busy;
    logic       sclk;
    logic       mosi;
    logic       miso;
    logic       cs_n;

    
    always #5 clk = ~clk;
    assign miso = mosi;

    spi_master dut (
        .clk    (clk),
        .reset  (reset),
        .clk_div(clk_div),
        .start  (start),
        .tx_data(tx_data),
        .rx_data(rx_data),
        .done   (done),
        .busy   (busy),
        .sclk   (sclk),
        .mosi   (mosi),
        .miso   (miso),
        .cs_n   (cs_n)
    );

    initial begin
        clk   = 0;
        reset = 1;
        repeat (3) @(posedge clk);
        reset = 0;
        @(posedge clk);
        clk_div = 4;
        miso = 1'b0;
        @(posedge clk);
        tx_data = 8'haa;
        start   = 1'b1;
        @(posedge clk);
        start = 1'b0;
        @(posedge clk);
        $stop;
    end
endmodule
