`timescale 1ns/1ps
module s(input clk,input rst,input s,input v,input [31:0] q,output reg [2047:0] a,output reg [2047:0] b,input [2047:0] c,output reg l,input md,output [8:0] ga,output gw,output [31:0] gd,output reg d,output reg f);
reg [3:0] st;
reg [6:0] n;
reg [5:0] i;
reg [1:0] j;
reg [31:0] u0,u1,u2,u3;
wire [5:0] p0,p1,p2,p3;
wire c0,c1,c2,c3;
assign p0=i;
assign p1=i+6'd1;
assign p2=i+6'd2;
assign p3=i+6'd3;
z z0(.x(p0[2:0]),.y(p0[5:3]),.c(c0));
z z1(.x(p1[2:0]),.y(p1[5:3]),.c(c1));
z z2(.x(p2[2:0]),.y(p2[5:3]),.c(c2));
z z3(.x(p3[2:0]),.y(p3[5:3]),.c(c3));
function [31:0] col;
input [5:0] p;
input m;
begin
col=m?((p[2:0]<<21)|(p[5:3]<<13)|32'h40):0;
end
endfunction
assign ga=(st==4'd1)?{2'b0,n}:(st==4'd4)?(9'h80+i):(9'h100+i+j);
assign gw=(st==4'd4)||(st==4'd8);
assign gd=(st==4'd4)?c[i*32 +: 32]:(j==0)?u0:(j==1)?u1:(j==2)?u2:u3;
always @(posedge clk) begin
if(rst) begin
st<=0;
n<=0;
i<=0;
j<=0;
l<=0;
d<=0;
f<=0;
end
else case(st)
0: begin
d<=0;
f<=0;
l<=0;
if(s) begin
n<=0;
st<=1;
end
else if(v) begin
i<=0;
st<=6;
end
end
1: begin
if(n<64) a[n*32 +: 32]<=q;
else b[(n-64)*32 +: 32]<=q;
if(n==127) st<=2;
else n<=n+1;
end
2: begin
l<=1;
st<=3;
end
3: begin
l<=0;
if(md) begin
i<=0;
st<=4;
end
end
4: begin
if(i==63) begin
d<=1;
st<=5;
end
else i<=i+1;
end
5: begin
d<=0;
st<=0;
end
6: begin
i<=0;
st<=7;
end
7: begin
u0<=col(p0,c0);
u1<=col(p1,c1);
u2<=col(p2,c2);
u3<=col(p3,c3);
j<=0;
st<=8;
end
8: begin
if(j==3) begin
if(i==60) begin
f<=1;
i<=0;
st<=9;
end
else begin
i<=i+4;
st<=7;
end
j<=0;
end
else j<=j+1;
end
9: begin
f<=0;
st<=0;
end
endcase
end
endmodule
