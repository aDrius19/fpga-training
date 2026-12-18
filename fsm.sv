`timescale 1ns/1ns
module control_fsm(input clk, rst, start_b, stop_b, output [2:0] led);
  localparam [2:0] STATE_RST  = 3'd0,
                   STATE_OFF  = 3'd1,
                   STATE_LED1 = 3'd2,
                   STATE_LED2 = 3'd3,
                   STATE_ON   = 3'd4;

  reg [2:0] state_ff, state_nxt, led_ff, led_nxt;
  reg       blink_ff, blink_nxt, up_ff, up_nxt;
  reg [1:0] count_ff, count_nxt;
  reg       paused_ff, paused_nxt;
  reg       stop_d;

  assign led = led_ff;

  always @* begin
    state_nxt = state_ff;
    led_nxt   = led_ff;
    blink_nxt = blink_ff;
    count_nxt = count_ff;
    up_nxt    = up_ff;
    paused_nxt = paused_ff;
    
    // Pause control: stop toggles, start resumes
    if (stop_b & ~stop_d) begin
      paused_nxt = ~paused_ff;
    end
    if (start_b) begin
      paused_nxt = 1'b0;
    end

    case (state_ff)
      STATE_RST: begin
        state_nxt = STATE_OFF;
        led_nxt   = 3'b000;
      end
      STATE_OFF: begin
        if (start_b) begin
          state_nxt = STATE_LED1;
          up_nxt    = 1'b1;
          led_nxt   = 3'b100;
        end
        if (blink_ff) begin
          state_nxt = STATE_ON;
          led_nxt   = 3'b111;
        end
      end
      STATE_LED1: begin
        if (up_ff) begin 
          state_nxt = STATE_LED2; 
          led_nxt = 3'b110; 
        end else begin
          state_nxt = STATE_OFF;  
          led_nxt = 3'b000; 
        end
      end
      STATE_LED2: begin
        if (up_ff) begin 
          state_nxt = STATE_ON;   
          led_nxt = 3'b111; 
        end else begin
          state_nxt = STATE_LED1; 
          led_nxt = 3'b100; 
        end
      end
      STATE_ON: begin
        if (count_ff == 2'b11) begin
          state_nxt = STATE_LED2;
          up_nxt    = 1'b0;
          count_nxt = 2'b00;
          blink_nxt = 1'b0;
          led_nxt   = 3'b110;
        end else begin
          state_nxt = STATE_OFF;
          count_nxt = count_ff + 1'b1;
          blink_nxt = 1'b1;
          led_nxt   = 3'b000;
        end
      end
      default: state_nxt = STATE_RST;
    endcase
  end

  always @(posedge clk or posedge rst) begin
    if (rst) begin
      state_ff  <= STATE_RST;
      led_ff    <= 3'b0;
      blink_ff  <= 1'b0;
      count_ff  <= 2'b0;
      up_ff     <= 1'b0;
      paused_ff <= 1'b0;
      stop_d    <= 1'b0;
    end else begin
      stop_d    <= stop_b;
      paused_ff <= paused_nxt;
      if (~paused_ff & ~paused_nxt) begin
        state_ff <= state_nxt;
        led_ff   <= led_nxt;
        blink_ff <= blink_nxt;
        count_ff <= count_nxt;
        up_ff    <= up_nxt;
      end
    end
  end
endmodule