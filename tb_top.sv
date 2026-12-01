`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 14.10.2026 22:23:35
// Design Name: 
// Module Name: top_module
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
`timescale 1ns/1ps

module tb_top;
    import apb_pkg::*;

    parameter int SIZE       = 32;
    parameter int ADDR_WIDTH = 32;

    logic pclk = 1'b0;
    logic reset_n;

    always #5 pclk = ~pclk; // 100 MHz (10 ns period)

    apb_if vif (
        .pclk(pclk),
        .reset_n(reset_n)
    );

    apb_master dut (
        .pclk(pclk),
        .reset_n(reset_n),
        .transfer(vif.transfer),
        .addr(vif.paddr),
        .pready(vif.pready),
        .prdata(vif.prdata),
        .paddr(vif.paddr),
        .pselx(vif.pselx),
        .penable(vif.penable),
        .pwdata(vif.pwdata),
        .pwrite(vif.pwrite)
    );

    mailbox #(Transaction #(SIZE)) gen2drv_mbx;
    mailbox #(Transaction #(SIZE)) drv2mon_mbx;
    mailbox #(Transaction #(SIZE)) mon2scb_mbx;

    Generator  #(SIZE, ADDR_WIDTH) gen;
    Driver     #(SIZE, ADDR_WIDTH) drv;
    Monitor    #(SIZE)             mon;
    Scoreboard #(SIZE, ADDR_WIDTH) scb;

    initial begin
        reset_n = 1'b0;
        #22;
        reset_n = 1'b1;
    end

    initial begin
        $dumpfile("apb_waves.vcd");
        $dumpvars(0, tb_top);
        gen2drv_mbx = new();
        drv2mon_mbx = new();
        mon2scb_mbx = new();

        gen = new(gen2drv_mbx, 20);
        drv = new(gen2drv_mbx, drv2mon_mbx, vif, gen.drv_done);
        mon = new(vif, mon2scb_mbx); // Match to your Monitor::new signature
        scb = new(mon2scb_mbx);

        fork
            gen.main();
            drv.main();
            mon.main();
            scb.main();
        join_none

        @(gen.ended);
        #100;
        $finish;
    end
endmodule
