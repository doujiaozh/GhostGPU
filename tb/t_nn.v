`timescale 1ns/1ps
module t_nn;
reg clk,rst,hw,s,v;
reg [8:0] ha;
reg [31:0] hd;
wire [31:0] hq;
wire d,f;
reg [31:0] x[0:63];
reg [31:0] w[0:63];
integer i,idx;
integer case_id,expect_id;
reg [31:0] maxv,val;

g u(.clk(clk),.rst(rst),.hw(hw),.ha(ha),.hd(hd),.hq(hq),.s(s),.v(v),.d(d),.f(f));

always #5 clk=~clk;

task wr;
input [8:0] a;
input [31:0] d;
begin
@(negedge clk);
hw=1;
ha=a;
hd=d;
end
endtask

initial begin
clk=0; rst=1; hw=0; s=0; v=0; ha=0; hd=0;

if (!$value$plusargs("CASE=%d", case_id)) case_id = 5;
if (!$value$plusargs("EXPECT=%d", expect_id)) expect_id = 5;

if (case_id == 5) begin
    $readmemh("data/nn_x_5.hex", x);
end else if (case_id == 2) begin
    $readmemh("data/nn_x_2.hex", x);
end else begin
    $display("NN_FAIL: unknown case %0d", case_id);
    $finish;
end

$readmemh("data/nn_w.hex", w);

#32; rst=0;

for(i=0;i<64;i=i+1) wr(i,x[i]);
for(i=0;i<64;i=i+1) wr(64+i,w[i]);

@(negedge clk); hw=0;
@(negedge clk); s=1;
@(negedge clk); s=0;
@(posedge d);
@(negedge clk);

idx=0; maxv=0;
for(i=0;i<8;i=i+1) begin
ha=9'h80+i; #1;
val=hq;
$display("Y%0d %0d",i,val);
if(val>maxv) begin maxv=val; idx=i; end
end

$display("NN_CASE %0d", case_id);
$display("NN_PRED %0d", idx);
if(idx==expect_id) $display("NN_PASS"); else $display("NN_FAIL");
$finish;
end
endmodule