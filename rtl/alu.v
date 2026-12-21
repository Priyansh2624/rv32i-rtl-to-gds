`timescale 1ns / 1ps
`include "rv32i_defines.vh"
module alu(
input [31:0]a,
input [31:0]b,
input [3:0]ctrl,
output reg [31:0]result
);

always@(*) begin
case(ctrl)
`ALU_ADD:result=a+b;  //addition
`ALU_SUB:result=a+(~b)+32'd1; //2's complement subtraction
`ALU_AND:result=a&b; //bitwise AND
`ALU_OR:result=a|b; //bitwise OR
`ALU_XOR:result=a^b; //bitwise XOR
`ALU_SLL:result=a<<b[4:0]; //SLL
`ALU_SRL:result=a>>b[4:0]; //SRL
`ALU_SRA: result = $signed(a) >>> b[4:0];
`ALU_SLT:result= ($signed(a)<$signed(b)) ? 32'd1:32'd0; //signed comparision
`ALU_SLTU:result= (a<b) ? 32'd1:32'd0; //unsigned comparision
`ALU_PASS_B:result=b;
default:result=32'd0;
endcase
end
endmodule
