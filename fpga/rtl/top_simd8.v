// FPGA top level for Part II hardware tests.   Switches give a[7:0] = sw[7:0], b[7:0] = sw[15:8]; buttons: btn[0] = cin, btn[1] = SIMD_MODE,
// btn[3] = worst-case test (a = 0xFF, b = 0x00, cin toggles every 2^16 clocks).
//   led[7:0] = sum, led[8] = cout_lo (carry of the lower 4-bit block), led[9] = cout (upper block), led[10] = mode, led[11] = cin seen, led[15:12] unused (off)
module top_simd8 (
    input         clk,
    input  [15:0] sw,
    input  [3:0]  btn,
    output [15:0] led
);
    reg [27:0] cnt = 0;
    always @(posedge clk) cnt <= cnt + 1'b1;
    wire        wc  = btn[3];
    wire [7:0]  a   = wc ? 8'hFF : sw[7:0];
    wire [7:0]  b   = wc ? 8'h00 : sw[15:8];
    wire        cin = wc ? cnt[15] : btn[0];
    wire [7:0] sum; wire cout_lo, cout;
    simd_add8_reg u (.clk(clk), .a(a), .b(b), .cin(cin), .simd_mode(btn[1]), .sum(sum), .cout_lo(cout_lo), .cout(cout));
    assign led[7:0] = sum; assign led[8] = cout_lo; assign led[9] = cout; assign led[10] = btn[1]; assign led[11] = cin;
    assign led[15:12] = 4'b0000;   // counter display removed (the counter itself is only used by the btn[3] test mode)
endmodule