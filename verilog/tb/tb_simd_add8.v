`timescale 1ns/1ps
// Self-checking test bench for the SIMD-reconfigurable 8-bit adder and the baseline 8-bit CLA.
// Test vectors:
//   * SIMD_MODE = 0 : all 256 x 256 x 2 = 131072 combinations (a, b, cin)  -> must equal a+b+cin (9 bits)
//   * SIMD_MODE = 1 : all 131072 combinations -> lower nibble = a[3:0]+b[3:0]+cin,
//                     upper nibble = a[7:4]+b[7:4]+0   (no carry crosses the nibble boundary)
//   * baseline adder: same 131072 vectors as mode 0
//   * directed: A=0xFF,B=0x00,cin 0->1 in both modes (carry through all 8 bits vs. blocked at bit 4)
module tb_simd_add8;
    reg  [7:0] a, b;
    reg        cin, mode;
    wire [7:0] sum, bsum;
    wire       cout_lo, cout, bcout;
    integer    i, errors;
    reg  [8:0] e9;
    reg  [4:0] elo, ehi;

    simd_add8    dut  (.a(a), .b(b), .cin(cin), .simd_mode(mode), .sum(sum), .cout_lo(cout_lo), .cout(cout));
    add8_baseline base(.a(a), .b(b), .cin(cin), .sum(bsum), .cout(bcout));

    task check;
        begin
            #2;
            if (mode == 0) begin
                e9 = a + b + cin;
                if ({cout, sum} !== e9) begin errors = errors + 1; $display("FAIL mode0 a=%h b=%h cin=%b got %h exp %h", a, b, cin, {cout,sum}, e9); end
                if ({bcout, bsum} !== e9) begin errors = errors + 1; $display("FAIL baseline a=%h b=%h cin=%b", a, b, cin); end
            end else begin
                elo = a[3:0] + b[3:0] + cin;
                ehi = a[7:4] + b[7:4];
                if ({cout_lo, sum[3:0]} !== elo || {cout, sum[7:4]} !== ehi) begin
                    errors = errors + 1;
                    $display("FAIL mode1 a=%h b=%h cin=%b got lo=%b hi=%b exp lo=%b hi=%b", a, b, cin, {cout_lo,sum[3:0]}, {cout,sum[7:4]}, elo, ehi);
                end
            end
        end
    endtask

    initial begin
        $dumpfile("sim/simd_add8.vcd");
        $dumpvars(0, tb_simd_add8);
        errors = 0;
        // ---- directed worst-case vectors first (clean waveform) ----
        a = 8'hFF; b = 8'h00; cin = 0; mode = 0; #20; cin = 1; #20; check;   // 0xFF+0+1 = 0x100
        mode = 1; cin = 0; #20; cin = 1; #20; check;                         // lower 4 bits wrap, upper stays 0xF
        a = 8'hF0; b = 8'h10; cin = 0; mode = 0; #20; check;                 // carry crosses nibble boundary
        mode = 1; #20; check;                                                // carry blocked at nibble boundary
        $dumpoff;   // keep the VCD small: waveform covers only the directed vectors
        // ---- exhaustive ----
        for (i = 0; i < 131072; i = i + 1) begin
            mode = 0; {cin, a, b} = i[16:0]; check;
            mode = 1;                          check;
        end
        if (errors == 0) $display("PASS: tb_simd_add8, 2 x 131072 exhaustive vectors + directed, 0 errors");
        else             $display("FAILED: tb_simd_add8, %0d errors", errors);
        $finish;
    end
endmodule

