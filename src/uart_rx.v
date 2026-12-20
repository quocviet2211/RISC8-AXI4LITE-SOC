`timescale 1ns/1ps
module uart_rx #(parameter CLKS_PER_BIT=868)(
 input wire clk, input wire rst_n, input wire rx,
 output reg [7:0] data, output reg done
);
 localparam IDLE=2'd0, START=2'd1, DATA=2'd2, STOP=2'd3;
 localparam HALF_BIT=(CLKS_PER_BIT-1)/2;
 reg [1:0] state; reg [15:0] clk_cnt; reg [2:0] bit_idx;
 reg rx1,rx2; reg [7:0] shreg;
 always @(posedge clk or negedge rst_n) begin
  if(!rst_n) begin rx1<=1'b1; rx2<=1'b1; end
  else begin rx1<=rx; rx2<=rx1; end
 end
 always @(posedge clk or negedge rst_n) begin
  if(!rst_n) begin state<=IDLE; clk_cnt<=0; bit_idx<=0; shreg<=0; data<=0; done<=0; end
  else begin
   done<=1'b0;
   case(state)
    IDLE: begin clk_cnt<=0; bit_idx<=0; if(!rx2) state<=START; end
    START: if(clk_cnt==HALF_BIT) begin clk_cnt<=0; if(!rx2) state<=DATA; else state<=IDLE; end else clk_cnt<=clk_cnt+1'b1;
    DATA: if(clk_cnt==CLKS_PER_BIT-1) begin clk_cnt<=0; shreg[bit_idx]<=rx2; if(bit_idx==7) state<=STOP; else bit_idx<=bit_idx+1'b1; end else clk_cnt<=clk_cnt+1'b1;
    STOP: if(clk_cnt==CLKS_PER_BIT-1) begin clk_cnt<=0; state<=IDLE; if(rx2) begin data<=shreg; done<=1'b1; end end else clk_cnt<=clk_cnt+1'b1;
    default: state<=IDLE;
   endcase
  end
 end
endmodule
