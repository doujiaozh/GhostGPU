`timescale 1ns/1ps
module m(input clk,input hw,input [8:0] ha,input [31:0] hd,output [31:0] hq,input [8:0] ga,input gw,input [31:0] gd,output [31:0] gq);
reg [31:0] q[0:511];
always @(posedge clk) begin
if(hw) q[ha]<=hd;
else if(gw) q[ga]<=gd;
end
assign hq=q[ha];
assign gq=q[ga];
endmodule
