/*================================================================================
                             Baud Rate Generator
==================================================================================

Description:
    Generates a 'tick' pulse that is HIGH for one clock cycle (20ns at 50 MHz).

    OVERSAMPLE = 1 : 1 tick per bit (used by uart_tx)
    OVERSAMPLE = 16 : 16 tick per bit (used by uart_rx, samples at the 8th tick)

Design Engineer:
    Elaiza JaenaB.

Date:
    15 December 2026
--------------------------------------------------------------------------------*/
module baud_gen 
#(
    parameter int CLK_FREQ  =   50_000_000,
    parameter int BAUD_RATE  =  115_200,
    parameter int OVERSAMPLE  = 1
)
(  
    input logic clk, //use logic instead of reg or wire
    input logic rst_n,
    output logic tick
 );
    localparam int DIVISOR = CLK_FREQ/(BAUD_RATE*OVERSAMPLE);
    localparam CNT_WIDTH = $clog2(DIVISOR);

    logic [CNT_WIDTH-1:0] clk_cnt; // the same as [8:0], 9-bits 

    always @(posedge clk, negedge rst_n) begin
        if(!rst_n) begin
            clk_cnt <= '0; //9bits
            tick <= 1'b0; //1bit
        end
        else if (clk_cnt == DIVISOR-1) begin
            tick <= 1'b1;
            clk_cnt <= '0;
        end
        else begin
            clk_cnt <= clk_cnt +1'b1;
            tick <= 1'b0; // ensure tick last only 20ns
        end
    end

endmodule