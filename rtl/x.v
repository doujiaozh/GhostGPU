`timescale 1ns/1ps
module x(input clk,input l,input [2047:0] a,input [2047:0] b,output [2047:0] q,output reg d);
reg [2047:0] r;
reg y;
reg [2:0] k;
integer i,j;
always @(posedge clk) begin
if(l) begin
y<=1;
k<=0;
d<=0;
for(i=0;i<64;i=i+1) r[i*32 +: 32]<=0;
end
else if(y) begin
for(i=0;i<8;i=i+1)
for(j=0;j<8;j=j+1)
r[(i*8+j)*32 +: 32]<=r[(i*8+j)*32 +: 32]+a[(i*8+k)*32 +: 32]*b[(k*8+j)*32 +: 32];
if(k==7) begin
y<=0;
d<=1;
end
else k<=k+1;
end
end
assign q=r;
endmodule
