`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 12.10.2026 20:29:48
// Design Name: 
// Module Name: scoreboard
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

class Scoreboard #(parameter int SIZE = 32, parameter int ADDR_WIDTH = 32);
    mailbox #(Transaction #(SIZE)) mbx;
    bit [SIZE-1:0] ref_mem [bit [ADDR_WIDTH-1:0]];

    function new(mailbox #(Transaction #(SIZE)) mbx);
        this.mbx = mbx;
    endfunction

    task main();
        Transaction #(SIZE) trx;
        forever begin
            mbx.get(trx);
            if (trx.pwrite == 1'b1) begin
                ref_mem[trx.paddr] = trx.pwdata;
                $display("[SCB] [%0t] WRITE recorded -> Addr: %0h | Data: %0h",
                         $time, trx.paddr, trx.pwdata);
            end
            else begin
                if (ref_mem.exists(trx.paddr)) begin
                    if (ref_mem[trx.paddr] === trx.prdata) begin
                        $display("[SCB] [%0t] READ MATCH   -> Addr: %0h | Exp: %0h | Act: %0h",
                                 $time, trx.paddr, ref_mem[trx.paddr], trx.prdata);
                    end
                    else begin
                        $error("[SCB] [%0t] READ MISMATCH -> Addr: %0h | Exp: %0h | Act: %0h",
                               $time, trx.paddr, ref_mem[trx.paddr], trx.prdata);
                    end
                end
                else begin
                    $display("[SCB] [%0t] READ unwritten Addr: %0h | Act: %0h",
                             $time, trx.paddr, trx.prdata);
                end
            end
        end
    endtask
endclass
