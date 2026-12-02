`timescale 1ns/1ps
// Exhaustive self-checking test bench for the combinational 4-bit CLA.
// Test vectors: all 16 x 16 x 2 = 512 combinations of a, b, cin
// (covers all-zero, all-one, alternating patterns, full carry-ripple 1111+0000+cin=1,
//  carry generate 1111+0001, no-carry cases ...).
module tb_cla4;
    reg  [3:0] a, b;
    reg        cin;
    wire [3:0] sum;
    wire       cout;
    integer    i, errors;
    reg  [4:0] expected;

    cla4 dut (.a(a), .b(b), .cin(cin), .sum(sum), .cout(cout));

    initial begin
        $dumpfile("sim/cla4.vcd");
        $dumpvars(0, tb_cla4);
        errors = 0;
        for (i = 0; i < 512; i = i + 1) begin
            {cin, a, b} = i[8:0];
            #10;
            expected = a + b + cin;
            if ({cout, sum} !== expected) begin
                errors = errors + 1;
                $display("FAIL: a=%b b=%b cin=%b -> cout,sum=%b (expected %b)", a, b, cin, {cout,sum}, expected);
            end
        end
        // directed worst-case carry-propagate vector, kept at the end so it is easy to see in the waveform
        a = 4'b1111; b = 4'b0000; cin = 0; #20;
        cin = 1; #20;   // carry ripples through all 4 bits: sum 1111 -> 0000, cout = 1
        if ({cout, sum} !== 5'b10000) begin errors = errors + 1; $display("FAIL worst-case"); end
        if (errors == 0) $display("PASS: tb_cla4, 512 exhaustive vectors + worst case, 0 errors");
        else             $display("FAILED: tb_cla4, %0d errors", errors);
        $finish;
    end
endmodule
