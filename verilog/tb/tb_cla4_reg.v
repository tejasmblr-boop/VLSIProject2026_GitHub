`timescale 1ns/1ps
// Self-checking test bench for the registered 4-bit CLA (Fig. 1(i)).
// Inputs are driven on the falling clock edge (i.e. available before the next rising edge).
// A vector driven at negedge n is captured at posedge n, added, and the result is
// captured at posedge n+1, so it is checked at negedge n+2 (2-edge latency).
module tb_cla4_reg;
    reg        clk = 0;
    reg  [3:0] a, b;
    reg        cin;
    wire [3:0] sum;
    wire       cout;
    integer    n, errors;
    reg  [4:0] exp_q [0:1023];

    cla4_reg dut (.clk(clk), .a(a), .b(b), .cin(cin), .sum(sum), .cout(cout));

    always #5 clk = ~clk;   // 100 MHz functional clock

    initial begin
        $dumpfile("sim/cla4_reg.vcd");
        $dumpvars(0, tb_cla4_reg);
        errors = 0; a = 0; b = 0; cin = 0;
        // 512 exhaustive vectors followed by the worst-case toggle pattern
        for (n = 0; n < 520; n = n + 1) begin
            @(negedge clk);
            if (n >= 2 && ({cout, sum} !== exp_q[n-2])) begin
                errors = errors + 1;
                $display("FAIL: vector %0d expected %b got %b", n-2, exp_q[n-2], {cout,sum});
            end
            if (n < 512)       {cin, a, b} = n[8:0];
            else if (n < 516)  begin a = 4'b1111; b = 4'b0000; cin = 0; end
            else               begin a = 4'b1111; b = 4'b0000; cin = 1; end
            exp_q[n] = a + b + cin;
        end
        if (errors == 0) $display("PASS: tb_cla4_reg, 520 vectors, 0 errors (latency = 2 clock edges)");
        else             $display("FAILED: tb_cla4_reg, %0d errors", errors);
        $finish;
    end
endmodule
