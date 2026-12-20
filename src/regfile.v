`timescale 1ns/1ps
// Eight 8-bit registers; R0 is hard-wired to zero.
module regfile(
 input wire clk, input wire rst_n,
 input wire we, input wire [2:0] waddr, input wire [7:0] wdata,
 input wire [2:0] raddr_a, output wire [7:0] rdata_a,
 input wire [2:0] raddr_b, output wire [7:0] rdata_b
);
 reg [7:0] regs[0:7]; integer i;
 always @(posedge clk or negedge rst_n) begin
  if (!rst_n) begin for (i=0;i<8;i=i+1) regs[i] <= 8'h00; end
  else if (we && (waddr != 0)) regs[waddr] <= wdata;
 end
 assign rdata_a = (raddr_a==0) ? 8'h00 : regs[raddr_a];
 assign rdata_b = (raddr_b==0) ? 8'h00 : regs[raddr_b];
endmodule
