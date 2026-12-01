`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 08.10.2026 20:55:49
// Design Name: 
// Module Name: driver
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
class Driver #(parameter int SIZE = 32, parameter int ADDR_WIDTH = 32);
    virtual apb_if vif;
    mailbox #(Transaction #(SIZE)) gen2drv_mbx;
    mailbox #(Transaction #(SIZE)) drv2mon_mbx;
    event drv_done;

    bit [SIZE-1:0] slave_mem [bit [ADDR_WIDTH-1:0]];

    function new(
        mailbox #(Transaction #(SIZE)) gen2drv_mbx,
        mailbox #(Transaction #(SIZE)) drv2mon_mbx,
        virtual apb_if vif,
        event drv_done
    );
        this.gen2drv_mbx = gen2drv_mbx;
        this.drv2mon_mbx = drv2mon_mbx;
        this.vif         = vif;
        this.drv_done    = drv_done;
    endfunction

    task main();
        Transaction #(SIZE) trx;

        vif.transfer <= 1'b0;
        vif.pready   <= 1'b0;
        vif.prdata   <= 1'b0;
        vif.paddr     <= 1'b0;
        vif.pwdata   <= 1'b0;
        vif.pwrite    <= 1'b0;

        @(posedge vif.reset_n);
        @(posedge vif.pclk);

        forever begin
            gen2drv_mbx.get(trx);

            @(posedge vif.pclk);
            vif.paddr    <= trx.paddr;
            vif.pwdata   <= trx.pwdata;
            vif.pwrite    <= trx.pwrite;
            vif.transfer <= 1'b1;
            
            @(posedge vif.pclk);
            while (vif.pselx === 1'b0) begin
                @(posedge vif.pclk);
            end
            vif.transfer <= 1'b0;

            while (vif.penable !== 1'b1) begin
                @(posedge vif.pclk);
            end

            if (vif.pwrite) begin
                slave_mem[vif.paddr] = vif.pwdata;
                vif.pready <= 1'b1;
            end
            else begin
                vif.prdata <= slave_mem.exists(vif.paddr) ? slave_mem[vif.paddr] : 32'hDEAD_BEEF;
                vif.pready <= 1'b1;
            end

            @(posedge vif.pclk);
            trx.prdata = vif.prdata;
            vif.pready <= 1'b0;
            vif.prdata <= '0;

            drv2mon_mbx.put(trx);
            ->drv_done;
        end
    endtask
endclass
