`timescale 1ns/1ps
module t;
reg clk,rst,hw,s,v;
reg [8:0] ha;
reg [31:0] hd;
wire [31:0] hq;
wire d,f;
reg [31:0] a[0:63];
reg [31:0] b[0:63];
reg [31:0] e[0:63];
reg [63:0] t;
integer i,j,k,n;
g u(.clk(clk),.rst(rst),.hw(hw),.ha(ha),.hd(hd),.hq(hq),.s(s),.v(v),.d(d),.f(f));
always #5 clk=~clk;
task wr;
input [8:0] x;
input [31:0] y;
begin
@(negedge clk);
hw=1;
ha=x;
hd=y;
end
endtask
initial begin
clk=0;
rst=1;
hw=0;
s=0;
v=0;
ha=0;
hd=0;
$readmemh("data/a.hex",a);
$readmemh("data/b.hex",b);
#32;
rst=0;
for(i=0;i<64;i=i+1) wr(i,a[i]);
for(i=0;i<64;i=i+1) wr(64+i,b[i]);
@(negedge clk);
hw=0;
for(i=0;i<8;i=i+1)
for(j=0;j<8;j=j+1) begin
t=0;
for(k=0;k<8;k=k+1) t=t+a[i*8+k]*b[k*8+j];
e[i*8+j]=t[31:0];
end
@(negedge clk);
s=1;
@(negedge clk);
s=0;
@(posedge d);
@(negedge clk);
$display("C");
for(i=0;i<8;i=i+1) begin
$write("C%0d",i);
for(j=0;j<8;j=j+1) begin
ha=9'h80+i*8+j;
#1;
$write(" %0d",hq);
end
$display("");
end
n=0;
for(i=0;i<64;i=i+1) begin
ha=9'h80+i;
#1;
if(hq!==e[i]) n=n+1;
end
if(n==0) $display("PASS");
else $display("FAIL %0d",n);
@(negedge clk);
v=1;
@(posedge f);
@(negedge clk);
v=0;
$display("FB");
n=0;
for(i=0;i<8;i=i+1) begin
for(j=0;j<8;j=j+1) begin
ha=9'h100+i*8+j;
#1;
if(hq) n=n+1;
$write("%s",hq?"#":".");
end
$display("");
end
$display("PIX %0d",n);
$finish;
end

initial begin
  if ($test$plusargs("vcd")) begin
    $dumpfile("build/wave.vcd");
    $dumpvars(0, t);
  end
end
endmodule
