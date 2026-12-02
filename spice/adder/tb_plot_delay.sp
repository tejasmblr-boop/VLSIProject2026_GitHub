* Worst-case propagation delay of the 4-bit adder core (handout item 9), pure NGSPICE.  Run: ngspice -b tb_plot_delay.sp
* Registered adder, clock period 2 ns (relaxed, so every case settles).  One input bit group changes at t = 5 ns, is captured
* at the 6 ns clock edge; delay = 50% VDD of the toggling core input (c0 or x0/y0 leaving the input register)
* -> 50% VDD of the LAST crossing of each core output s0..s3, c4 (before the output register).
.include ../TSMC_180nm.txt
.include cells.sub
.include tspc.sub
.include cla4.sub
.param wn0=0.45u wp0=0.9u lch=0.18u ld=0.5u
.param mg=1.5 mt=1.5 mx=1.5 mi=2 mo=2 ma=2 mc4=2 ms=1.5 mf1=1.5 mf2=3 mfi=4 mfo=4
.param T=2n abefore=15 aafter=15 bbefore=0 bafter=0 cbefore=0 cafter=1
Vdd vdd 0 1.8
Vclk clk 0 PULSE(0 1.8 {T} 50p 50p {T/2-50p} {T})
Bxa xa 0 V = abefore + u(time-5n)*(aafter-abefore)
Bxb xb 0 V = bbefore + u(time-5n)*(bafter-bbefore)
Bxc xc 0 V = cbefore + u(time-5n)*(cafter-cbefore)
Ba0 a0r 0 V = 1.8*(floor(V(xa)) - 2*floor(V(xa)/2))
Ba1 a1r 0 V = 1.8*(floor(V(xa)/2) - 2*floor(V(xa)/4))
Ba2 a2r 0 V = 1.8*(floor(V(xa)/4) - 2*floor(V(xa)/8))
Ba3 a3r 0 V = 1.8*(floor(V(xa)/8) - 2*floor(V(xa)/16))
Bb0 b0r 0 V = 1.8*(floor(V(xb)) - 2*floor(V(xb)/2))
Bb1 b1r 0 V = 1.8*(floor(V(xb)/2) - 2*floor(V(xb)/4))
Bb2 b2r 0 V = 1.8*(floor(V(xb)/4) - 2*floor(V(xb)/8))
Bb3 b3r 0 V = 1.8*(floor(V(xb)/8) - 2*floor(V(xb)/16))
Bc0 c0r 0 V = 1.8*V(xc)
Ra0 a0r a0 100
Ca0 a0 0 0.3p
Ra1 a1r a1 100
Ca1 a1 0 0.3p
Ra2 a2r a2 100
Ca2 a2 0 0.3p
Ra3 a3r a3 100
Ca3 a3 0 0.3p
Rb0 b0r b0 100
Cb0 b0 0 0.3p
Rb1 b1r b1 100
Cb1 b1 0 0.3p
Rb2 b2r b2 100
Cb2 b2 0 0.3p
Rb3 b3r b3 100
Cb3 b3 0 0.3p
Rc0 c0r cin 100
Cc0 cin 0 0.3p
Xdut a0 a1 a2 a3 b0 b1 b2 b3 cin clk q0 q1 q2 q3 qc vdd adder4reg
Mln0 lo0 q0 0 0 CMOSN W=0.9u L=0.18u AD=0.45p AS=0.45p PD=2.8u PS=2.8u
Mlp0 lo0 q0 vdd vdd CMOSP W=1.8u L=0.18u AD=0.9p AS=0.9p PD=4.6u PS=4.6u
Mln1 lo1 q1 0 0 CMOSN W=0.9u L=0.18u AD=0.45p AS=0.45p PD=2.8u PS=2.8u
Mlp1 lo1 q1 vdd vdd CMOSP W=1.8u L=0.18u AD=0.9p AS=0.9p PD=4.6u PS=4.6u
Mln2 lo2 q2 0 0 CMOSN W=0.9u L=0.18u AD=0.45p AS=0.45p PD=2.8u PS=2.8u
Mlp2 lo2 q2 vdd vdd CMOSP W=1.8u L=0.18u AD=0.9p AS=0.9p PD=4.6u PS=4.6u
Mln3 lo3 q3 0 0 CMOSN W=0.9u L=0.18u AD=0.45p AS=0.45p PD=2.8u PS=2.8u
Mlp3 lo3 q3 vdd vdd CMOSP W=1.8u L=0.18u AD=0.9p AS=0.9p PD=4.6u PS=4.6u
Mlnc loc qc 0 0 CMOSN W=0.9u L=0.18u AD=0.45p AS=0.45p PD=2.8u PS=2.8u
Mlpc loc qc vdd vdd CMOSP W=1.8u L=0.18u AD=0.9p AS=0.9p PD=4.6u PS=4.6u
.option reltol=1e-3
.control
* worst-case case A=1111,B=0000, C0 0->1.  Interactive: ngspice tb_plot_delay.sp   (plot windows open through WSLg; screenshot them)
alterparam abefore=15
alterparam aafter=15
alterparam bbefore=0
alterparam bafter=0
alterparam cbefore=0
alterparam cafter=1
reset
tran 5p 12n 0 10p
set hcopydevtype=postscript
set curplottitle="Tejas-2025112012-Q1-Part1-worst-case-delay-C0-rising"
hardcopy plot_delay_ps.ps v(clk) v(xdut.c0)+2 v(xdut.s3)+4 v(q3)+6 title "Tejas-2025112012-Q1-Part1-worst-case-delay"
quit
.endc
.end