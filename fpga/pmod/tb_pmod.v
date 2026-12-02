`timescale 1ns/1ps
module tb_pmod;
    reg clk = 0; always #5 clk = ~clk;
    reg ext_clk = 0, ext_cin = 0;
    reg [15:0] sw = 16'h000F; reg [3:1] btn = 0;
    wire [15:0] led4, led8; wire [3:0] s4; wire c4, k4, i4, cc4;
    wire [7:0] s8; wire clo, c8, s3, s7, cloc, k8, i8, cc8;
    reg [15:0] sw8 = 16'h00FF;
    top_cla4_pmod u4 (.clk(clk), .ext_clk(ext_clk), .ext_cin(ext_cin), .sw(sw), .btn(btn[3:2]), .led(led4),
        .pm_sum(s4), .pm_cout(c4), .pm_clk(k4), .pm_cin(i4), .pm_cout_comb(cc4));
    top_simd8_pmod u8 (.clk(clk), .ext_clk(ext_clk), .ext_cin(ext_cin), .sw(sw8), .btn(btn), .led(led8),
        .pm_sum(s8), .pm_cout_lo(clo), .pm_cout(c8), .pm_sum3(s3), .pm_sum7(s7), .pm_cout_lo_comb(cloc),
        .pm_clk(k8), .pm_cin(i8), .pm_cout_comb(cc8));
    integer err = 0, n = 0, i; time t_in, t_out;
    initial begin
        #200;
        // latency: cin edge -> registered cout edge must be 2 clock periods
        for (i = 0; i < 4; i = i + 1) begin
            @(i4); t_in = $time; @(c4); t_out = $time; n = n + 1;
            if (t_out - t_in != 20 || c4 !== i4 || s4 !== (i4 ? 4'h0 : 4'hF)) begin err = err + 1; $display("FAIL latency %0t cin=%b cout=%b sum=%h", t_out - t_in, i4, c4, s4); end
        end
        // function, random operands, all modes
        for (i = 0; i < 300; i = i + 1) begin
            sw = $random; sw8 = $random; btn[1] = $random; @(i8); repeat (4) @(posedge clk); #1; n = n + 1;
            if ({c4, s4} !== sw[3:0] + sw[7:4] + i4) begin err = err + 1; $display("FAIL cla4"); end
            if (!btn[1]) begin if ({c8, s8} !== sw8[7:0] + sw8[15:8] + i8) begin err = err + 1; $display("FAIL add8"); end end
            else begin
                if ({clo, s8[3:0]} !== sw8[3:0] + sw8[11:8] + i8) begin err = err + 1; $display("FAIL lo"); end
                if ({c8, s8[7:4]} !== sw8[7:4] + sw8[15:12]) begin err = err + 1; $display("FAIL hi"); end
            end
        end
        // external clock and external cin
        force u4.u_core.sel_clk = 1; force u4.u_core.sel_cin = 1; sw = 16'h000F; #100;
        for (i = 0; i < 20; i = i + 1) begin
            ext_cin = ~ext_cin; repeat (3) begin #50 ext_clk = 1; #50 ext_clk = 0; end n = n + 1;
            if (c4 !== ext_cin || s4 !== (ext_cin ? 4'h0 : 4'hF)) begin err = err + 1; $display("FAIL external cout=%b cin=%b", c4, ext_cin); end
        end
        $display("TB_RESULT checks=%0d errors=%0d", n, err); $finish;
    end
    initial begin #20_000_000; $display("TB_RESULT timeout checks=%0d errors=%0d", n, err); $finish; end
endmodule
