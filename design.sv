// Code your design here
`timescale 1ns/1ns
`include "debounce.sv"
`include "clock_div.sv"
`include "fsm.sv"
`include "worm.sv"
module dan_negru#(parameter MODE = 0)
  (input clk, rst, start_b, stop_b, ena, output led_0, led_1, led_2);
  wire q_start_b, q_stop_b, clk_cd0, clk_cd1;
  
  localparam WIDTH_CD0_VALUE = (MODE == 1) ? 2  : 24;
  localparam MAX_CD0_VALUE   = (MODE == 1) ? 2 	: 10_000_000;
  localparam WIDTH_CD1_VALUE = (MODE == 1) ? 4  : 27;
  localparam MAX_CD1_VALUE   = (MODE == 1) ? 10 : 100_000_000;
  
  counter#(
    .WIDTH(WIDTH_CD0_VALUE),
    .MAX(MAX_CD0_VALUE)) 
  cd0(
    .en(ena),
    .rst(rst),
    .clk(clk),
    .div_clk(clk_cd0));
  
  counter#(
    .WIDTH(WIDTH_CD1_VALUE),
    .MAX(MAX_CD1_VALUE)) 
  cd1(
    .en(ena),
    .rst(rst),
    .clk(clk),
    .div_clk(clk_cd1));
  
  debounce d_start(
    .d(start_b),
    .rst(rst),
    .clk(clk_cd0),
    .q(q_start_b));
  
  debounce d_stop(
    .d(stop_b),
    .rst(rst),
    .clk(clk_cd0),
    .q(q_stop_b));
  
  control_fsm led_fsm(
    .start_b(q_start_b),
    .stop_b(q_stop_b),
    .rst(rst),
    .clk(clk_cd1),
    .led({led_2,led_1,led_0}));
 
endmodule : dan_negru