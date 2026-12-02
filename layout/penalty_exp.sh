#!/bin/bash
# Isolate why SIMD mode 0 is faster than the baseline (schematic, layout-sized cells)
cd "$(dirname "$0")"
rm -f penalty_exp.out
run(){ # $1 name  $2 sub file
  sed "s#.include base8_sch.sub#.include $2#" tb8_delay_base8_sch_m0.sp > exp_$1.sp
  echo -n "$1: " >> penalty_exp.out
  ngspice -b exp_$1.sp 2>&1 | grep -E "^RESULT" | sed 's/.*= *//' | awk '{printf "sh3(to s7)=%.1f ps  c4_l=%.1f ps\n",$8*1e12,$9*1e12}' >> penalty_exp.out
}
cp base8_sch.sub exp_A.sub
sed 's/^XL_c4 c4n_l c4_l vdd inv_x2/XL_c4 c4n_l vdd c4_l vdd nand2_g/' base8_sch.sub > exp_B.sub
sed 's/^XL_c4 c4n_l c4_l vdd inv_x2/XL_c4 c4n_l vdd c4_l vdd nand2_g/; s/^\.ends/Xfcl c4_l clk qlo_x vdd tspc\n.ends/' base8_sch.sub > exp_C.sub
sed 's/^\.ends/Xfcl c4_l clk qlo_x vdd tspc\n.ends/' base8_sch.sub > exp_D.sub
run A_baseline exp_A.sub
run B_nand2g_replaces_inverter exp_B.sub
run D_baseline_plus_qlo_flop_on_inverter exp_D.sub
run C_nand2g_plus_qlo_flop_on_gate_output exp_C.sub
sed "s#.include base8_sch.sub#.include simd8_sch.sub#; s#base8sch#simd8sch#; s#Xdut a0 a1 a2 a3 a4 a5 a6 a7 b0 b1 b2 b3 b4 b5 b6 b7 cin clk q0 q1 q2 q3 q4 q5 q6 q7 qc vdd#Xdut a0 a1 a2 a3 a4 a5 a6 a7 b0 b1 b2 b3 b4 b5 b6 b7 cin mode clk q0 q1 q2 q3 q4 q5 q6 q7 qlo qc vdd#" tb8_delay_base8_sch_m0.sp > exp_E.sp
sed -i 's/^Vdd vdd 0 1.8/Vdd vdd 0 1.8\nVmode mode 0 0/' exp_E.sp
echo -n "E_simd_mode0: " >> penalty_exp.out
ngspice -b exp_E.sp 2>&1 | grep -E "^RESULT" | sed 's/.*= *//' | awk '{printf "sh3(to s7)=%.1f ps  c4_l=%.1f ps\n",$8*1e12,$9*1e12}' >> penalty_exp.out
cat penalty_exp.out