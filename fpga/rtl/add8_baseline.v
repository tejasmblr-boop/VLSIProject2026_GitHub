// Baseline 8-bit CLA: cout of CLA0 drives cin of CLA1 directly (no gating cell).
// Used for the Part-II delay/power penalty comparison.
module add8_baseline (
    input  [7:0] a,
    input  [7:0] b,
    input        cin,
    output [7:0] sum,
    output       cout
);
    wire c_mid;
    cla4 cla0 (.a(a[3:0]), .b(b[3:0]), .cin(cin),   .sum(sum[3:0]), .cout(c_mid));
    cla4 cla1 (.a(a[7:4]), .b(b[7:4]), .cin(c_mid), .sum(sum[7:4]), .cout(cout));
endmodule
