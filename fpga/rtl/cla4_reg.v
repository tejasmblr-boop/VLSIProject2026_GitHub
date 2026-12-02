// Fig. 1(i) of the handout: 4-bit CLA with D flip-flops on the inputs (a, b, cin)
// and on the outputs (sum, cout).  Inputs are sampled on one rising clock edge,
// the result appears at the registered output on the NEXT rising edge
// (total latency seen from the pins = 2 clock edges).
module cla4_reg (
    input        clk,
    input  [3:0] a,
    input  [3:0] b,
    input        cin,
    output reg [3:0] sum,
    output reg       cout
);
    reg  [3:0] a_q, b_q;
    reg        cin_q;
    wire [3:0] s_w;
    wire       c_w;

    always @(posedge clk) begin
        a_q   <= a;
        b_q   <= b;
        cin_q <= cin;
        sum   <= s_w;
        cout  <= c_w;
    end

    cla4 u_cla (.a(a_q), .b(b_q), .cin(cin_q), .sum(s_w), .cout(c_w));
endmodule
