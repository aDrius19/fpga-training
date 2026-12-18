// Code your testbench here
// or browse Examples
`timescale 1ns/1ns
module tb_top();
  reg  clk, rst, start_b, stop_b, ena;
  wire led_0, led_1, led_2;
  
  dan_negru#(1) dn1(clk,rst,start_b,stop_b,ena,led_0,led_1,led_2);
  
  initial begin
    clk = 0;
    forever #2 clk = !clk;
  end
  initial begin
    rst      = 1'b1;
    start_b  = 1'b0;
    stop_b   = 1'b0;
    ena 	 = 1'b1;
    #3 rst   = 1'b0;
    #20;
    
    // start the sequence
    start_b = 1'b1;
    #20 start_b = 1'b0;

    // pause with stop_b, stay paused aprox. 40 ns
    #25 stop_b = 1'b1;
    #5  stop_b = 1'b0;
    #40;

    // press stop_b again to resume
    stop_b = 1'b1;
    #5  stop_b = 1'b0;
    #40;

    // start_b again, then pause again
    start_b = 1'b1;
    #15 start_b = 1'b0;
    #10 stop_b = 1'b1;
    #5  stop_b = 1'b0;
    #20;

    // resume with start_b this time
    start_b = 1'b1;
    #5  start_b = 1'b0;
    #40;
    $finish();
  end
  initial begin
    $dumpfile("dump.vcd"); 
    $dumpvars;
  end
endmodule