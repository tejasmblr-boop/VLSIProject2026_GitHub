// FPGA top level for Part I hardware tests (Real Digital Boolean Board, XC7S50-CSG324, 100 MHz clock)
//   sw[3:0]=a  sw[7:4]=b  sw[8]=cin        led[3:0]=sum  led[4]=cout
//   sw[15:14] = test mode:  00 manual (switches)  01 counting vectors (new vector every 2^22 clocks, about 42 ms)
//                           10 worst case: a=1111 b=0000, cin toggles every 2^16 clocks (about 1.5 kHz square wave on cin -> sum/cout)
//   led[5]=cin seen by the adder, led[9:6]=a seen by the adder (so the stimulus can be read in every mode), led[15:10] unused (off)
module top_cla4 (
    input         clk,
    input  [15:0] sw,
    output [15:0] led
);
    reg [31:0] cnt = 0;
    always @(posedge clk) cnt <= cnt + 1'b1;
    wire [3:0] a   = (sw[15:14] == 2'b00) ? sw[3:0] : (sw[15:14] == 2'b01) ? cnt[30:27] : 4'b1111;
    wire [3:0] b   = (sw[15:14] == 2'b00) ? sw[7:4] : (sw[15:14] == 2'b01) ? cnt[26:23] : 4'b0000;
    wire       cin = (sw[15:14] == 2'b00) ? sw[8]   : (sw[15:14] == 2'b01) ? cnt[22]    : cnt[15];
    wire [3:0] sum; wire cout;
    cla4_reg u (.clk(clk), .a(a), .b(b), .cin(cin), .sum(sum), .cout(cout));
    assign led[3:0]  = sum;
    assign led[4]    = cout;
    assign led[5]    = cin;
    assign led[9:6]  = a;
    assign led[15:10] = 6'b000000;   // counter display removed (the counter itself is only used inside the test modes)
endmodule