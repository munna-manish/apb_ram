`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 07.10.2026 21:43:54
// Design Name: 
// Module Name: generator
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

class Transaction #(parameter SIZE=32, parameter ADDR_WIDTH = 32);
    rand bit [SIZE-1:0] pwdata;
    bit [SIZE-1:0] prdata;
    rand bit pwrite;
    rand bit [ADDR_WIDTH-1:0] paddr;
    constraint activity {
        pwrite dist {1:=80, 0:=20};
    }
    function void display(string name);
        if (pwrite)
            $display("[%0t] [%s] Write Data: %0h | Addr: %0h | Write signal: %b",$time,name,pwdata,paddr,pwrite);
        else
            $display("[%0t] [%s] Read Data: %0h | Addr: %0h",$time,name,prdata,paddr);
    endfunction
endclass

class Generator #(parameter int SIZE = 32, parameter int ADDR_WIDTH = 32);
    Transaction #(SIZE) trx;
    mailbox #(Transaction #(SIZE)) mbx;
    event drv_done;
    event ended;
    int repeat_count;

    function new(mailbox #(Transaction #(SIZE)) mbx, int count);
        this.mbx = mbx;
        this.drv_done = drv_done;
        this.repeat_count = count;
    endfunction

    task main();
        bit [ADDR_WIDTH-1:0] last_addr;
        bit [SIZE-1:0]       last_wdata;
        bit                  have_written = 1'b0;

        repeat (repeat_count) begin
            trx = new();
            if (have_written && ($urandom_range(0, 1) == 0)) begin
                assert(trx.randomize() with {
                    pwrite == 1'b0;
                    paddr  == last_addr;
                });
            end
            else begin
                assert(trx.randomize() with {
                    pwrite == 1'b1;
                    paddr inside {[32'h0000_0000 : 32'h0000_00FF]};
                });
                last_addr  = trx.paddr;
                last_wdata = trx.pwdata;
                have_written = 1'b1;
            end

            trx.display("GEN");
            mbx.put(trx);
            @(drv_done);
        end
        ->ended;
    endtask
endclass
