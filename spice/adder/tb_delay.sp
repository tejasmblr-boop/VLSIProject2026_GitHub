* Worst-case propagation delay of the 4-bit adder core (handout item 9), pure NGSPICE.  Run: ngspice -b tb_delay.sp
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
echo "CASE A=1111_B=0000_C0_0to1"
alterparam abefore=15
alterparam aafter=15
alterparam bbefore=0
alterparam bafter=0
alterparam cbefore=0
alterparam cafter=1
reset
tran 5p 12n 0 10p
meas tran d_s0 trig v(xdut.c0) val=0.9 cross=1 td=5.5n targ v(xdut.s0) val=0.9 cross=last td=5.5n
meas tran d_s1 trig v(xdut.c0) val=0.9 cross=1 td=5.5n targ v(xdut.s1) val=0.9 cross=last td=5.5n
meas tran d_s2 trig v(xdut.c0) val=0.9 cross=1 td=5.5n targ v(xdut.s2) val=0.9 cross=last td=5.5n
meas tran d_s3 trig v(xdut.c0) val=0.9 cross=1 td=5.5n targ v(xdut.s3) val=0.9 cross=last td=5.5n
meas tran d_c4 trig v(xdut.c0) val=0.9 cross=1 td=5.5n targ v(xdut.c4) val=0.9 cross=last td=5.5n
echo "RESULT A=1111_B=0000_C0_0to1 : s0 s1 s2 s3 c4 delay in s =" $&d_s0 $&d_s1 $&d_s2 $&d_s3 $&d_c4
echo "CASE A=1111_B=0000_C0_1to0"
alterparam abefore=15
alterparam aafter=15
alterparam bbefore=0
alterparam bafter=0
alterparam cbefore=1
alterparam cafter=0
reset
tran 5p 12n 0 10p
meas tran d_s0 trig v(xdut.c0) val=0.9 cross=1 td=5.5n targ v(xdut.s0) val=0.9 cross=last td=5.5n
meas tran d_s1 trig v(xdut.c0) val=0.9 cross=1 td=5.5n targ v(xdut.s1) val=0.9 cross=last td=5.5n
meas tran d_s2 trig v(xdut.c0) val=0.9 cross=1 td=5.5n targ v(xdut.s2) val=0.9 cross=last td=5.5n
meas tran d_s3 trig v(xdut.c0) val=0.9 cross=1 td=5.5n targ v(xdut.s3) val=0.9 cross=last td=5.5n
meas tran d_c4 trig v(xdut.c0) val=0.9 cross=1 td=5.5n targ v(xdut.c4) val=0.9 cross=last td=5.5n
echo "RESULT A=1111_B=0000_C0_1to0 : s0 s1 s2 s3 c4 delay in s =" $&d_s0 $&d_s1 $&d_s2 $&d_s3 $&d_c4
echo "CASE A=0000_B=1111_C0_0to1"
alterparam abefore=0
alterparam aafter=0
alterparam bbefore=15
alterparam bafter=15
alterparam cbefore=0
alterparam cafter=1
reset
tran 5p 12n 0 10p
meas tran d_s0 trig v(xdut.c0) val=0.9 cross=1 td=5.5n targ v(xdut.s0) val=0.9 cross=last td=5.5n
meas tran d_s1 trig v(xdut.c0) val=0.9 cross=1 td=5.5n targ v(xdut.s1) val=0.9 cross=last td=5.5n
meas tran d_s2 trig v(xdut.c0) val=0.9 cross=1 td=5.5n targ v(xdut.s2) val=0.9 cross=last td=5.5n
meas tran d_s3 trig v(xdut.c0) val=0.9 cross=1 td=5.5n targ v(xdut.s3) val=0.9 cross=last td=5.5n
meas tran d_c4 trig v(xdut.c0) val=0.9 cross=1 td=5.5n targ v(xdut.c4) val=0.9 cross=last td=5.5n
echo "RESULT A=0000_B=1111_C0_0to1 : s0 s1 s2 s3 c4 delay in s =" $&d_s0 $&d_s1 $&d_s2 $&d_s3 $&d_c4
echo "CASE A=0000_B=1111_C0_1to0"
alterparam abefore=0
alterparam aafter=0
alterparam bbefore=15
alterparam bafter=15
alterparam cbefore=1
alterparam cafter=0
reset
tran 5p 12n 0 10p
meas tran d_s0 trig v(xdut.c0) val=0.9 cross=1 td=5.5n targ v(xdut.s0) val=0.9 cross=last td=5.5n
meas tran d_s1 trig v(xdut.c0) val=0.9 cross=1 td=5.5n targ v(xdut.s1) val=0.9 cross=last td=5.5n
meas tran d_s2 trig v(xdut.c0) val=0.9 cross=1 td=5.5n targ v(xdut.s2) val=0.9 cross=last td=5.5n
meas tran d_s3 trig v(xdut.c0) val=0.9 cross=1 td=5.5n targ v(xdut.s3) val=0.9 cross=last td=5.5n
meas tran d_c4 trig v(xdut.c0) val=0.9 cross=1 td=5.5n targ v(xdut.c4) val=0.9 cross=last td=5.5n
echo "RESULT A=0000_B=1111_C0_1to0 : s0 s1 s2 s3 c4 delay in s =" $&d_s0 $&d_s1 $&d_s2 $&d_s3 $&d_c4
echo "CASE A0_toggles_B=1111_C0=0"
alterparam abefore=0
alterparam aafter=1
alterparam bbefore=15
alterparam bafter=15
alterparam cbefore=0
alterparam cafter=0
reset
tran 5p 12n 0 10p
meas tran d_s0 trig v(xdut.x0) val=0.9 cross=1 td=5.5n targ v(xdut.s0) val=0.9 cross=last td=5.5n
meas tran d_s1 trig v(xdut.x0) val=0.9 cross=1 td=5.5n targ v(xdut.s1) val=0.9 cross=last td=5.5n
meas tran d_s2 trig v(xdut.x0) val=0.9 cross=1 td=5.5n targ v(xdut.s2) val=0.9 cross=last td=5.5n
meas tran d_s3 trig v(xdut.x0) val=0.9 cross=1 td=5.5n targ v(xdut.s3) val=0.9 cross=last td=5.5n
meas tran d_c4 trig v(xdut.x0) val=0.9 cross=1 td=5.5n targ v(xdut.c4) val=0.9 cross=last td=5.5n
echo "RESULT A0_toggles_B=1111_C0=0 : s0 s1 s2 s3 c4 delay in s =" $&d_s0 $&d_s1 $&d_s2 $&d_s3 $&d_c4
echo "CASE A=1111_B0_toggles_C0=0"
alterparam abefore=15
alterparam aafter=15
alterparam bbefore=0
alterparam bafter=1
alterparam cbefore=0
alterparam cafter=0
reset
tran 5p 12n 0 10p
meas tran d_s0 trig v(xdut.y0) val=0.9 cross=1 td=5.5n targ v(xdut.s0) val=0.9 cross=last td=5.5n
meas tran d_s1 trig v(xdut.y0) val=0.9 cross=1 td=5.5n targ v(xdut.s1) val=0.9 cross=last td=5.5n
meas tran d_s2 trig v(xdut.y0) val=0.9 cross=1 td=5.5n targ v(xdut.s2) val=0.9 cross=last td=5.5n
meas tran d_s3 trig v(xdut.y0) val=0.9 cross=1 td=5.5n targ v(xdut.s3) val=0.9 cross=last td=5.5n
meas tran d_c4 trig v(xdut.y0) val=0.9 cross=1 td=5.5n targ v(xdut.c4) val=0.9 cross=last td=5.5n
echo "RESULT A=1111_B0_toggles_C0=0 : s0 s1 s2 s3 c4 delay in s =" $&d_s0 $&d_s1 $&d_s2 $&d_s3 $&d_c4
quit
.endc
.end
