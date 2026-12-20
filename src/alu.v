`timescale 1ns/1ps
// P5-compatible RISC8 ALU. Opcodes match the P5 manual.
module alu(input wire [3:0] op, input wire [7:0] a, input wire [7:0] b, output reg [7:0] y);
 always @(*) begin
  case (op)
   4'h1: y = a + b;       // ADD
   4'h2: y = a - b;       // SUB
   4'h3: y = a & b;       // AND
   4'h4: y = a | b;       // OR
   4'h5: y = a ^ b;       // XOR
   4'h6: y = a << b[2:0]; // SHL
   4'h7: y = a >> b[2:0]; // SHR
   4'h8: y = b;           // LDI
   4'h9: y = a + b;       // ADDI
   default: y = 8'h00;
  endcase
 end
endmodule
