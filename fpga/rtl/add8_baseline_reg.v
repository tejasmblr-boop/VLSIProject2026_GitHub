// Registered baseline 8-bit adder (direct carry between the two CLA blocks)
module add8_baseline_reg (
    input clk, input [7:0] a, b, input cin,
    output reg [7:0] sum, output reg cout
);
    reg [7:0] a_q, b_q; reg cin_q; wire [7:0] s_w; wire c_w;
    always @(posedge clk) begin a_q <= a; b_q <= b; cin_q <= cin; sum <= s_w; cout <= c_w; end
    add8_baseline u (.a(a_q), .b(b_q), .cin(cin_q), .sum(s_w), .cout(c_w));
endmodule