// 4-bit Carry Look-Ahead adder (combinational), behavioural/dataflow description
//   p_i = a_i ^ b_i,  g_i = a_i & b_i
//   c_{i+1} = g_i | p_i c_i  expanded so every carry depends only on p, g, c0
//   s_i = p_i ^ c_i
module cla4 (
    input  [3:0] a,
    input  [3:0] b,
    input        cin,
    output [3:0] sum,
    output       cout
);
    // Propagate / Generate block
    wire [3:0] p = a ^ b;
    wire [3:0] g = a & b;

    // Carry look-ahead block (fully expanded, no ripple)
    wire c1 = g[0] | (p[0] & cin);
    wire c2 = g[1] | (p[1] & g[0]) | (p[1] & p[0] & cin);
    wire c3 = g[2] | (p[2] & g[1]) | (p[2] & p[1] & g[0])
                   | (p[2] & p[1] & p[0] & cin);
    wire c4 = g[3] | (p[3] & g[2]) | (p[3] & p[2] & g[1])
                   | (p[3] & p[2] & p[1] & g[0])
                   | (p[3] & p[2] & p[1] & p[0] & cin);

    // Sum block
    assign sum  = p ^ {c3, c2, c1, cin};
    assign cout = c4;
endmodule
