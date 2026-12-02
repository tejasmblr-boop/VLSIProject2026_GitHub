// Pmod versions of the board tests, for DSO + function generator measurements (Real Digital Boolean Board).
// Pmod A (inputs)  : pin1 = external clock, pin2 = external cin           (pull-downs: unconnected reads 0)
// Pmod B (outputs) : probe points for the DSO
// Pushbuttons toggle the sources: btn[2] = cin source (internal / function generator)
//                                 btn[3] = clock source (board 100 MHz / function generator)

// ---- shared part: button toggles, clock selection, cin selection --------------------------------
module pmod_core (
    input  clk,            // board 100 MHz
    input  ext_clk,        // Pmod A pin 1
    input  ext_cin,        // Pmod A pin 2
    input  btn_cin,
    input  btn_clk,
    output sys_clk,        // clock actually used by the adder
    output cin,            // cin actually fed to the adder
    output use_ext_cin,
    output use_ext_clk,
    output clk_mon         // copy of sys_clk driven through an output DDR register
);
    // debounce: sample the buttons every 2^20 clocks (about 10 ms) and toggle on a press
    reg [19:0] tick = 0;
    always @(posedge clk) tick <= tick + 1'b1;
    reg b1 = 0, b2 = 0, p1 = 0, p2 = 0, sel_cin = 0, sel_clk = 0;
    always @(posedge clk) if (tick == 0) begin
        b1 <= btn_cin; b2 <= b1; if (b1 & ~b2) sel_cin <= ~sel_cin;
        p1 <= btn_clk; p2 <= p1; if (p1 & ~p2) sel_clk <= ~sel_clk;
    end
    assign use_ext_cin = sel_cin;
    assign use_ext_clk = sel_clk;

    // internal stimulus: square wave of (adder clock)/1024, i.e. 97.66 kHz with the board clock.
    // It runs on the adder's own clock, so cin -> registered cout is exactly 2 clock periods.
    reg [9:0] stim = 0;
    always @(posedge sys_clk) stim <= stim + 1'b1;
    assign cin = sel_cin ? ext_cin : stim[9];

    // clock multiplexer that switches even if one of the two clocks is absent
    BUFGCTRL u_mux (.I0(clk), .I1(ext_clk), .CE0(~sel_clk), .CE1(sel_clk), .S0(1'b1), .S1(1'b1),
                    .IGNORE0(1'b1), .IGNORE1(1'b1), .O(sys_clk));
    ODDR u_oddr (.Q(clk_mon), .C(sys_clk), .CE(1'b1), .D1(1'b1), .D2(1'b0), .R(1'b0), .S(1'b0));
endmodule

// ---- Part I: 4-bit CLA ---------------------------------------------------------------------------
module top_cla4_pmod (
    input         clk,
    input         ext_clk,
    input         ext_cin,
    input  [15:0] sw,       // sw[3:0] = a, sw[7:4] = b
    input  [3:2]  btn,
    output [15:0] led,
    output [3:0]  pm_sum,      // Pmod B pins 1-4
    output        pm_cout,     // pin 7  registered carry out
    output        pm_clk,      // pin 8  clock copy
    output        pm_cin,      // pin 9  cin copy (the adder's input)
    output        pm_cout_comb // pin 10 carry out of a second adder with no flip-flops
);
    wire sys_clk, cin, ec, ek;
    pmod_core u_core (.clk(clk), .ext_clk(ext_clk), .ext_cin(ext_cin), .btn_cin(btn[2]), .btn_clk(btn[3]),
                      .sys_clk(sys_clk), .cin(cin), .use_ext_cin(ec), .use_ext_clk(ek), .clk_mon(pm_clk));
    wire [3:0] sum; wire cout;
    cla4_reg u (.clk(sys_clk), .a(sw[3:0]), .b(sw[7:4]), .cin(cin), .sum(sum), .cout(cout));
    (* DONT_TOUCH = "yes" *) cla4 u_comb (.a(sw[3:0]), .b(sw[7:4]), .cin(cin), .sum(), .cout(pm_cout_comb));
    assign pm_sum = sum;
    assign pm_cout = cout;
    assign pm_cin = cin;
    assign led[3:0] = sum; assign led[4] = cout;
    assign led[13:5] = 9'b0;
    assign led[14] = ec;  assign led[15] = ek;
endmodule

// ---- Part II: 8-bit SIMD adder -------------------------------------------------------------------
module top_simd8_pmod (
    input         clk,
    input         ext_clk,
    input         ext_cin,
    input  [15:0] sw,       // sw[7:0] = a, sw[15:8] = b
    input  [3:1]  btn,      // btn[1] held = SIMD mode
    output [15:0] led,
    output [7:0]  pm_sum,      // Pmod C pins 1-4 (sum 0-3), 7-10 (sum 4-7)
    output        pm_cout_lo,  // Pmod B pin 1
    output        pm_cout,     // Pmod B pin 2
    output        pm_sum3,     // Pmod B pin 3
    output        pm_sum7,     // Pmod B pin 4
    output        pm_cout_lo_comb, // Pmod B pin 7
    output        pm_clk,      // Pmod B pin 8
    output        pm_cin,      // Pmod B pin 9
    output        pm_cout_comb // Pmod B pin 10
);
    wire sys_clk, cin, ec, ek;
    pmod_core u_core (.clk(clk), .ext_clk(ext_clk), .ext_cin(ext_cin), .btn_cin(btn[2]), .btn_clk(btn[3]),
                      .sys_clk(sys_clk), .cin(cin), .use_ext_cin(ec), .use_ext_clk(ek), .clk_mon(pm_clk));
    wire [7:0] sum; wire cout_lo, cout;
    simd_add8_reg u (.clk(sys_clk), .a(sw[7:0]), .b(sw[15:8]), .cin(cin), .simd_mode(btn[1]), .sum(sum), .cout_lo(cout_lo), .cout(cout));
    (* DONT_TOUCH = "yes" *) simd_add8 u_comb (.a(sw[7:0]), .b(sw[15:8]), .cin(cin), .simd_mode(btn[1]), .sum(), .cout_lo(pm_cout_lo_comb), .cout(pm_cout_comb));
    assign pm_sum = sum;
    assign pm_cout_lo = cout_lo; assign pm_cout = cout; assign pm_sum3 = sum[3]; assign pm_sum7 = sum[7];
    assign pm_cin = cin;
    assign led[7:0] = sum; assign led[8] = cout_lo; assign led[9] = cout; assign led[10] = btn[1];
    assign led[13:11] = 3'b0;
    assign led[14] = ec;  assign led[15] = ek;
endmodule
