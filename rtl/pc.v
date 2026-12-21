`timescale 1ns / 1ps
module pc_reg#(parameter [31:0] RESET_VECTOR =32'b0)(
    input clk,
    input rst,
    input [31:0] pc_next,
    output reg [31:0] pc
    );
    
    always@(posedge clk) begin
    if(!rst) begin
    pc<=pc_next;
    end
    else begin
    pc<=RESET_VECTOR;
    end
    end
endmodule
