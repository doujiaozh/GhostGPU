`timescale 1ns/1ps
module g(input clk,input rst,input hw,input [8:0] ha,input [31:0] hd,output [31:0] hq,input s,input v,output d,output f);
wire [31:0] q;
wire [8:0] ga;
wire gw;
wire [31:0] gd;
wire [2047:0] a,b,c;
wire l,md;
m u0(.clk(clk),.hw(hw),.ha(ha),.hd(hd),.hq(hq),.ga(ga),.gw(gw),.gd(gd),.gq(q));
x u1(.clk(clk),.l(l),.a(a),.b(b),.q(c),.d(md));
s u2(.clk(clk),.rst(rst),.s(s),.v(v),.q(q),.a(a),.b(b),.c(c),.l(l),.md(md),.ga(ga),.gw(gw),.gd(gd),.d(d),.f(f));
endmodule
