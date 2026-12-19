`timescale 1ns/1ps
module z(input [2:0] x,input [2:0] y,output c);
wire signed [15:0] a,b,d;
assign a=10*((2*y+1)-2);
assign b=-6*((2*y+1)-2)-10*((2*x+1)-12);
assign d=-4*((2*y+1)-12)+10*((2*x+1)-6);
assign c=((a>=0)&&(b>=0)&&(d>=0))||((a<=0)&&(b<=0)&&(d<=0));
endmodule
