// Registered SIMD-reconfigurable 8-bit adder (input and output flip-flops, as in Fig. 1(i) extended to 8 bits)
module simd_add8_reg (
    input        clk,
    input  [7:0] a, b,
    input        cin, simd_mode,
    output reg [7:0] sum,
    output reg       cout_lo, cout
);
    reg  [7:0] a_q, b_q; reg cin_q, mode_q;
    wire [7:0] s_w; wire clo_w, c_w;
    always @(posedge clk) begin
        a_q <= a; b_q <= b; cin_q <= cin; mode_q <= simd_mode;
        sum <= s_w; cout_lo <= clo_w; cout <= c_w;
    end
    simd_add8 u (.a(a_q), .b(b_q), .cin(cin_q), .simd_mode(mode_q), .sum(s_w), .cout_lo(clo_w), .cout(c_w));
endmodule