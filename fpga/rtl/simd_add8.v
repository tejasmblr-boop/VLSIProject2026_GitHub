// SIMD-reconfigurable 8-bit adder built from two 4-bit CLA modules.
//   simd_mode = 0 : single 8-bit adder  (cout of CLA0 -> cin of CLA1)
//   simd_mode = 1 : two independent 4-bit adders (inter-block carry forced to 0)
//       lower add : a[3:0] + b[3:0] + cin      -> sum[3:0], cout_lo
//       upper add : a[7:4] + b[7:4] + 0        -> sum[7:4], cout
module simd_add8 (
    input  [7:0] a,
    input  [7:0] b,
    input        cin,
    input        simd_mode,
    output [7:0] sum,
    output       cout_lo,   // carry out of the lower 4-bit block (valid as carry in dual mode)
    output       cout       // carry out of the upper block
);
    wire c_mid;      // raw carry out of CLA0
    wire c_gated;    // carry-gating cell: c_mid AND NOT simd_mode

    assign c_gated = c_mid & ~simd_mode;

    cla4 cla0 (.a(a[3:0]), .b(b[3:0]), .cin(cin),     .sum(sum[3:0]), .cout(c_mid));
    cla4 cla1 (.a(a[7:4]), .b(b[7:4]), .cin(c_gated), .sum(sum[7:4]), .cout(cout));

    assign cout_lo = c_mid;
endmodule
