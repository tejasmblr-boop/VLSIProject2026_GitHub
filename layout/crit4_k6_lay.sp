* Worst-case propagation delay of the 4-bit adder core (handout item 9), pure NGSPICE.  Run: ngspice -b tb_delay.sp
* Registered adder, clock period 2 ns (relaxed, so every case settles).  One input bit group changes at t = 5 ns, is captured
* at the 6 ns clock edge; delay = 50% VDD of the toggling core input (c0 or x0/y0 leaving the input register)
* -> 50% VDD of the LAST crossing of each core output s0..s3, c4 (before the output register).
.include TSMC_180nm.txt
.include adder4_lay.sub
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
Xdut a0 a1 a2 a3 b0 b1 b2 b3 cin clk q0 q1 q2 q3 qc vdd adder4lay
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
echo CASE k=6 A=4 B=0 C=0 to A=4 B=4 C=0
alterparam abefore=4
alterparam aafter=4
alterparam bbefore=0
alterparam bafter=4
alterparam cbefore=0
alterparam cafter=0
reset
tran 5p 12n 0 10p
meas tran d_s0 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s0) val=0.9 cross=last td=5.5n
meas tran d_s1 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s1) val=0.9 cross=last td=5.5n
meas tran d_s2 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s2) val=0.9 cross=last td=5.5n
meas tran d_s3 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s3) val=0.9 cross=last td=5.5n
meas tran d_c4 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.c4) val=0.9 cross=last td=5.5n
echo CASE k=6 A=5 B=0 C=0 to A=5 B=4 C=0
alterparam abefore=5
alterparam aafter=5
alterparam bbefore=0
alterparam bafter=4
alterparam cbefore=0
alterparam cafter=0
reset
tran 5p 12n 0 10p
meas tran d_s0 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s0) val=0.9 cross=last td=5.5n
meas tran d_s1 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s1) val=0.9 cross=last td=5.5n
meas tran d_s2 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s2) val=0.9 cross=last td=5.5n
meas tran d_s3 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s3) val=0.9 cross=last td=5.5n
meas tran d_c4 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.c4) val=0.9 cross=last td=5.5n
echo CASE k=6 A=6 B=0 C=0 to A=6 B=4 C=0
alterparam abefore=6
alterparam aafter=6
alterparam bbefore=0
alterparam bafter=4
alterparam cbefore=0
alterparam cafter=0
reset
tran 5p 12n 0 10p
meas tran d_s0 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s0) val=0.9 cross=last td=5.5n
meas tran d_s1 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s1) val=0.9 cross=last td=5.5n
meas tran d_s2 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s2) val=0.9 cross=last td=5.5n
meas tran d_s3 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s3) val=0.9 cross=last td=5.5n
meas tran d_c4 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.c4) val=0.9 cross=last td=5.5n
echo CASE k=6 A=7 B=0 C=0 to A=7 B=4 C=0
alterparam abefore=7
alterparam aafter=7
alterparam bbefore=0
alterparam bafter=4
alterparam cbefore=0
alterparam cafter=0
reset
tran 5p 12n 0 10p
meas tran d_s0 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s0) val=0.9 cross=last td=5.5n
meas tran d_s1 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s1) val=0.9 cross=last td=5.5n
meas tran d_s2 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s2) val=0.9 cross=last td=5.5n
meas tran d_s3 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s3) val=0.9 cross=last td=5.5n
meas tran d_c4 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.c4) val=0.9 cross=last td=5.5n
echo CASE k=6 A=12 B=0 C=0 to A=12 B=4 C=0
alterparam abefore=12
alterparam aafter=12
alterparam bbefore=0
alterparam bafter=4
alterparam cbefore=0
alterparam cafter=0
reset
tran 5p 12n 0 10p
meas tran d_s0 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s0) val=0.9 cross=last td=5.5n
meas tran d_s1 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s1) val=0.9 cross=last td=5.5n
meas tran d_s2 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s2) val=0.9 cross=last td=5.5n
meas tran d_s3 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s3) val=0.9 cross=last td=5.5n
meas tran d_c4 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.c4) val=0.9 cross=last td=5.5n
echo CASE k=6 A=13 B=0 C=0 to A=13 B=4 C=0
alterparam abefore=13
alterparam aafter=13
alterparam bbefore=0
alterparam bafter=4
alterparam cbefore=0
alterparam cafter=0
reset
tran 5p 12n 0 10p
meas tran d_s0 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s0) val=0.9 cross=last td=5.5n
meas tran d_s1 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s1) val=0.9 cross=last td=5.5n
meas tran d_s2 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s2) val=0.9 cross=last td=5.5n
meas tran d_s3 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s3) val=0.9 cross=last td=5.5n
meas tran d_c4 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.c4) val=0.9 cross=last td=5.5n
echo CASE k=6 A=14 B=0 C=0 to A=14 B=4 C=0
alterparam abefore=14
alterparam aafter=14
alterparam bbefore=0
alterparam bafter=4
alterparam cbefore=0
alterparam cafter=0
reset
tran 5p 12n 0 10p
meas tran d_s0 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s0) val=0.9 cross=last td=5.5n
meas tran d_s1 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s1) val=0.9 cross=last td=5.5n
meas tran d_s2 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s2) val=0.9 cross=last td=5.5n
meas tran d_s3 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s3) val=0.9 cross=last td=5.5n
meas tran d_c4 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.c4) val=0.9 cross=last td=5.5n
echo CASE k=6 A=15 B=0 C=0 to A=15 B=4 C=0
alterparam abefore=15
alterparam aafter=15
alterparam bbefore=0
alterparam bafter=4
alterparam cbefore=0
alterparam cafter=0
reset
tran 5p 12n 0 10p
meas tran d_s0 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s0) val=0.9 cross=last td=5.5n
meas tran d_s1 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s1) val=0.9 cross=last td=5.5n
meas tran d_s2 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s2) val=0.9 cross=last td=5.5n
meas tran d_s3 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s3) val=0.9 cross=last td=5.5n
meas tran d_c4 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.c4) val=0.9 cross=last td=5.5n
echo CASE k=6 A=3 B=1 C=0 to A=3 B=5 C=0
alterparam abefore=3
alterparam aafter=3
alterparam bbefore=1
alterparam bafter=5
alterparam cbefore=0
alterparam cafter=0
reset
tran 5p 12n 0 10p
meas tran d_s0 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s0) val=0.9 cross=last td=5.5n
meas tran d_s1 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s1) val=0.9 cross=last td=5.5n
meas tran d_s2 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s2) val=0.9 cross=last td=5.5n
meas tran d_s3 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s3) val=0.9 cross=last td=5.5n
meas tran d_c4 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.c4) val=0.9 cross=last td=5.5n
echo CASE k=6 A=4 B=1 C=0 to A=4 B=5 C=0
alterparam abefore=4
alterparam aafter=4
alterparam bbefore=1
alterparam bafter=5
alterparam cbefore=0
alterparam cafter=0
reset
tran 5p 12n 0 10p
meas tran d_s0 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s0) val=0.9 cross=last td=5.5n
meas tran d_s1 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s1) val=0.9 cross=last td=5.5n
meas tran d_s2 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s2) val=0.9 cross=last td=5.5n
meas tran d_s3 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s3) val=0.9 cross=last td=5.5n
meas tran d_c4 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.c4) val=0.9 cross=last td=5.5n
echo CASE k=6 A=5 B=1 C=0 to A=5 B=5 C=0
alterparam abefore=5
alterparam aafter=5
alterparam bbefore=1
alterparam bafter=5
alterparam cbefore=0
alterparam cafter=0
reset
tran 5p 12n 0 10p
meas tran d_s0 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s0) val=0.9 cross=last td=5.5n
meas tran d_s1 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s1) val=0.9 cross=last td=5.5n
meas tran d_s2 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s2) val=0.9 cross=last td=5.5n
meas tran d_s3 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s3) val=0.9 cross=last td=5.5n
meas tran d_c4 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.c4) val=0.9 cross=last td=5.5n
echo CASE k=6 A=6 B=1 C=0 to A=6 B=5 C=0
alterparam abefore=6
alterparam aafter=6
alterparam bbefore=1
alterparam bafter=5
alterparam cbefore=0
alterparam cafter=0
reset
tran 5p 12n 0 10p
meas tran d_s0 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s0) val=0.9 cross=last td=5.5n
meas tran d_s1 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s1) val=0.9 cross=last td=5.5n
meas tran d_s2 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s2) val=0.9 cross=last td=5.5n
meas tran d_s3 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s3) val=0.9 cross=last td=5.5n
meas tran d_c4 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.c4) val=0.9 cross=last td=5.5n
echo CASE k=6 A=11 B=1 C=0 to A=11 B=5 C=0
alterparam abefore=11
alterparam aafter=11
alterparam bbefore=1
alterparam bafter=5
alterparam cbefore=0
alterparam cafter=0
reset
tran 5p 12n 0 10p
meas tran d_s0 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s0) val=0.9 cross=last td=5.5n
meas tran d_s1 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s1) val=0.9 cross=last td=5.5n
meas tran d_s2 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s2) val=0.9 cross=last td=5.5n
meas tran d_s3 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s3) val=0.9 cross=last td=5.5n
meas tran d_c4 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.c4) val=0.9 cross=last td=5.5n
echo CASE k=6 A=12 B=1 C=0 to A=12 B=5 C=0
alterparam abefore=12
alterparam aafter=12
alterparam bbefore=1
alterparam bafter=5
alterparam cbefore=0
alterparam cafter=0
reset
tran 5p 12n 0 10p
meas tran d_s0 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s0) val=0.9 cross=last td=5.5n
meas tran d_s1 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s1) val=0.9 cross=last td=5.5n
meas tran d_s2 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s2) val=0.9 cross=last td=5.5n
meas tran d_s3 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s3) val=0.9 cross=last td=5.5n
meas tran d_c4 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.c4) val=0.9 cross=last td=5.5n
echo CASE k=6 A=13 B=1 C=0 to A=13 B=5 C=0
alterparam abefore=13
alterparam aafter=13
alterparam bbefore=1
alterparam bafter=5
alterparam cbefore=0
alterparam cafter=0
reset
tran 5p 12n 0 10p
meas tran d_s0 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s0) val=0.9 cross=last td=5.5n
meas tran d_s1 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s1) val=0.9 cross=last td=5.5n
meas tran d_s2 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s2) val=0.9 cross=last td=5.5n
meas tran d_s3 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s3) val=0.9 cross=last td=5.5n
meas tran d_c4 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.c4) val=0.9 cross=last td=5.5n
echo CASE k=6 A=14 B=1 C=0 to A=14 B=5 C=0
alterparam abefore=14
alterparam aafter=14
alterparam bbefore=1
alterparam bafter=5
alterparam cbefore=0
alterparam cafter=0
reset
tran 5p 12n 0 10p
meas tran d_s0 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s0) val=0.9 cross=last td=5.5n
meas tran d_s1 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s1) val=0.9 cross=last td=5.5n
meas tran d_s2 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s2) val=0.9 cross=last td=5.5n
meas tran d_s3 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s3) val=0.9 cross=last td=5.5n
meas tran d_c4 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.c4) val=0.9 cross=last td=5.5n
echo CASE k=6 A=2 B=2 C=0 to A=2 B=6 C=0
alterparam abefore=2
alterparam aafter=2
alterparam bbefore=2
alterparam bafter=6
alterparam cbefore=0
alterparam cafter=0
reset
tran 5p 12n 0 10p
meas tran d_s0 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s0) val=0.9 cross=last td=5.5n
meas tran d_s1 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s1) val=0.9 cross=last td=5.5n
meas tran d_s2 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s2) val=0.9 cross=last td=5.5n
meas tran d_s3 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s3) val=0.9 cross=last td=5.5n
meas tran d_c4 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.c4) val=0.9 cross=last td=5.5n
echo CASE k=6 A=3 B=2 C=0 to A=3 B=6 C=0
alterparam abefore=3
alterparam aafter=3
alterparam bbefore=2
alterparam bafter=6
alterparam cbefore=0
alterparam cafter=0
reset
tran 5p 12n 0 10p
meas tran d_s0 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s0) val=0.9 cross=last td=5.5n
meas tran d_s1 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s1) val=0.9 cross=last td=5.5n
meas tran d_s2 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s2) val=0.9 cross=last td=5.5n
meas tran d_s3 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s3) val=0.9 cross=last td=5.5n
meas tran d_c4 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.c4) val=0.9 cross=last td=5.5n
echo CASE k=6 A=4 B=2 C=0 to A=4 B=6 C=0
alterparam abefore=4
alterparam aafter=4
alterparam bbefore=2
alterparam bafter=6
alterparam cbefore=0
alterparam cafter=0
reset
tran 5p 12n 0 10p
meas tran d_s0 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s0) val=0.9 cross=last td=5.5n
meas tran d_s1 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s1) val=0.9 cross=last td=5.5n
meas tran d_s2 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s2) val=0.9 cross=last td=5.5n
meas tran d_s3 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s3) val=0.9 cross=last td=5.5n
meas tran d_c4 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.c4) val=0.9 cross=last td=5.5n
echo CASE k=6 A=5 B=2 C=0 to A=5 B=6 C=0
alterparam abefore=5
alterparam aafter=5
alterparam bbefore=2
alterparam bafter=6
alterparam cbefore=0
alterparam cafter=0
reset
tran 5p 12n 0 10p
meas tran d_s0 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s0) val=0.9 cross=last td=5.5n
meas tran d_s1 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s1) val=0.9 cross=last td=5.5n
meas tran d_s2 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s2) val=0.9 cross=last td=5.5n
meas tran d_s3 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s3) val=0.9 cross=last td=5.5n
meas tran d_c4 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.c4) val=0.9 cross=last td=5.5n
echo CASE k=6 A=10 B=2 C=0 to A=10 B=6 C=0
alterparam abefore=10
alterparam aafter=10
alterparam bbefore=2
alterparam bafter=6
alterparam cbefore=0
alterparam cafter=0
reset
tran 5p 12n 0 10p
meas tran d_s0 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s0) val=0.9 cross=last td=5.5n
meas tran d_s1 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s1) val=0.9 cross=last td=5.5n
meas tran d_s2 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s2) val=0.9 cross=last td=5.5n
meas tran d_s3 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s3) val=0.9 cross=last td=5.5n
meas tran d_c4 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.c4) val=0.9 cross=last td=5.5n
echo CASE k=6 A=11 B=2 C=0 to A=11 B=6 C=0
alterparam abefore=11
alterparam aafter=11
alterparam bbefore=2
alterparam bafter=6
alterparam cbefore=0
alterparam cafter=0
reset
tran 5p 12n 0 10p
meas tran d_s0 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s0) val=0.9 cross=last td=5.5n
meas tran d_s1 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s1) val=0.9 cross=last td=5.5n
meas tran d_s2 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s2) val=0.9 cross=last td=5.5n
meas tran d_s3 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s3) val=0.9 cross=last td=5.5n
meas tran d_c4 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.c4) val=0.9 cross=last td=5.5n
echo CASE k=6 A=12 B=2 C=0 to A=12 B=6 C=0
alterparam abefore=12
alterparam aafter=12
alterparam bbefore=2
alterparam bafter=6
alterparam cbefore=0
alterparam cafter=0
reset
tran 5p 12n 0 10p
meas tran d_s0 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s0) val=0.9 cross=last td=5.5n
meas tran d_s1 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s1) val=0.9 cross=last td=5.5n
meas tran d_s2 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s2) val=0.9 cross=last td=5.5n
meas tran d_s3 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s3) val=0.9 cross=last td=5.5n
meas tran d_c4 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.c4) val=0.9 cross=last td=5.5n
echo CASE k=6 A=13 B=2 C=0 to A=13 B=6 C=0
alterparam abefore=13
alterparam aafter=13
alterparam bbefore=2
alterparam bafter=6
alterparam cbefore=0
alterparam cafter=0
reset
tran 5p 12n 0 10p
meas tran d_s0 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s0) val=0.9 cross=last td=5.5n
meas tran d_s1 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s1) val=0.9 cross=last td=5.5n
meas tran d_s2 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s2) val=0.9 cross=last td=5.5n
meas tran d_s3 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s3) val=0.9 cross=last td=5.5n
meas tran d_c4 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.c4) val=0.9 cross=last td=5.5n
echo CASE k=6 A=1 B=3 C=0 to A=1 B=7 C=0
alterparam abefore=1
alterparam aafter=1
alterparam bbefore=3
alterparam bafter=7
alterparam cbefore=0
alterparam cafter=0
reset
tran 5p 12n 0 10p
meas tran d_s0 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s0) val=0.9 cross=last td=5.5n
meas tran d_s1 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s1) val=0.9 cross=last td=5.5n
meas tran d_s2 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s2) val=0.9 cross=last td=5.5n
meas tran d_s3 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s3) val=0.9 cross=last td=5.5n
meas tran d_c4 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.c4) val=0.9 cross=last td=5.5n
echo CASE k=6 A=2 B=3 C=0 to A=2 B=7 C=0
alterparam abefore=2
alterparam aafter=2
alterparam bbefore=3
alterparam bafter=7
alterparam cbefore=0
alterparam cafter=0
reset
tran 5p 12n 0 10p
meas tran d_s0 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s0) val=0.9 cross=last td=5.5n
meas tran d_s1 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s1) val=0.9 cross=last td=5.5n
meas tran d_s2 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s2) val=0.9 cross=last td=5.5n
meas tran d_s3 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s3) val=0.9 cross=last td=5.5n
meas tran d_c4 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.c4) val=0.9 cross=last td=5.5n
echo CASE k=6 A=3 B=3 C=0 to A=3 B=7 C=0
alterparam abefore=3
alterparam aafter=3
alterparam bbefore=3
alterparam bafter=7
alterparam cbefore=0
alterparam cafter=0
reset
tran 5p 12n 0 10p
meas tran d_s0 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s0) val=0.9 cross=last td=5.5n
meas tran d_s1 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s1) val=0.9 cross=last td=5.5n
meas tran d_s2 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s2) val=0.9 cross=last td=5.5n
meas tran d_s3 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s3) val=0.9 cross=last td=5.5n
meas tran d_c4 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.c4) val=0.9 cross=last td=5.5n
echo CASE k=6 A=4 B=3 C=0 to A=4 B=7 C=0
alterparam abefore=4
alterparam aafter=4
alterparam bbefore=3
alterparam bafter=7
alterparam cbefore=0
alterparam cafter=0
reset
tran 5p 12n 0 10p
meas tran d_s0 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s0) val=0.9 cross=last td=5.5n
meas tran d_s1 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s1) val=0.9 cross=last td=5.5n
meas tran d_s2 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s2) val=0.9 cross=last td=5.5n
meas tran d_s3 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s3) val=0.9 cross=last td=5.5n
meas tran d_c4 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.c4) val=0.9 cross=last td=5.5n
echo CASE k=6 A=9 B=3 C=0 to A=9 B=7 C=0
alterparam abefore=9
alterparam aafter=9
alterparam bbefore=3
alterparam bafter=7
alterparam cbefore=0
alterparam cafter=0
reset
tran 5p 12n 0 10p
meas tran d_s0 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s0) val=0.9 cross=last td=5.5n
meas tran d_s1 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s1) val=0.9 cross=last td=5.5n
meas tran d_s2 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s2) val=0.9 cross=last td=5.5n
meas tran d_s3 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s3) val=0.9 cross=last td=5.5n
meas tran d_c4 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.c4) val=0.9 cross=last td=5.5n
echo CASE k=6 A=10 B=3 C=0 to A=10 B=7 C=0
alterparam abefore=10
alterparam aafter=10
alterparam bbefore=3
alterparam bafter=7
alterparam cbefore=0
alterparam cafter=0
reset
tran 5p 12n 0 10p
meas tran d_s0 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s0) val=0.9 cross=last td=5.5n
meas tran d_s1 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s1) val=0.9 cross=last td=5.5n
meas tran d_s2 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s2) val=0.9 cross=last td=5.5n
meas tran d_s3 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s3) val=0.9 cross=last td=5.5n
meas tran d_c4 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.c4) val=0.9 cross=last td=5.5n
echo CASE k=6 A=11 B=3 C=0 to A=11 B=7 C=0
alterparam abefore=11
alterparam aafter=11
alterparam bbefore=3
alterparam bafter=7
alterparam cbefore=0
alterparam cafter=0
reset
tran 5p 12n 0 10p
meas tran d_s0 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s0) val=0.9 cross=last td=5.5n
meas tran d_s1 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s1) val=0.9 cross=last td=5.5n
meas tran d_s2 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s2) val=0.9 cross=last td=5.5n
meas tran d_s3 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s3) val=0.9 cross=last td=5.5n
meas tran d_c4 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.c4) val=0.9 cross=last td=5.5n
echo CASE k=6 A=12 B=3 C=0 to A=12 B=7 C=0
alterparam abefore=12
alterparam aafter=12
alterparam bbefore=3
alterparam bafter=7
alterparam cbefore=0
alterparam cafter=0
reset
tran 5p 12n 0 10p
meas tran d_s0 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s0) val=0.9 cross=last td=5.5n
meas tran d_s1 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s1) val=0.9 cross=last td=5.5n
meas tran d_s2 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s2) val=0.9 cross=last td=5.5n
meas tran d_s3 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s3) val=0.9 cross=last td=5.5n
meas tran d_c4 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.c4) val=0.9 cross=last td=5.5n
echo CASE k=6 A=4 B=4 C=0 to A=4 B=0 C=0
alterparam abefore=4
alterparam aafter=4
alterparam bbefore=4
alterparam bafter=0
alterparam cbefore=0
alterparam cafter=0
reset
tran 5p 12n 0 10p
meas tran d_s0 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s0) val=0.9 cross=last td=5.5n
meas tran d_s1 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s1) val=0.9 cross=last td=5.5n
meas tran d_s2 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s2) val=0.9 cross=last td=5.5n
meas tran d_s3 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s3) val=0.9 cross=last td=5.5n
meas tran d_c4 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.c4) val=0.9 cross=last td=5.5n
echo CASE k=6 A=5 B=4 C=0 to A=5 B=0 C=0
alterparam abefore=5
alterparam aafter=5
alterparam bbefore=4
alterparam bafter=0
alterparam cbefore=0
alterparam cafter=0
reset
tran 5p 12n 0 10p
meas tran d_s0 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s0) val=0.9 cross=last td=5.5n
meas tran d_s1 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s1) val=0.9 cross=last td=5.5n
meas tran d_s2 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s2) val=0.9 cross=last td=5.5n
meas tran d_s3 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s3) val=0.9 cross=last td=5.5n
meas tran d_c4 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.c4) val=0.9 cross=last td=5.5n
echo CASE k=6 A=6 B=4 C=0 to A=6 B=0 C=0
alterparam abefore=6
alterparam aafter=6
alterparam bbefore=4
alterparam bafter=0
alterparam cbefore=0
alterparam cafter=0
reset
tran 5p 12n 0 10p
meas tran d_s0 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s0) val=0.9 cross=last td=5.5n
meas tran d_s1 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s1) val=0.9 cross=last td=5.5n
meas tran d_s2 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s2) val=0.9 cross=last td=5.5n
meas tran d_s3 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s3) val=0.9 cross=last td=5.5n
meas tran d_c4 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.c4) val=0.9 cross=last td=5.5n
echo CASE k=6 A=7 B=4 C=0 to A=7 B=0 C=0
alterparam abefore=7
alterparam aafter=7
alterparam bbefore=4
alterparam bafter=0
alterparam cbefore=0
alterparam cafter=0
reset
tran 5p 12n 0 10p
meas tran d_s0 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s0) val=0.9 cross=last td=5.5n
meas tran d_s1 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s1) val=0.9 cross=last td=5.5n
meas tran d_s2 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s2) val=0.9 cross=last td=5.5n
meas tran d_s3 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s3) val=0.9 cross=last td=5.5n
meas tran d_c4 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.c4) val=0.9 cross=last td=5.5n
echo CASE k=6 A=12 B=4 C=0 to A=12 B=0 C=0
alterparam abefore=12
alterparam aafter=12
alterparam bbefore=4
alterparam bafter=0
alterparam cbefore=0
alterparam cafter=0
reset
tran 5p 12n 0 10p
meas tran d_s0 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s0) val=0.9 cross=last td=5.5n
meas tran d_s1 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s1) val=0.9 cross=last td=5.5n
meas tran d_s2 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s2) val=0.9 cross=last td=5.5n
meas tran d_s3 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s3) val=0.9 cross=last td=5.5n
meas tran d_c4 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.c4) val=0.9 cross=last td=5.5n
echo CASE k=6 A=13 B=4 C=0 to A=13 B=0 C=0
alterparam abefore=13
alterparam aafter=13
alterparam bbefore=4
alterparam bafter=0
alterparam cbefore=0
alterparam cafter=0
reset
tran 5p 12n 0 10p
meas tran d_s0 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s0) val=0.9 cross=last td=5.5n
meas tran d_s1 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s1) val=0.9 cross=last td=5.5n
meas tran d_s2 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s2) val=0.9 cross=last td=5.5n
meas tran d_s3 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s3) val=0.9 cross=last td=5.5n
meas tran d_c4 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.c4) val=0.9 cross=last td=5.5n
echo CASE k=6 A=14 B=4 C=0 to A=14 B=0 C=0
alterparam abefore=14
alterparam aafter=14
alterparam bbefore=4
alterparam bafter=0
alterparam cbefore=0
alterparam cafter=0
reset
tran 5p 12n 0 10p
meas tran d_s0 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s0) val=0.9 cross=last td=5.5n
meas tran d_s1 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s1) val=0.9 cross=last td=5.5n
meas tran d_s2 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s2) val=0.9 cross=last td=5.5n
meas tran d_s3 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s3) val=0.9 cross=last td=5.5n
meas tran d_c4 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.c4) val=0.9 cross=last td=5.5n
echo CASE k=6 A=15 B=4 C=0 to A=15 B=0 C=0
alterparam abefore=15
alterparam aafter=15
alterparam bbefore=4
alterparam bafter=0
alterparam cbefore=0
alterparam cafter=0
reset
tran 5p 12n 0 10p
meas tran d_s0 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s0) val=0.9 cross=last td=5.5n
meas tran d_s1 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s1) val=0.9 cross=last td=5.5n
meas tran d_s2 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s2) val=0.9 cross=last td=5.5n
meas tran d_s3 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s3) val=0.9 cross=last td=5.5n
meas tran d_c4 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.c4) val=0.9 cross=last td=5.5n
echo CASE k=6 A=3 B=5 C=0 to A=3 B=1 C=0
alterparam abefore=3
alterparam aafter=3
alterparam bbefore=5
alterparam bafter=1
alterparam cbefore=0
alterparam cafter=0
reset
tran 5p 12n 0 10p
meas tran d_s0 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s0) val=0.9 cross=last td=5.5n
meas tran d_s1 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s1) val=0.9 cross=last td=5.5n
meas tran d_s2 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s2) val=0.9 cross=last td=5.5n
meas tran d_s3 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s3) val=0.9 cross=last td=5.5n
meas tran d_c4 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.c4) val=0.9 cross=last td=5.5n
echo CASE k=6 A=4 B=5 C=0 to A=4 B=1 C=0
alterparam abefore=4
alterparam aafter=4
alterparam bbefore=5
alterparam bafter=1
alterparam cbefore=0
alterparam cafter=0
reset
tran 5p 12n 0 10p
meas tran d_s0 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s0) val=0.9 cross=last td=5.5n
meas tran d_s1 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s1) val=0.9 cross=last td=5.5n
meas tran d_s2 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s2) val=0.9 cross=last td=5.5n
meas tran d_s3 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s3) val=0.9 cross=last td=5.5n
meas tran d_c4 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.c4) val=0.9 cross=last td=5.5n
echo CASE k=6 A=5 B=5 C=0 to A=5 B=1 C=0
alterparam abefore=5
alterparam aafter=5
alterparam bbefore=5
alterparam bafter=1
alterparam cbefore=0
alterparam cafter=0
reset
tran 5p 12n 0 10p
meas tran d_s0 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s0) val=0.9 cross=last td=5.5n
meas tran d_s1 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s1) val=0.9 cross=last td=5.5n
meas tran d_s2 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s2) val=0.9 cross=last td=5.5n
meas tran d_s3 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s3) val=0.9 cross=last td=5.5n
meas tran d_c4 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.c4) val=0.9 cross=last td=5.5n
echo CASE k=6 A=6 B=5 C=0 to A=6 B=1 C=0
alterparam abefore=6
alterparam aafter=6
alterparam bbefore=5
alterparam bafter=1
alterparam cbefore=0
alterparam cafter=0
reset
tran 5p 12n 0 10p
meas tran d_s0 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s0) val=0.9 cross=last td=5.5n
meas tran d_s1 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s1) val=0.9 cross=last td=5.5n
meas tran d_s2 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s2) val=0.9 cross=last td=5.5n
meas tran d_s3 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s3) val=0.9 cross=last td=5.5n
meas tran d_c4 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.c4) val=0.9 cross=last td=5.5n
echo CASE k=6 A=11 B=5 C=0 to A=11 B=1 C=0
alterparam abefore=11
alterparam aafter=11
alterparam bbefore=5
alterparam bafter=1
alterparam cbefore=0
alterparam cafter=0
reset
tran 5p 12n 0 10p
meas tran d_s0 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s0) val=0.9 cross=last td=5.5n
meas tran d_s1 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s1) val=0.9 cross=last td=5.5n
meas tran d_s2 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s2) val=0.9 cross=last td=5.5n
meas tran d_s3 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s3) val=0.9 cross=last td=5.5n
meas tran d_c4 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.c4) val=0.9 cross=last td=5.5n
echo CASE k=6 A=12 B=5 C=0 to A=12 B=1 C=0
alterparam abefore=12
alterparam aafter=12
alterparam bbefore=5
alterparam bafter=1
alterparam cbefore=0
alterparam cafter=0
reset
tran 5p 12n 0 10p
meas tran d_s0 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s0) val=0.9 cross=last td=5.5n
meas tran d_s1 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s1) val=0.9 cross=last td=5.5n
meas tran d_s2 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s2) val=0.9 cross=last td=5.5n
meas tran d_s3 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s3) val=0.9 cross=last td=5.5n
meas tran d_c4 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.c4) val=0.9 cross=last td=5.5n
echo CASE k=6 A=13 B=5 C=0 to A=13 B=1 C=0
alterparam abefore=13
alterparam aafter=13
alterparam bbefore=5
alterparam bafter=1
alterparam cbefore=0
alterparam cafter=0
reset
tran 5p 12n 0 10p
meas tran d_s0 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s0) val=0.9 cross=last td=5.5n
meas tran d_s1 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s1) val=0.9 cross=last td=5.5n
meas tran d_s2 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s2) val=0.9 cross=last td=5.5n
meas tran d_s3 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s3) val=0.9 cross=last td=5.5n
meas tran d_c4 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.c4) val=0.9 cross=last td=5.5n
echo CASE k=6 A=14 B=5 C=0 to A=14 B=1 C=0
alterparam abefore=14
alterparam aafter=14
alterparam bbefore=5
alterparam bafter=1
alterparam cbefore=0
alterparam cafter=0
reset
tran 5p 12n 0 10p
meas tran d_s0 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s0) val=0.9 cross=last td=5.5n
meas tran d_s1 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s1) val=0.9 cross=last td=5.5n
meas tran d_s2 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s2) val=0.9 cross=last td=5.5n
meas tran d_s3 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s3) val=0.9 cross=last td=5.5n
meas tran d_c4 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.c4) val=0.9 cross=last td=5.5n
echo CASE k=6 A=2 B=6 C=0 to A=2 B=2 C=0
alterparam abefore=2
alterparam aafter=2
alterparam bbefore=6
alterparam bafter=2
alterparam cbefore=0
alterparam cafter=0
reset
tran 5p 12n 0 10p
meas tran d_s0 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s0) val=0.9 cross=last td=5.5n
meas tran d_s1 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s1) val=0.9 cross=last td=5.5n
meas tran d_s2 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s2) val=0.9 cross=last td=5.5n
meas tran d_s3 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s3) val=0.9 cross=last td=5.5n
meas tran d_c4 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.c4) val=0.9 cross=last td=5.5n
echo CASE k=6 A=3 B=6 C=0 to A=3 B=2 C=0
alterparam abefore=3
alterparam aafter=3
alterparam bbefore=6
alterparam bafter=2
alterparam cbefore=0
alterparam cafter=0
reset
tran 5p 12n 0 10p
meas tran d_s0 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s0) val=0.9 cross=last td=5.5n
meas tran d_s1 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s1) val=0.9 cross=last td=5.5n
meas tran d_s2 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s2) val=0.9 cross=last td=5.5n
meas tran d_s3 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s3) val=0.9 cross=last td=5.5n
meas tran d_c4 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.c4) val=0.9 cross=last td=5.5n
echo CASE k=6 A=4 B=6 C=0 to A=4 B=2 C=0
alterparam abefore=4
alterparam aafter=4
alterparam bbefore=6
alterparam bafter=2
alterparam cbefore=0
alterparam cafter=0
reset
tran 5p 12n 0 10p
meas tran d_s0 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s0) val=0.9 cross=last td=5.5n
meas tran d_s1 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s1) val=0.9 cross=last td=5.5n
meas tran d_s2 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s2) val=0.9 cross=last td=5.5n
meas tran d_s3 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s3) val=0.9 cross=last td=5.5n
meas tran d_c4 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.c4) val=0.9 cross=last td=5.5n
echo CASE k=6 A=5 B=6 C=0 to A=5 B=2 C=0
alterparam abefore=5
alterparam aafter=5
alterparam bbefore=6
alterparam bafter=2
alterparam cbefore=0
alterparam cafter=0
reset
tran 5p 12n 0 10p
meas tran d_s0 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s0) val=0.9 cross=last td=5.5n
meas tran d_s1 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s1) val=0.9 cross=last td=5.5n
meas tran d_s2 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s2) val=0.9 cross=last td=5.5n
meas tran d_s3 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s3) val=0.9 cross=last td=5.5n
meas tran d_c4 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.c4) val=0.9 cross=last td=5.5n
echo CASE k=6 A=10 B=6 C=0 to A=10 B=2 C=0
alterparam abefore=10
alterparam aafter=10
alterparam bbefore=6
alterparam bafter=2
alterparam cbefore=0
alterparam cafter=0
reset
tran 5p 12n 0 10p
meas tran d_s0 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s0) val=0.9 cross=last td=5.5n
meas tran d_s1 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s1) val=0.9 cross=last td=5.5n
meas tran d_s2 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s2) val=0.9 cross=last td=5.5n
meas tran d_s3 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s3) val=0.9 cross=last td=5.5n
meas tran d_c4 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.c4) val=0.9 cross=last td=5.5n
echo CASE k=6 A=11 B=6 C=0 to A=11 B=2 C=0
alterparam abefore=11
alterparam aafter=11
alterparam bbefore=6
alterparam bafter=2
alterparam cbefore=0
alterparam cafter=0
reset
tran 5p 12n 0 10p
meas tran d_s0 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s0) val=0.9 cross=last td=5.5n
meas tran d_s1 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s1) val=0.9 cross=last td=5.5n
meas tran d_s2 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s2) val=0.9 cross=last td=5.5n
meas tran d_s3 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s3) val=0.9 cross=last td=5.5n
meas tran d_c4 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.c4) val=0.9 cross=last td=5.5n
echo CASE k=6 A=12 B=6 C=0 to A=12 B=2 C=0
alterparam abefore=12
alterparam aafter=12
alterparam bbefore=6
alterparam bafter=2
alterparam cbefore=0
alterparam cafter=0
reset
tran 5p 12n 0 10p
meas tran d_s0 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s0) val=0.9 cross=last td=5.5n
meas tran d_s1 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s1) val=0.9 cross=last td=5.5n
meas tran d_s2 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s2) val=0.9 cross=last td=5.5n
meas tran d_s3 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s3) val=0.9 cross=last td=5.5n
meas tran d_c4 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.c4) val=0.9 cross=last td=5.5n
echo CASE k=6 A=13 B=6 C=0 to A=13 B=2 C=0
alterparam abefore=13
alterparam aafter=13
alterparam bbefore=6
alterparam bafter=2
alterparam cbefore=0
alterparam cafter=0
reset
tran 5p 12n 0 10p
meas tran d_s0 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s0) val=0.9 cross=last td=5.5n
meas tran d_s1 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s1) val=0.9 cross=last td=5.5n
meas tran d_s2 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s2) val=0.9 cross=last td=5.5n
meas tran d_s3 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s3) val=0.9 cross=last td=5.5n
meas tran d_c4 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.c4) val=0.9 cross=last td=5.5n
echo CASE k=6 A=1 B=7 C=0 to A=1 B=3 C=0
alterparam abefore=1
alterparam aafter=1
alterparam bbefore=7
alterparam bafter=3
alterparam cbefore=0
alterparam cafter=0
reset
tran 5p 12n 0 10p
meas tran d_s0 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s0) val=0.9 cross=last td=5.5n
meas tran d_s1 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s1) val=0.9 cross=last td=5.5n
meas tran d_s2 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s2) val=0.9 cross=last td=5.5n
meas tran d_s3 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s3) val=0.9 cross=last td=5.5n
meas tran d_c4 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.c4) val=0.9 cross=last td=5.5n
echo CASE k=6 A=2 B=7 C=0 to A=2 B=3 C=0
alterparam abefore=2
alterparam aafter=2
alterparam bbefore=7
alterparam bafter=3
alterparam cbefore=0
alterparam cafter=0
reset
tran 5p 12n 0 10p
meas tran d_s0 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s0) val=0.9 cross=last td=5.5n
meas tran d_s1 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s1) val=0.9 cross=last td=5.5n
meas tran d_s2 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s2) val=0.9 cross=last td=5.5n
meas tran d_s3 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s3) val=0.9 cross=last td=5.5n
meas tran d_c4 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.c4) val=0.9 cross=last td=5.5n
echo CASE k=6 A=3 B=7 C=0 to A=3 B=3 C=0
alterparam abefore=3
alterparam aafter=3
alterparam bbefore=7
alterparam bafter=3
alterparam cbefore=0
alterparam cafter=0
reset
tran 5p 12n 0 10p
meas tran d_s0 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s0) val=0.9 cross=last td=5.5n
meas tran d_s1 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s1) val=0.9 cross=last td=5.5n
meas tran d_s2 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s2) val=0.9 cross=last td=5.5n
meas tran d_s3 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s3) val=0.9 cross=last td=5.5n
meas tran d_c4 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.c4) val=0.9 cross=last td=5.5n
echo CASE k=6 A=4 B=7 C=0 to A=4 B=3 C=0
alterparam abefore=4
alterparam aafter=4
alterparam bbefore=7
alterparam bafter=3
alterparam cbefore=0
alterparam cafter=0
reset
tran 5p 12n 0 10p
meas tran d_s0 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s0) val=0.9 cross=last td=5.5n
meas tran d_s1 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s1) val=0.9 cross=last td=5.5n
meas tran d_s2 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s2) val=0.9 cross=last td=5.5n
meas tran d_s3 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s3) val=0.9 cross=last td=5.5n
meas tran d_c4 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.c4) val=0.9 cross=last td=5.5n
echo CASE k=6 A=9 B=7 C=0 to A=9 B=3 C=0
alterparam abefore=9
alterparam aafter=9
alterparam bbefore=7
alterparam bafter=3
alterparam cbefore=0
alterparam cafter=0
reset
tran 5p 12n 0 10p
meas tran d_s0 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s0) val=0.9 cross=last td=5.5n
meas tran d_s1 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s1) val=0.9 cross=last td=5.5n
meas tran d_s2 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s2) val=0.9 cross=last td=5.5n
meas tran d_s3 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s3) val=0.9 cross=last td=5.5n
meas tran d_c4 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.c4) val=0.9 cross=last td=5.5n
echo CASE k=6 A=10 B=7 C=0 to A=10 B=3 C=0
alterparam abefore=10
alterparam aafter=10
alterparam bbefore=7
alterparam bafter=3
alterparam cbefore=0
alterparam cafter=0
reset
tran 5p 12n 0 10p
meas tran d_s0 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s0) val=0.9 cross=last td=5.5n
meas tran d_s1 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s1) val=0.9 cross=last td=5.5n
meas tran d_s2 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s2) val=0.9 cross=last td=5.5n
meas tran d_s3 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s3) val=0.9 cross=last td=5.5n
meas tran d_c4 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.c4) val=0.9 cross=last td=5.5n
echo CASE k=6 A=11 B=7 C=0 to A=11 B=3 C=0
alterparam abefore=11
alterparam aafter=11
alterparam bbefore=7
alterparam bafter=3
alterparam cbefore=0
alterparam cafter=0
reset
tran 5p 12n 0 10p
meas tran d_s0 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s0) val=0.9 cross=last td=5.5n
meas tran d_s1 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s1) val=0.9 cross=last td=5.5n
meas tran d_s2 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s2) val=0.9 cross=last td=5.5n
meas tran d_s3 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s3) val=0.9 cross=last td=5.5n
meas tran d_c4 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.c4) val=0.9 cross=last td=5.5n
echo CASE k=6 A=12 B=7 C=0 to A=12 B=3 C=0
alterparam abefore=12
alterparam aafter=12
alterparam bbefore=7
alterparam bafter=3
alterparam cbefore=0
alterparam cafter=0
reset
tran 5p 12n 0 10p
meas tran d_s0 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s0) val=0.9 cross=last td=5.5n
meas tran d_s1 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s1) val=0.9 cross=last td=5.5n
meas tran d_s2 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s2) val=0.9 cross=last td=5.5n
meas tran d_s3 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s3) val=0.9 cross=last td=5.5n
meas tran d_c4 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.c4) val=0.9 cross=last td=5.5n
echo CASE k=6 A=4 B=8 C=0 to A=4 B=12 C=0
alterparam abefore=4
alterparam aafter=4
alterparam bbefore=8
alterparam bafter=12
alterparam cbefore=0
alterparam cafter=0
reset
tran 5p 12n 0 10p
meas tran d_s0 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s0) val=0.9 cross=last td=5.5n
meas tran d_s1 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s1) val=0.9 cross=last td=5.5n
meas tran d_s2 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s2) val=0.9 cross=last td=5.5n
meas tran d_s3 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s3) val=0.9 cross=last td=5.5n
meas tran d_c4 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.c4) val=0.9 cross=last td=5.5n
echo CASE k=6 A=5 B=8 C=0 to A=5 B=12 C=0
alterparam abefore=5
alterparam aafter=5
alterparam bbefore=8
alterparam bafter=12
alterparam cbefore=0
alterparam cafter=0
reset
tran 5p 12n 0 10p
meas tran d_s0 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s0) val=0.9 cross=last td=5.5n
meas tran d_s1 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s1) val=0.9 cross=last td=5.5n
meas tran d_s2 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s2) val=0.9 cross=last td=5.5n
meas tran d_s3 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s3) val=0.9 cross=last td=5.5n
meas tran d_c4 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.c4) val=0.9 cross=last td=5.5n
echo CASE k=6 A=6 B=8 C=0 to A=6 B=12 C=0
alterparam abefore=6
alterparam aafter=6
alterparam bbefore=8
alterparam bafter=12
alterparam cbefore=0
alterparam cafter=0
reset
tran 5p 12n 0 10p
meas tran d_s0 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s0) val=0.9 cross=last td=5.5n
meas tran d_s1 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s1) val=0.9 cross=last td=5.5n
meas tran d_s2 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s2) val=0.9 cross=last td=5.5n
meas tran d_s3 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s3) val=0.9 cross=last td=5.5n
meas tran d_c4 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.c4) val=0.9 cross=last td=5.5n
echo CASE k=6 A=7 B=8 C=0 to A=7 B=12 C=0
alterparam abefore=7
alterparam aafter=7
alterparam bbefore=8
alterparam bafter=12
alterparam cbefore=0
alterparam cafter=0
reset
tran 5p 12n 0 10p
meas tran d_s0 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s0) val=0.9 cross=last td=5.5n
meas tran d_s1 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s1) val=0.9 cross=last td=5.5n
meas tran d_s2 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s2) val=0.9 cross=last td=5.5n
meas tran d_s3 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s3) val=0.9 cross=last td=5.5n
meas tran d_c4 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.c4) val=0.9 cross=last td=5.5n
echo CASE k=6 A=12 B=8 C=0 to A=12 B=12 C=0
alterparam abefore=12
alterparam aafter=12
alterparam bbefore=8
alterparam bafter=12
alterparam cbefore=0
alterparam cafter=0
reset
tran 5p 12n 0 10p
meas tran d_s0 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s0) val=0.9 cross=last td=5.5n
meas tran d_s1 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s1) val=0.9 cross=last td=5.5n
meas tran d_s2 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s2) val=0.9 cross=last td=5.5n
meas tran d_s3 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s3) val=0.9 cross=last td=5.5n
meas tran d_c4 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.c4) val=0.9 cross=last td=5.5n
echo CASE k=6 A=13 B=8 C=0 to A=13 B=12 C=0
alterparam abefore=13
alterparam aafter=13
alterparam bbefore=8
alterparam bafter=12
alterparam cbefore=0
alterparam cafter=0
reset
tran 5p 12n 0 10p
meas tran d_s0 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s0) val=0.9 cross=last td=5.5n
meas tran d_s1 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s1) val=0.9 cross=last td=5.5n
meas tran d_s2 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s2) val=0.9 cross=last td=5.5n
meas tran d_s3 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s3) val=0.9 cross=last td=5.5n
meas tran d_c4 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.c4) val=0.9 cross=last td=5.5n
echo CASE k=6 A=14 B=8 C=0 to A=14 B=12 C=0
alterparam abefore=14
alterparam aafter=14
alterparam bbefore=8
alterparam bafter=12
alterparam cbefore=0
alterparam cafter=0
reset
tran 5p 12n 0 10p
meas tran d_s0 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s0) val=0.9 cross=last td=5.5n
meas tran d_s1 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s1) val=0.9 cross=last td=5.5n
meas tran d_s2 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s2) val=0.9 cross=last td=5.5n
meas tran d_s3 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s3) val=0.9 cross=last td=5.5n
meas tran d_c4 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.c4) val=0.9 cross=last td=5.5n
echo CASE k=6 A=15 B=8 C=0 to A=15 B=12 C=0
alterparam abefore=15
alterparam aafter=15
alterparam bbefore=8
alterparam bafter=12
alterparam cbefore=0
alterparam cafter=0
reset
tran 5p 12n 0 10p
meas tran d_s0 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s0) val=0.9 cross=last td=5.5n
meas tran d_s1 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s1) val=0.9 cross=last td=5.5n
meas tran d_s2 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s2) val=0.9 cross=last td=5.5n
meas tran d_s3 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s3) val=0.9 cross=last td=5.5n
meas tran d_c4 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.c4) val=0.9 cross=last td=5.5n
echo CASE k=6 A=3 B=9 C=0 to A=3 B=13 C=0
alterparam abefore=3
alterparam aafter=3
alterparam bbefore=9
alterparam bafter=13
alterparam cbefore=0
alterparam cafter=0
reset
tran 5p 12n 0 10p
meas tran d_s0 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s0) val=0.9 cross=last td=5.5n
meas tran d_s1 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s1) val=0.9 cross=last td=5.5n
meas tran d_s2 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s2) val=0.9 cross=last td=5.5n
meas tran d_s3 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s3) val=0.9 cross=last td=5.5n
meas tran d_c4 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.c4) val=0.9 cross=last td=5.5n
echo CASE k=6 A=4 B=9 C=0 to A=4 B=13 C=0
alterparam abefore=4
alterparam aafter=4
alterparam bbefore=9
alterparam bafter=13
alterparam cbefore=0
alterparam cafter=0
reset
tran 5p 12n 0 10p
meas tran d_s0 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s0) val=0.9 cross=last td=5.5n
meas tran d_s1 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s1) val=0.9 cross=last td=5.5n
meas tran d_s2 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s2) val=0.9 cross=last td=5.5n
meas tran d_s3 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s3) val=0.9 cross=last td=5.5n
meas tran d_c4 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.c4) val=0.9 cross=last td=5.5n
echo CASE k=6 A=5 B=9 C=0 to A=5 B=13 C=0
alterparam abefore=5
alterparam aafter=5
alterparam bbefore=9
alterparam bafter=13
alterparam cbefore=0
alterparam cafter=0
reset
tran 5p 12n 0 10p
meas tran d_s0 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s0) val=0.9 cross=last td=5.5n
meas tran d_s1 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s1) val=0.9 cross=last td=5.5n
meas tran d_s2 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s2) val=0.9 cross=last td=5.5n
meas tran d_s3 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s3) val=0.9 cross=last td=5.5n
meas tran d_c4 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.c4) val=0.9 cross=last td=5.5n
echo CASE k=6 A=6 B=9 C=0 to A=6 B=13 C=0
alterparam abefore=6
alterparam aafter=6
alterparam bbefore=9
alterparam bafter=13
alterparam cbefore=0
alterparam cafter=0
reset
tran 5p 12n 0 10p
meas tran d_s0 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s0) val=0.9 cross=last td=5.5n
meas tran d_s1 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s1) val=0.9 cross=last td=5.5n
meas tran d_s2 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s2) val=0.9 cross=last td=5.5n
meas tran d_s3 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s3) val=0.9 cross=last td=5.5n
meas tran d_c4 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.c4) val=0.9 cross=last td=5.5n
echo CASE k=6 A=11 B=9 C=0 to A=11 B=13 C=0
alterparam abefore=11
alterparam aafter=11
alterparam bbefore=9
alterparam bafter=13
alterparam cbefore=0
alterparam cafter=0
reset
tran 5p 12n 0 10p
meas tran d_s0 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s0) val=0.9 cross=last td=5.5n
meas tran d_s1 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s1) val=0.9 cross=last td=5.5n
meas tran d_s2 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s2) val=0.9 cross=last td=5.5n
meas tran d_s3 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s3) val=0.9 cross=last td=5.5n
meas tran d_c4 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.c4) val=0.9 cross=last td=5.5n
echo CASE k=6 A=12 B=9 C=0 to A=12 B=13 C=0
alterparam abefore=12
alterparam aafter=12
alterparam bbefore=9
alterparam bafter=13
alterparam cbefore=0
alterparam cafter=0
reset
tran 5p 12n 0 10p
meas tran d_s0 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s0) val=0.9 cross=last td=5.5n
meas tran d_s1 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s1) val=0.9 cross=last td=5.5n
meas tran d_s2 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s2) val=0.9 cross=last td=5.5n
meas tran d_s3 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s3) val=0.9 cross=last td=5.5n
meas tran d_c4 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.c4) val=0.9 cross=last td=5.5n
echo CASE k=6 A=13 B=9 C=0 to A=13 B=13 C=0
alterparam abefore=13
alterparam aafter=13
alterparam bbefore=9
alterparam bafter=13
alterparam cbefore=0
alterparam cafter=0
reset
tran 5p 12n 0 10p
meas tran d_s0 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s0) val=0.9 cross=last td=5.5n
meas tran d_s1 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s1) val=0.9 cross=last td=5.5n
meas tran d_s2 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s2) val=0.9 cross=last td=5.5n
meas tran d_s3 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s3) val=0.9 cross=last td=5.5n
meas tran d_c4 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.c4) val=0.9 cross=last td=5.5n
echo CASE k=6 A=14 B=9 C=0 to A=14 B=13 C=0
alterparam abefore=14
alterparam aafter=14
alterparam bbefore=9
alterparam bafter=13
alterparam cbefore=0
alterparam cafter=0
reset
tran 5p 12n 0 10p
meas tran d_s0 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s0) val=0.9 cross=last td=5.5n
meas tran d_s1 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s1) val=0.9 cross=last td=5.5n
meas tran d_s2 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s2) val=0.9 cross=last td=5.5n
meas tran d_s3 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s3) val=0.9 cross=last td=5.5n
meas tran d_c4 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.c4) val=0.9 cross=last td=5.5n
echo CASE k=6 A=2 B=10 C=0 to A=2 B=14 C=0
alterparam abefore=2
alterparam aafter=2
alterparam bbefore=10
alterparam bafter=14
alterparam cbefore=0
alterparam cafter=0
reset
tran 5p 12n 0 10p
meas tran d_s0 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s0) val=0.9 cross=last td=5.5n
meas tran d_s1 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s1) val=0.9 cross=last td=5.5n
meas tran d_s2 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s2) val=0.9 cross=last td=5.5n
meas tran d_s3 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s3) val=0.9 cross=last td=5.5n
meas tran d_c4 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.c4) val=0.9 cross=last td=5.5n
echo CASE k=6 A=3 B=10 C=0 to A=3 B=14 C=0
alterparam abefore=3
alterparam aafter=3
alterparam bbefore=10
alterparam bafter=14
alterparam cbefore=0
alterparam cafter=0
reset
tran 5p 12n 0 10p
meas tran d_s0 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s0) val=0.9 cross=last td=5.5n
meas tran d_s1 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s1) val=0.9 cross=last td=5.5n
meas tran d_s2 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s2) val=0.9 cross=last td=5.5n
meas tran d_s3 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s3) val=0.9 cross=last td=5.5n
meas tran d_c4 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.c4) val=0.9 cross=last td=5.5n
echo CASE k=6 A=4 B=10 C=0 to A=4 B=14 C=0
alterparam abefore=4
alterparam aafter=4
alterparam bbefore=10
alterparam bafter=14
alterparam cbefore=0
alterparam cafter=0
reset
tran 5p 12n 0 10p
meas tran d_s0 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s0) val=0.9 cross=last td=5.5n
meas tran d_s1 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s1) val=0.9 cross=last td=5.5n
meas tran d_s2 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s2) val=0.9 cross=last td=5.5n
meas tran d_s3 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s3) val=0.9 cross=last td=5.5n
meas tran d_c4 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.c4) val=0.9 cross=last td=5.5n
echo CASE k=6 A=5 B=10 C=0 to A=5 B=14 C=0
alterparam abefore=5
alterparam aafter=5
alterparam bbefore=10
alterparam bafter=14
alterparam cbefore=0
alterparam cafter=0
reset
tran 5p 12n 0 10p
meas tran d_s0 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s0) val=0.9 cross=last td=5.5n
meas tran d_s1 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s1) val=0.9 cross=last td=5.5n
meas tran d_s2 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s2) val=0.9 cross=last td=5.5n
meas tran d_s3 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s3) val=0.9 cross=last td=5.5n
meas tran d_c4 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.c4) val=0.9 cross=last td=5.5n
echo CASE k=6 A=10 B=10 C=0 to A=10 B=14 C=0
alterparam abefore=10
alterparam aafter=10
alterparam bbefore=10
alterparam bafter=14
alterparam cbefore=0
alterparam cafter=0
reset
tran 5p 12n 0 10p
meas tran d_s0 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s0) val=0.9 cross=last td=5.5n
meas tran d_s1 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s1) val=0.9 cross=last td=5.5n
meas tran d_s2 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s2) val=0.9 cross=last td=5.5n
meas tran d_s3 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s3) val=0.9 cross=last td=5.5n
meas tran d_c4 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.c4) val=0.9 cross=last td=5.5n
echo CASE k=6 A=11 B=10 C=0 to A=11 B=14 C=0
alterparam abefore=11
alterparam aafter=11
alterparam bbefore=10
alterparam bafter=14
alterparam cbefore=0
alterparam cafter=0
reset
tran 5p 12n 0 10p
meas tran d_s0 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s0) val=0.9 cross=last td=5.5n
meas tran d_s1 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s1) val=0.9 cross=last td=5.5n
meas tran d_s2 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s2) val=0.9 cross=last td=5.5n
meas tran d_s3 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s3) val=0.9 cross=last td=5.5n
meas tran d_c4 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.c4) val=0.9 cross=last td=5.5n
echo CASE k=6 A=12 B=10 C=0 to A=12 B=14 C=0
alterparam abefore=12
alterparam aafter=12
alterparam bbefore=10
alterparam bafter=14
alterparam cbefore=0
alterparam cafter=0
reset
tran 5p 12n 0 10p
meas tran d_s0 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s0) val=0.9 cross=last td=5.5n
meas tran d_s1 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s1) val=0.9 cross=last td=5.5n
meas tran d_s2 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s2) val=0.9 cross=last td=5.5n
meas tran d_s3 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s3) val=0.9 cross=last td=5.5n
meas tran d_c4 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.c4) val=0.9 cross=last td=5.5n
echo CASE k=6 A=13 B=10 C=0 to A=13 B=14 C=0
alterparam abefore=13
alterparam aafter=13
alterparam bbefore=10
alterparam bafter=14
alterparam cbefore=0
alterparam cafter=0
reset
tran 5p 12n 0 10p
meas tran d_s0 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s0) val=0.9 cross=last td=5.5n
meas tran d_s1 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s1) val=0.9 cross=last td=5.5n
meas tran d_s2 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s2) val=0.9 cross=last td=5.5n
meas tran d_s3 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s3) val=0.9 cross=last td=5.5n
meas tran d_c4 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.c4) val=0.9 cross=last td=5.5n
echo CASE k=6 A=1 B=11 C=0 to A=1 B=15 C=0
alterparam abefore=1
alterparam aafter=1
alterparam bbefore=11
alterparam bafter=15
alterparam cbefore=0
alterparam cafter=0
reset
tran 5p 12n 0 10p
meas tran d_s0 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s0) val=0.9 cross=last td=5.5n
meas tran d_s1 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s1) val=0.9 cross=last td=5.5n
meas tran d_s2 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s2) val=0.9 cross=last td=5.5n
meas tran d_s3 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s3) val=0.9 cross=last td=5.5n
meas tran d_c4 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.c4) val=0.9 cross=last td=5.5n
echo CASE k=6 A=2 B=11 C=0 to A=2 B=15 C=0
alterparam abefore=2
alterparam aafter=2
alterparam bbefore=11
alterparam bafter=15
alterparam cbefore=0
alterparam cafter=0
reset
tran 5p 12n 0 10p
meas tran d_s0 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s0) val=0.9 cross=last td=5.5n
meas tran d_s1 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s1) val=0.9 cross=last td=5.5n
meas tran d_s2 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s2) val=0.9 cross=last td=5.5n
meas tran d_s3 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s3) val=0.9 cross=last td=5.5n
meas tran d_c4 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.c4) val=0.9 cross=last td=5.5n
echo CASE k=6 A=3 B=11 C=0 to A=3 B=15 C=0
alterparam abefore=3
alterparam aafter=3
alterparam bbefore=11
alterparam bafter=15
alterparam cbefore=0
alterparam cafter=0
reset
tran 5p 12n 0 10p
meas tran d_s0 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s0) val=0.9 cross=last td=5.5n
meas tran d_s1 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s1) val=0.9 cross=last td=5.5n
meas tran d_s2 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s2) val=0.9 cross=last td=5.5n
meas tran d_s3 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s3) val=0.9 cross=last td=5.5n
meas tran d_c4 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.c4) val=0.9 cross=last td=5.5n
echo CASE k=6 A=4 B=11 C=0 to A=4 B=15 C=0
alterparam abefore=4
alterparam aafter=4
alterparam bbefore=11
alterparam bafter=15
alterparam cbefore=0
alterparam cafter=0
reset
tran 5p 12n 0 10p
meas tran d_s0 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s0) val=0.9 cross=last td=5.5n
meas tran d_s1 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s1) val=0.9 cross=last td=5.5n
meas tran d_s2 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s2) val=0.9 cross=last td=5.5n
meas tran d_s3 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s3) val=0.9 cross=last td=5.5n
meas tran d_c4 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.c4) val=0.9 cross=last td=5.5n
echo CASE k=6 A=9 B=11 C=0 to A=9 B=15 C=0
alterparam abefore=9
alterparam aafter=9
alterparam bbefore=11
alterparam bafter=15
alterparam cbefore=0
alterparam cafter=0
reset
tran 5p 12n 0 10p
meas tran d_s0 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s0) val=0.9 cross=last td=5.5n
meas tran d_s1 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s1) val=0.9 cross=last td=5.5n
meas tran d_s2 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s2) val=0.9 cross=last td=5.5n
meas tran d_s3 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s3) val=0.9 cross=last td=5.5n
meas tran d_c4 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.c4) val=0.9 cross=last td=5.5n
echo CASE k=6 A=10 B=11 C=0 to A=10 B=15 C=0
alterparam abefore=10
alterparam aafter=10
alterparam bbefore=11
alterparam bafter=15
alterparam cbefore=0
alterparam cafter=0
reset
tran 5p 12n 0 10p
meas tran d_s0 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s0) val=0.9 cross=last td=5.5n
meas tran d_s1 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s1) val=0.9 cross=last td=5.5n
meas tran d_s2 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s2) val=0.9 cross=last td=5.5n
meas tran d_s3 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s3) val=0.9 cross=last td=5.5n
meas tran d_c4 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.c4) val=0.9 cross=last td=5.5n
echo CASE k=6 A=11 B=11 C=0 to A=11 B=15 C=0
alterparam abefore=11
alterparam aafter=11
alterparam bbefore=11
alterparam bafter=15
alterparam cbefore=0
alterparam cafter=0
reset
tran 5p 12n 0 10p
meas tran d_s0 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s0) val=0.9 cross=last td=5.5n
meas tran d_s1 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s1) val=0.9 cross=last td=5.5n
meas tran d_s2 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s2) val=0.9 cross=last td=5.5n
meas tran d_s3 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s3) val=0.9 cross=last td=5.5n
meas tran d_c4 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.c4) val=0.9 cross=last td=5.5n
echo CASE k=6 A=12 B=11 C=0 to A=12 B=15 C=0
alterparam abefore=12
alterparam aafter=12
alterparam bbefore=11
alterparam bafter=15
alterparam cbefore=0
alterparam cafter=0
reset
tran 5p 12n 0 10p
meas tran d_s0 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s0) val=0.9 cross=last td=5.5n
meas tran d_s1 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s1) val=0.9 cross=last td=5.5n
meas tran d_s2 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s2) val=0.9 cross=last td=5.5n
meas tran d_s3 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s3) val=0.9 cross=last td=5.5n
meas tran d_c4 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.c4) val=0.9 cross=last td=5.5n
echo CASE k=6 A=4 B=12 C=0 to A=4 B=8 C=0
alterparam abefore=4
alterparam aafter=4
alterparam bbefore=12
alterparam bafter=8
alterparam cbefore=0
alterparam cafter=0
reset
tran 5p 12n 0 10p
meas tran d_s0 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s0) val=0.9 cross=last td=5.5n
meas tran d_s1 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s1) val=0.9 cross=last td=5.5n
meas tran d_s2 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s2) val=0.9 cross=last td=5.5n
meas tran d_s3 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s3) val=0.9 cross=last td=5.5n
meas tran d_c4 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.c4) val=0.9 cross=last td=5.5n
echo CASE k=6 A=5 B=12 C=0 to A=5 B=8 C=0
alterparam abefore=5
alterparam aafter=5
alterparam bbefore=12
alterparam bafter=8
alterparam cbefore=0
alterparam cafter=0
reset
tran 5p 12n 0 10p
meas tran d_s0 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s0) val=0.9 cross=last td=5.5n
meas tran d_s1 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s1) val=0.9 cross=last td=5.5n
meas tran d_s2 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s2) val=0.9 cross=last td=5.5n
meas tran d_s3 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s3) val=0.9 cross=last td=5.5n
meas tran d_c4 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.c4) val=0.9 cross=last td=5.5n
echo CASE k=6 A=6 B=12 C=0 to A=6 B=8 C=0
alterparam abefore=6
alterparam aafter=6
alterparam bbefore=12
alterparam bafter=8
alterparam cbefore=0
alterparam cafter=0
reset
tran 5p 12n 0 10p
meas tran d_s0 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s0) val=0.9 cross=last td=5.5n
meas tran d_s1 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s1) val=0.9 cross=last td=5.5n
meas tran d_s2 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s2) val=0.9 cross=last td=5.5n
meas tran d_s3 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s3) val=0.9 cross=last td=5.5n
meas tran d_c4 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.c4) val=0.9 cross=last td=5.5n
echo CASE k=6 A=7 B=12 C=0 to A=7 B=8 C=0
alterparam abefore=7
alterparam aafter=7
alterparam bbefore=12
alterparam bafter=8
alterparam cbefore=0
alterparam cafter=0
reset
tran 5p 12n 0 10p
meas tran d_s0 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s0) val=0.9 cross=last td=5.5n
meas tran d_s1 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s1) val=0.9 cross=last td=5.5n
meas tran d_s2 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s2) val=0.9 cross=last td=5.5n
meas tran d_s3 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s3) val=0.9 cross=last td=5.5n
meas tran d_c4 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.c4) val=0.9 cross=last td=5.5n
echo CASE k=6 A=12 B=12 C=0 to A=12 B=8 C=0
alterparam abefore=12
alterparam aafter=12
alterparam bbefore=12
alterparam bafter=8
alterparam cbefore=0
alterparam cafter=0
reset
tran 5p 12n 0 10p
meas tran d_s0 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s0) val=0.9 cross=last td=5.5n
meas tran d_s1 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s1) val=0.9 cross=last td=5.5n
meas tran d_s2 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s2) val=0.9 cross=last td=5.5n
meas tran d_s3 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s3) val=0.9 cross=last td=5.5n
meas tran d_c4 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.c4) val=0.9 cross=last td=5.5n
echo CASE k=6 A=13 B=12 C=0 to A=13 B=8 C=0
alterparam abefore=13
alterparam aafter=13
alterparam bbefore=12
alterparam bafter=8
alterparam cbefore=0
alterparam cafter=0
reset
tran 5p 12n 0 10p
meas tran d_s0 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s0) val=0.9 cross=last td=5.5n
meas tran d_s1 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s1) val=0.9 cross=last td=5.5n
meas tran d_s2 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s2) val=0.9 cross=last td=5.5n
meas tran d_s3 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s3) val=0.9 cross=last td=5.5n
meas tran d_c4 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.c4) val=0.9 cross=last td=5.5n
echo CASE k=6 A=14 B=12 C=0 to A=14 B=8 C=0
alterparam abefore=14
alterparam aafter=14
alterparam bbefore=12
alterparam bafter=8
alterparam cbefore=0
alterparam cafter=0
reset
tran 5p 12n 0 10p
meas tran d_s0 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s0) val=0.9 cross=last td=5.5n
meas tran d_s1 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s1) val=0.9 cross=last td=5.5n
meas tran d_s2 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s2) val=0.9 cross=last td=5.5n
meas tran d_s3 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s3) val=0.9 cross=last td=5.5n
meas tran d_c4 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.c4) val=0.9 cross=last td=5.5n
echo CASE k=6 A=15 B=12 C=0 to A=15 B=8 C=0
alterparam abefore=15
alterparam aafter=15
alterparam bbefore=12
alterparam bafter=8
alterparam cbefore=0
alterparam cafter=0
reset
tran 5p 12n 0 10p
meas tran d_s0 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s0) val=0.9 cross=last td=5.5n
meas tran d_s1 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s1) val=0.9 cross=last td=5.5n
meas tran d_s2 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s2) val=0.9 cross=last td=5.5n
meas tran d_s3 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s3) val=0.9 cross=last td=5.5n
meas tran d_c4 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.c4) val=0.9 cross=last td=5.5n
echo CASE k=6 A=3 B=13 C=0 to A=3 B=9 C=0
alterparam abefore=3
alterparam aafter=3
alterparam bbefore=13
alterparam bafter=9
alterparam cbefore=0
alterparam cafter=0
reset
tran 5p 12n 0 10p
meas tran d_s0 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s0) val=0.9 cross=last td=5.5n
meas tran d_s1 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s1) val=0.9 cross=last td=5.5n
meas tran d_s2 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s2) val=0.9 cross=last td=5.5n
meas tran d_s3 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s3) val=0.9 cross=last td=5.5n
meas tran d_c4 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.c4) val=0.9 cross=last td=5.5n
echo CASE k=6 A=4 B=13 C=0 to A=4 B=9 C=0
alterparam abefore=4
alterparam aafter=4
alterparam bbefore=13
alterparam bafter=9
alterparam cbefore=0
alterparam cafter=0
reset
tran 5p 12n 0 10p
meas tran d_s0 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s0) val=0.9 cross=last td=5.5n
meas tran d_s1 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s1) val=0.9 cross=last td=5.5n
meas tran d_s2 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s2) val=0.9 cross=last td=5.5n
meas tran d_s3 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s3) val=0.9 cross=last td=5.5n
meas tran d_c4 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.c4) val=0.9 cross=last td=5.5n
echo CASE k=6 A=5 B=13 C=0 to A=5 B=9 C=0
alterparam abefore=5
alterparam aafter=5
alterparam bbefore=13
alterparam bafter=9
alterparam cbefore=0
alterparam cafter=0
reset
tran 5p 12n 0 10p
meas tran d_s0 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s0) val=0.9 cross=last td=5.5n
meas tran d_s1 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s1) val=0.9 cross=last td=5.5n
meas tran d_s2 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s2) val=0.9 cross=last td=5.5n
meas tran d_s3 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s3) val=0.9 cross=last td=5.5n
meas tran d_c4 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.c4) val=0.9 cross=last td=5.5n
echo CASE k=6 A=6 B=13 C=0 to A=6 B=9 C=0
alterparam abefore=6
alterparam aafter=6
alterparam bbefore=13
alterparam bafter=9
alterparam cbefore=0
alterparam cafter=0
reset
tran 5p 12n 0 10p
meas tran d_s0 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s0) val=0.9 cross=last td=5.5n
meas tran d_s1 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s1) val=0.9 cross=last td=5.5n
meas tran d_s2 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s2) val=0.9 cross=last td=5.5n
meas tran d_s3 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s3) val=0.9 cross=last td=5.5n
meas tran d_c4 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.c4) val=0.9 cross=last td=5.5n
echo CASE k=6 A=11 B=13 C=0 to A=11 B=9 C=0
alterparam abefore=11
alterparam aafter=11
alterparam bbefore=13
alterparam bafter=9
alterparam cbefore=0
alterparam cafter=0
reset
tran 5p 12n 0 10p
meas tran d_s0 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s0) val=0.9 cross=last td=5.5n
meas tran d_s1 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s1) val=0.9 cross=last td=5.5n
meas tran d_s2 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s2) val=0.9 cross=last td=5.5n
meas tran d_s3 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s3) val=0.9 cross=last td=5.5n
meas tran d_c4 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.c4) val=0.9 cross=last td=5.5n
echo CASE k=6 A=12 B=13 C=0 to A=12 B=9 C=0
alterparam abefore=12
alterparam aafter=12
alterparam bbefore=13
alterparam bafter=9
alterparam cbefore=0
alterparam cafter=0
reset
tran 5p 12n 0 10p
meas tran d_s0 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s0) val=0.9 cross=last td=5.5n
meas tran d_s1 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s1) val=0.9 cross=last td=5.5n
meas tran d_s2 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s2) val=0.9 cross=last td=5.5n
meas tran d_s3 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s3) val=0.9 cross=last td=5.5n
meas tran d_c4 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.c4) val=0.9 cross=last td=5.5n
echo CASE k=6 A=13 B=13 C=0 to A=13 B=9 C=0
alterparam abefore=13
alterparam aafter=13
alterparam bbefore=13
alterparam bafter=9
alterparam cbefore=0
alterparam cafter=0
reset
tran 5p 12n 0 10p
meas tran d_s0 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s0) val=0.9 cross=last td=5.5n
meas tran d_s1 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s1) val=0.9 cross=last td=5.5n
meas tran d_s2 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s2) val=0.9 cross=last td=5.5n
meas tran d_s3 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s3) val=0.9 cross=last td=5.5n
meas tran d_c4 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.c4) val=0.9 cross=last td=5.5n
echo CASE k=6 A=14 B=13 C=0 to A=14 B=9 C=0
alterparam abefore=14
alterparam aafter=14
alterparam bbefore=13
alterparam bafter=9
alterparam cbefore=0
alterparam cafter=0
reset
tran 5p 12n 0 10p
meas tran d_s0 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s0) val=0.9 cross=last td=5.5n
meas tran d_s1 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s1) val=0.9 cross=last td=5.5n
meas tran d_s2 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s2) val=0.9 cross=last td=5.5n
meas tran d_s3 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s3) val=0.9 cross=last td=5.5n
meas tran d_c4 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.c4) val=0.9 cross=last td=5.5n
echo CASE k=6 A=2 B=14 C=0 to A=2 B=10 C=0
alterparam abefore=2
alterparam aafter=2
alterparam bbefore=14
alterparam bafter=10
alterparam cbefore=0
alterparam cafter=0
reset
tran 5p 12n 0 10p
meas tran d_s0 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s0) val=0.9 cross=last td=5.5n
meas tran d_s1 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s1) val=0.9 cross=last td=5.5n
meas tran d_s2 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s2) val=0.9 cross=last td=5.5n
meas tran d_s3 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s3) val=0.9 cross=last td=5.5n
meas tran d_c4 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.c4) val=0.9 cross=last td=5.5n
echo CASE k=6 A=3 B=14 C=0 to A=3 B=10 C=0
alterparam abefore=3
alterparam aafter=3
alterparam bbefore=14
alterparam bafter=10
alterparam cbefore=0
alterparam cafter=0
reset
tran 5p 12n 0 10p
meas tran d_s0 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s0) val=0.9 cross=last td=5.5n
meas tran d_s1 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s1) val=0.9 cross=last td=5.5n
meas tran d_s2 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s2) val=0.9 cross=last td=5.5n
meas tran d_s3 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s3) val=0.9 cross=last td=5.5n
meas tran d_c4 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.c4) val=0.9 cross=last td=5.5n
echo CASE k=6 A=4 B=14 C=0 to A=4 B=10 C=0
alterparam abefore=4
alterparam aafter=4
alterparam bbefore=14
alterparam bafter=10
alterparam cbefore=0
alterparam cafter=0
reset
tran 5p 12n 0 10p
meas tran d_s0 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s0) val=0.9 cross=last td=5.5n
meas tran d_s1 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s1) val=0.9 cross=last td=5.5n
meas tran d_s2 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s2) val=0.9 cross=last td=5.5n
meas tran d_s3 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s3) val=0.9 cross=last td=5.5n
meas tran d_c4 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.c4) val=0.9 cross=last td=5.5n
echo CASE k=6 A=5 B=14 C=0 to A=5 B=10 C=0
alterparam abefore=5
alterparam aafter=5
alterparam bbefore=14
alterparam bafter=10
alterparam cbefore=0
alterparam cafter=0
reset
tran 5p 12n 0 10p
meas tran d_s0 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s0) val=0.9 cross=last td=5.5n
meas tran d_s1 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s1) val=0.9 cross=last td=5.5n
meas tran d_s2 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s2) val=0.9 cross=last td=5.5n
meas tran d_s3 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s3) val=0.9 cross=last td=5.5n
meas tran d_c4 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.c4) val=0.9 cross=last td=5.5n
echo CASE k=6 A=10 B=14 C=0 to A=10 B=10 C=0
alterparam abefore=10
alterparam aafter=10
alterparam bbefore=14
alterparam bafter=10
alterparam cbefore=0
alterparam cafter=0
reset
tran 5p 12n 0 10p
meas tran d_s0 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s0) val=0.9 cross=last td=5.5n
meas tran d_s1 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s1) val=0.9 cross=last td=5.5n
meas tran d_s2 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s2) val=0.9 cross=last td=5.5n
meas tran d_s3 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s3) val=0.9 cross=last td=5.5n
meas tran d_c4 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.c4) val=0.9 cross=last td=5.5n
echo CASE k=6 A=11 B=14 C=0 to A=11 B=10 C=0
alterparam abefore=11
alterparam aafter=11
alterparam bbefore=14
alterparam bafter=10
alterparam cbefore=0
alterparam cafter=0
reset
tran 5p 12n 0 10p
meas tran d_s0 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s0) val=0.9 cross=last td=5.5n
meas tran d_s1 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s1) val=0.9 cross=last td=5.5n
meas tran d_s2 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s2) val=0.9 cross=last td=5.5n
meas tran d_s3 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s3) val=0.9 cross=last td=5.5n
meas tran d_c4 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.c4) val=0.9 cross=last td=5.5n
echo CASE k=6 A=12 B=14 C=0 to A=12 B=10 C=0
alterparam abefore=12
alterparam aafter=12
alterparam bbefore=14
alterparam bafter=10
alterparam cbefore=0
alterparam cafter=0
reset
tran 5p 12n 0 10p
meas tran d_s0 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s0) val=0.9 cross=last td=5.5n
meas tran d_s1 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s1) val=0.9 cross=last td=5.5n
meas tran d_s2 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s2) val=0.9 cross=last td=5.5n
meas tran d_s3 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s3) val=0.9 cross=last td=5.5n
meas tran d_c4 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.c4) val=0.9 cross=last td=5.5n
echo CASE k=6 A=13 B=14 C=0 to A=13 B=10 C=0
alterparam abefore=13
alterparam aafter=13
alterparam bbefore=14
alterparam bafter=10
alterparam cbefore=0
alterparam cafter=0
reset
tran 5p 12n 0 10p
meas tran d_s0 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s0) val=0.9 cross=last td=5.5n
meas tran d_s1 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s1) val=0.9 cross=last td=5.5n
meas tran d_s2 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s2) val=0.9 cross=last td=5.5n
meas tran d_s3 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s3) val=0.9 cross=last td=5.5n
meas tran d_c4 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.c4) val=0.9 cross=last td=5.5n
echo CASE k=6 A=1 B=15 C=0 to A=1 B=11 C=0
alterparam abefore=1
alterparam aafter=1
alterparam bbefore=15
alterparam bafter=11
alterparam cbefore=0
alterparam cafter=0
reset
tran 5p 12n 0 10p
meas tran d_s0 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s0) val=0.9 cross=last td=5.5n
meas tran d_s1 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s1) val=0.9 cross=last td=5.5n
meas tran d_s2 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s2) val=0.9 cross=last td=5.5n
meas tran d_s3 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s3) val=0.9 cross=last td=5.5n
meas tran d_c4 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.c4) val=0.9 cross=last td=5.5n
echo CASE k=6 A=2 B=15 C=0 to A=2 B=11 C=0
alterparam abefore=2
alterparam aafter=2
alterparam bbefore=15
alterparam bafter=11
alterparam cbefore=0
alterparam cafter=0
reset
tran 5p 12n 0 10p
meas tran d_s0 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s0) val=0.9 cross=last td=5.5n
meas tran d_s1 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s1) val=0.9 cross=last td=5.5n
meas tran d_s2 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s2) val=0.9 cross=last td=5.5n
meas tran d_s3 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s3) val=0.9 cross=last td=5.5n
meas tran d_c4 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.c4) val=0.9 cross=last td=5.5n
echo CASE k=6 A=3 B=15 C=0 to A=3 B=11 C=0
alterparam abefore=3
alterparam aafter=3
alterparam bbefore=15
alterparam bafter=11
alterparam cbefore=0
alterparam cafter=0
reset
tran 5p 12n 0 10p
meas tran d_s0 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s0) val=0.9 cross=last td=5.5n
meas tran d_s1 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s1) val=0.9 cross=last td=5.5n
meas tran d_s2 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s2) val=0.9 cross=last td=5.5n
meas tran d_s3 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s3) val=0.9 cross=last td=5.5n
meas tran d_c4 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.c4) val=0.9 cross=last td=5.5n
echo CASE k=6 A=4 B=15 C=0 to A=4 B=11 C=0
alterparam abefore=4
alterparam aafter=4
alterparam bbefore=15
alterparam bafter=11
alterparam cbefore=0
alterparam cafter=0
reset
tran 5p 12n 0 10p
meas tran d_s0 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s0) val=0.9 cross=last td=5.5n
meas tran d_s1 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s1) val=0.9 cross=last td=5.5n
meas tran d_s2 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s2) val=0.9 cross=last td=5.5n
meas tran d_s3 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s3) val=0.9 cross=last td=5.5n
meas tran d_c4 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.c4) val=0.9 cross=last td=5.5n
echo CASE k=6 A=9 B=15 C=0 to A=9 B=11 C=0
alterparam abefore=9
alterparam aafter=9
alterparam bbefore=15
alterparam bafter=11
alterparam cbefore=0
alterparam cafter=0
reset
tran 5p 12n 0 10p
meas tran d_s0 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s0) val=0.9 cross=last td=5.5n
meas tran d_s1 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s1) val=0.9 cross=last td=5.5n
meas tran d_s2 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s2) val=0.9 cross=last td=5.5n
meas tran d_s3 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s3) val=0.9 cross=last td=5.5n
meas tran d_c4 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.c4) val=0.9 cross=last td=5.5n
echo CASE k=6 A=10 B=15 C=0 to A=10 B=11 C=0
alterparam abefore=10
alterparam aafter=10
alterparam bbefore=15
alterparam bafter=11
alterparam cbefore=0
alterparam cafter=0
reset
tran 5p 12n 0 10p
meas tran d_s0 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s0) val=0.9 cross=last td=5.5n
meas tran d_s1 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s1) val=0.9 cross=last td=5.5n
meas tran d_s2 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s2) val=0.9 cross=last td=5.5n
meas tran d_s3 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s3) val=0.9 cross=last td=5.5n
meas tran d_c4 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.c4) val=0.9 cross=last td=5.5n
echo CASE k=6 A=11 B=15 C=0 to A=11 B=11 C=0
alterparam abefore=11
alterparam aafter=11
alterparam bbefore=15
alterparam bafter=11
alterparam cbefore=0
alterparam cafter=0
reset
tran 5p 12n 0 10p
meas tran d_s0 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s0) val=0.9 cross=last td=5.5n
meas tran d_s1 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s1) val=0.9 cross=last td=5.5n
meas tran d_s2 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s2) val=0.9 cross=last td=5.5n
meas tran d_s3 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s3) val=0.9 cross=last td=5.5n
meas tran d_c4 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.c4) val=0.9 cross=last td=5.5n
echo CASE k=6 A=12 B=15 C=0 to A=12 B=11 C=0
alterparam abefore=12
alterparam aafter=12
alterparam bbefore=15
alterparam bafter=11
alterparam cbefore=0
alterparam cafter=0
reset
tran 5p 12n 0 10p
meas tran d_s0 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s0) val=0.9 cross=last td=5.5n
meas tran d_s1 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s1) val=0.9 cross=last td=5.5n
meas tran d_s2 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s2) val=0.9 cross=last td=5.5n
meas tran d_s3 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s3) val=0.9 cross=last td=5.5n
meas tran d_c4 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.c4) val=0.9 cross=last td=5.5n
echo CASE k=6 A=3 B=0 C=1 to A=3 B=4 C=1
alterparam abefore=3
alterparam aafter=3
alterparam bbefore=0
alterparam bafter=4
alterparam cbefore=1
alterparam cafter=1
reset
tran 5p 12n 0 10p
meas tran d_s0 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s0) val=0.9 cross=last td=5.5n
meas tran d_s1 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s1) val=0.9 cross=last td=5.5n
meas tran d_s2 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s2) val=0.9 cross=last td=5.5n
meas tran d_s3 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s3) val=0.9 cross=last td=5.5n
meas tran d_c4 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.c4) val=0.9 cross=last td=5.5n
echo CASE k=6 A=4 B=0 C=1 to A=4 B=4 C=1
alterparam abefore=4
alterparam aafter=4
alterparam bbefore=0
alterparam bafter=4
alterparam cbefore=1
alterparam cafter=1
reset
tran 5p 12n 0 10p
meas tran d_s0 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s0) val=0.9 cross=last td=5.5n
meas tran d_s1 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s1) val=0.9 cross=last td=5.5n
meas tran d_s2 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s2) val=0.9 cross=last td=5.5n
meas tran d_s3 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s3) val=0.9 cross=last td=5.5n
meas tran d_c4 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.c4) val=0.9 cross=last td=5.5n
echo CASE k=6 A=5 B=0 C=1 to A=5 B=4 C=1
alterparam abefore=5
alterparam aafter=5
alterparam bbefore=0
alterparam bafter=4
alterparam cbefore=1
alterparam cafter=1
reset
tran 5p 12n 0 10p
meas tran d_s0 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s0) val=0.9 cross=last td=5.5n
meas tran d_s1 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s1) val=0.9 cross=last td=5.5n
meas tran d_s2 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s2) val=0.9 cross=last td=5.5n
meas tran d_s3 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s3) val=0.9 cross=last td=5.5n
meas tran d_c4 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.c4) val=0.9 cross=last td=5.5n
echo CASE k=6 A=6 B=0 C=1 to A=6 B=4 C=1
alterparam abefore=6
alterparam aafter=6
alterparam bbefore=0
alterparam bafter=4
alterparam cbefore=1
alterparam cafter=1
reset
tran 5p 12n 0 10p
meas tran d_s0 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s0) val=0.9 cross=last td=5.5n
meas tran d_s1 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s1) val=0.9 cross=last td=5.5n
meas tran d_s2 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s2) val=0.9 cross=last td=5.5n
meas tran d_s3 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s3) val=0.9 cross=last td=5.5n
meas tran d_c4 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.c4) val=0.9 cross=last td=5.5n
echo CASE k=6 A=11 B=0 C=1 to A=11 B=4 C=1
alterparam abefore=11
alterparam aafter=11
alterparam bbefore=0
alterparam bafter=4
alterparam cbefore=1
alterparam cafter=1
reset
tran 5p 12n 0 10p
meas tran d_s0 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s0) val=0.9 cross=last td=5.5n
meas tran d_s1 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s1) val=0.9 cross=last td=5.5n
meas tran d_s2 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s2) val=0.9 cross=last td=5.5n
meas tran d_s3 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s3) val=0.9 cross=last td=5.5n
meas tran d_c4 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.c4) val=0.9 cross=last td=5.5n
echo CASE k=6 A=12 B=0 C=1 to A=12 B=4 C=1
alterparam abefore=12
alterparam aafter=12
alterparam bbefore=0
alterparam bafter=4
alterparam cbefore=1
alterparam cafter=1
reset
tran 5p 12n 0 10p
meas tran d_s0 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s0) val=0.9 cross=last td=5.5n
meas tran d_s1 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s1) val=0.9 cross=last td=5.5n
meas tran d_s2 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s2) val=0.9 cross=last td=5.5n
meas tran d_s3 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s3) val=0.9 cross=last td=5.5n
meas tran d_c4 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.c4) val=0.9 cross=last td=5.5n
echo CASE k=6 A=13 B=0 C=1 to A=13 B=4 C=1
alterparam abefore=13
alterparam aafter=13
alterparam bbefore=0
alterparam bafter=4
alterparam cbefore=1
alterparam cafter=1
reset
tran 5p 12n 0 10p
meas tran d_s0 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s0) val=0.9 cross=last td=5.5n
meas tran d_s1 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s1) val=0.9 cross=last td=5.5n
meas tran d_s2 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s2) val=0.9 cross=last td=5.5n
meas tran d_s3 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s3) val=0.9 cross=last td=5.5n
meas tran d_c4 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.c4) val=0.9 cross=last td=5.5n
echo CASE k=6 A=14 B=0 C=1 to A=14 B=4 C=1
alterparam abefore=14
alterparam aafter=14
alterparam bbefore=0
alterparam bafter=4
alterparam cbefore=1
alterparam cafter=1
reset
tran 5p 12n 0 10p
meas tran d_s0 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s0) val=0.9 cross=last td=5.5n
meas tran d_s1 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s1) val=0.9 cross=last td=5.5n
meas tran d_s2 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s2) val=0.9 cross=last td=5.5n
meas tran d_s3 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s3) val=0.9 cross=last td=5.5n
meas tran d_c4 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.c4) val=0.9 cross=last td=5.5n
echo CASE k=6 A=2 B=1 C=1 to A=2 B=5 C=1
alterparam abefore=2
alterparam aafter=2
alterparam bbefore=1
alterparam bafter=5
alterparam cbefore=1
alterparam cafter=1
reset
tran 5p 12n 0 10p
meas tran d_s0 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s0) val=0.9 cross=last td=5.5n
meas tran d_s1 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s1) val=0.9 cross=last td=5.5n
meas tran d_s2 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s2) val=0.9 cross=last td=5.5n
meas tran d_s3 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s3) val=0.9 cross=last td=5.5n
meas tran d_c4 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.c4) val=0.9 cross=last td=5.5n
echo CASE k=6 A=3 B=1 C=1 to A=3 B=5 C=1
alterparam abefore=3
alterparam aafter=3
alterparam bbefore=1
alterparam bafter=5
alterparam cbefore=1
alterparam cafter=1
reset
tran 5p 12n 0 10p
meas tran d_s0 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s0) val=0.9 cross=last td=5.5n
meas tran d_s1 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s1) val=0.9 cross=last td=5.5n
meas tran d_s2 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s2) val=0.9 cross=last td=5.5n
meas tran d_s3 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s3) val=0.9 cross=last td=5.5n
meas tran d_c4 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.c4) val=0.9 cross=last td=5.5n
echo CASE k=6 A=4 B=1 C=1 to A=4 B=5 C=1
alterparam abefore=4
alterparam aafter=4
alterparam bbefore=1
alterparam bafter=5
alterparam cbefore=1
alterparam cafter=1
reset
tran 5p 12n 0 10p
meas tran d_s0 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s0) val=0.9 cross=last td=5.5n
meas tran d_s1 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s1) val=0.9 cross=last td=5.5n
meas tran d_s2 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s2) val=0.9 cross=last td=5.5n
meas tran d_s3 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s3) val=0.9 cross=last td=5.5n
meas tran d_c4 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.c4) val=0.9 cross=last td=5.5n
echo CASE k=6 A=5 B=1 C=1 to A=5 B=5 C=1
alterparam abefore=5
alterparam aafter=5
alterparam bbefore=1
alterparam bafter=5
alterparam cbefore=1
alterparam cafter=1
reset
tran 5p 12n 0 10p
meas tran d_s0 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s0) val=0.9 cross=last td=5.5n
meas tran d_s1 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s1) val=0.9 cross=last td=5.5n
meas tran d_s2 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s2) val=0.9 cross=last td=5.5n
meas tran d_s3 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s3) val=0.9 cross=last td=5.5n
meas tran d_c4 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.c4) val=0.9 cross=last td=5.5n
echo CASE k=6 A=10 B=1 C=1 to A=10 B=5 C=1
alterparam abefore=10
alterparam aafter=10
alterparam bbefore=1
alterparam bafter=5
alterparam cbefore=1
alterparam cafter=1
reset
tran 5p 12n 0 10p
meas tran d_s0 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s0) val=0.9 cross=last td=5.5n
meas tran d_s1 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s1) val=0.9 cross=last td=5.5n
meas tran d_s2 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s2) val=0.9 cross=last td=5.5n
meas tran d_s3 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s3) val=0.9 cross=last td=5.5n
meas tran d_c4 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.c4) val=0.9 cross=last td=5.5n
echo CASE k=6 A=11 B=1 C=1 to A=11 B=5 C=1
alterparam abefore=11
alterparam aafter=11
alterparam bbefore=1
alterparam bafter=5
alterparam cbefore=1
alterparam cafter=1
reset
tran 5p 12n 0 10p
meas tran d_s0 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s0) val=0.9 cross=last td=5.5n
meas tran d_s1 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s1) val=0.9 cross=last td=5.5n
meas tran d_s2 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s2) val=0.9 cross=last td=5.5n
meas tran d_s3 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s3) val=0.9 cross=last td=5.5n
meas tran d_c4 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.c4) val=0.9 cross=last td=5.5n
echo CASE k=6 A=12 B=1 C=1 to A=12 B=5 C=1
alterparam abefore=12
alterparam aafter=12
alterparam bbefore=1
alterparam bafter=5
alterparam cbefore=1
alterparam cafter=1
reset
tran 5p 12n 0 10p
meas tran d_s0 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s0) val=0.9 cross=last td=5.5n
meas tran d_s1 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s1) val=0.9 cross=last td=5.5n
meas tran d_s2 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s2) val=0.9 cross=last td=5.5n
meas tran d_s3 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s3) val=0.9 cross=last td=5.5n
meas tran d_c4 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.c4) val=0.9 cross=last td=5.5n
echo CASE k=6 A=13 B=1 C=1 to A=13 B=5 C=1
alterparam abefore=13
alterparam aafter=13
alterparam bbefore=1
alterparam bafter=5
alterparam cbefore=1
alterparam cafter=1
reset
tran 5p 12n 0 10p
meas tran d_s0 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s0) val=0.9 cross=last td=5.5n
meas tran d_s1 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s1) val=0.9 cross=last td=5.5n
meas tran d_s2 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s2) val=0.9 cross=last td=5.5n
meas tran d_s3 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s3) val=0.9 cross=last td=5.5n
meas tran d_c4 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.c4) val=0.9 cross=last td=5.5n
echo CASE k=6 A=1 B=2 C=1 to A=1 B=6 C=1
alterparam abefore=1
alterparam aafter=1
alterparam bbefore=2
alterparam bafter=6
alterparam cbefore=1
alterparam cafter=1
reset
tran 5p 12n 0 10p
meas tran d_s0 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s0) val=0.9 cross=last td=5.5n
meas tran d_s1 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s1) val=0.9 cross=last td=5.5n
meas tran d_s2 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s2) val=0.9 cross=last td=5.5n
meas tran d_s3 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s3) val=0.9 cross=last td=5.5n
meas tran d_c4 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.c4) val=0.9 cross=last td=5.5n
echo CASE k=6 A=2 B=2 C=1 to A=2 B=6 C=1
alterparam abefore=2
alterparam aafter=2
alterparam bbefore=2
alterparam bafter=6
alterparam cbefore=1
alterparam cafter=1
reset
tran 5p 12n 0 10p
meas tran d_s0 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s0) val=0.9 cross=last td=5.5n
meas tran d_s1 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s1) val=0.9 cross=last td=5.5n
meas tran d_s2 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s2) val=0.9 cross=last td=5.5n
meas tran d_s3 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s3) val=0.9 cross=last td=5.5n
meas tran d_c4 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.c4) val=0.9 cross=last td=5.5n
echo CASE k=6 A=3 B=2 C=1 to A=3 B=6 C=1
alterparam abefore=3
alterparam aafter=3
alterparam bbefore=2
alterparam bafter=6
alterparam cbefore=1
alterparam cafter=1
reset
tran 5p 12n 0 10p
meas tran d_s0 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s0) val=0.9 cross=last td=5.5n
meas tran d_s1 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s1) val=0.9 cross=last td=5.5n
meas tran d_s2 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s2) val=0.9 cross=last td=5.5n
meas tran d_s3 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s3) val=0.9 cross=last td=5.5n
meas tran d_c4 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.c4) val=0.9 cross=last td=5.5n
echo CASE k=6 A=4 B=2 C=1 to A=4 B=6 C=1
alterparam abefore=4
alterparam aafter=4
alterparam bbefore=2
alterparam bafter=6
alterparam cbefore=1
alterparam cafter=1
reset
tran 5p 12n 0 10p
meas tran d_s0 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s0) val=0.9 cross=last td=5.5n
meas tran d_s1 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s1) val=0.9 cross=last td=5.5n
meas tran d_s2 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s2) val=0.9 cross=last td=5.5n
meas tran d_s3 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s3) val=0.9 cross=last td=5.5n
meas tran d_c4 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.c4) val=0.9 cross=last td=5.5n
echo CASE k=6 A=9 B=2 C=1 to A=9 B=6 C=1
alterparam abefore=9
alterparam aafter=9
alterparam bbefore=2
alterparam bafter=6
alterparam cbefore=1
alterparam cafter=1
reset
tran 5p 12n 0 10p
meas tran d_s0 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s0) val=0.9 cross=last td=5.5n
meas tran d_s1 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s1) val=0.9 cross=last td=5.5n
meas tran d_s2 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s2) val=0.9 cross=last td=5.5n
meas tran d_s3 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s3) val=0.9 cross=last td=5.5n
meas tran d_c4 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.c4) val=0.9 cross=last td=5.5n
echo CASE k=6 A=10 B=2 C=1 to A=10 B=6 C=1
alterparam abefore=10
alterparam aafter=10
alterparam bbefore=2
alterparam bafter=6
alterparam cbefore=1
alterparam cafter=1
reset
tran 5p 12n 0 10p
meas tran d_s0 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s0) val=0.9 cross=last td=5.5n
meas tran d_s1 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s1) val=0.9 cross=last td=5.5n
meas tran d_s2 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s2) val=0.9 cross=last td=5.5n
meas tran d_s3 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s3) val=0.9 cross=last td=5.5n
meas tran d_c4 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.c4) val=0.9 cross=last td=5.5n
echo CASE k=6 A=11 B=2 C=1 to A=11 B=6 C=1
alterparam abefore=11
alterparam aafter=11
alterparam bbefore=2
alterparam bafter=6
alterparam cbefore=1
alterparam cafter=1
reset
tran 5p 12n 0 10p
meas tran d_s0 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s0) val=0.9 cross=last td=5.5n
meas tran d_s1 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s1) val=0.9 cross=last td=5.5n
meas tran d_s2 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s2) val=0.9 cross=last td=5.5n
meas tran d_s3 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s3) val=0.9 cross=last td=5.5n
meas tran d_c4 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.c4) val=0.9 cross=last td=5.5n
echo CASE k=6 A=12 B=2 C=1 to A=12 B=6 C=1
alterparam abefore=12
alterparam aafter=12
alterparam bbefore=2
alterparam bafter=6
alterparam cbefore=1
alterparam cafter=1
reset
tran 5p 12n 0 10p
meas tran d_s0 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s0) val=0.9 cross=last td=5.5n
meas tran d_s1 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s1) val=0.9 cross=last td=5.5n
meas tran d_s2 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s2) val=0.9 cross=last td=5.5n
meas tran d_s3 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s3) val=0.9 cross=last td=5.5n
meas tran d_c4 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.c4) val=0.9 cross=last td=5.5n
echo CASE k=6 A=0 B=3 C=1 to A=0 B=7 C=1
alterparam abefore=0
alterparam aafter=0
alterparam bbefore=3
alterparam bafter=7
alterparam cbefore=1
alterparam cafter=1
reset
tran 5p 12n 0 10p
meas tran d_s0 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s0) val=0.9 cross=last td=5.5n
meas tran d_s1 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s1) val=0.9 cross=last td=5.5n
meas tran d_s2 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s2) val=0.9 cross=last td=5.5n
meas tran d_s3 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s3) val=0.9 cross=last td=5.5n
meas tran d_c4 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.c4) val=0.9 cross=last td=5.5n
echo CASE k=6 A=1 B=3 C=1 to A=1 B=7 C=1
alterparam abefore=1
alterparam aafter=1
alterparam bbefore=3
alterparam bafter=7
alterparam cbefore=1
alterparam cafter=1
reset
tran 5p 12n 0 10p
meas tran d_s0 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s0) val=0.9 cross=last td=5.5n
meas tran d_s1 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s1) val=0.9 cross=last td=5.5n
meas tran d_s2 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s2) val=0.9 cross=last td=5.5n
meas tran d_s3 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s3) val=0.9 cross=last td=5.5n
meas tran d_c4 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.c4) val=0.9 cross=last td=5.5n
echo CASE k=6 A=2 B=3 C=1 to A=2 B=7 C=1
alterparam abefore=2
alterparam aafter=2
alterparam bbefore=3
alterparam bafter=7
alterparam cbefore=1
alterparam cafter=1
reset
tran 5p 12n 0 10p
meas tran d_s0 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s0) val=0.9 cross=last td=5.5n
meas tran d_s1 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s1) val=0.9 cross=last td=5.5n
meas tran d_s2 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s2) val=0.9 cross=last td=5.5n
meas tran d_s3 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s3) val=0.9 cross=last td=5.5n
meas tran d_c4 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.c4) val=0.9 cross=last td=5.5n
echo CASE k=6 A=3 B=3 C=1 to A=3 B=7 C=1
alterparam abefore=3
alterparam aafter=3
alterparam bbefore=3
alterparam bafter=7
alterparam cbefore=1
alterparam cafter=1
reset
tran 5p 12n 0 10p
meas tran d_s0 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s0) val=0.9 cross=last td=5.5n
meas tran d_s1 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s1) val=0.9 cross=last td=5.5n
meas tran d_s2 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s2) val=0.9 cross=last td=5.5n
meas tran d_s3 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s3) val=0.9 cross=last td=5.5n
meas tran d_c4 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.c4) val=0.9 cross=last td=5.5n
echo CASE k=6 A=8 B=3 C=1 to A=8 B=7 C=1
alterparam abefore=8
alterparam aafter=8
alterparam bbefore=3
alterparam bafter=7
alterparam cbefore=1
alterparam cafter=1
reset
tran 5p 12n 0 10p
meas tran d_s0 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s0) val=0.9 cross=last td=5.5n
meas tran d_s1 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s1) val=0.9 cross=last td=5.5n
meas tran d_s2 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s2) val=0.9 cross=last td=5.5n
meas tran d_s3 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s3) val=0.9 cross=last td=5.5n
meas tran d_c4 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.c4) val=0.9 cross=last td=5.5n
echo CASE k=6 A=9 B=3 C=1 to A=9 B=7 C=1
alterparam abefore=9
alterparam aafter=9
alterparam bbefore=3
alterparam bafter=7
alterparam cbefore=1
alterparam cafter=1
reset
tran 5p 12n 0 10p
meas tran d_s0 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s0) val=0.9 cross=last td=5.5n
meas tran d_s1 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s1) val=0.9 cross=last td=5.5n
meas tran d_s2 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s2) val=0.9 cross=last td=5.5n
meas tran d_s3 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s3) val=0.9 cross=last td=5.5n
meas tran d_c4 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.c4) val=0.9 cross=last td=5.5n
echo CASE k=6 A=10 B=3 C=1 to A=10 B=7 C=1
alterparam abefore=10
alterparam aafter=10
alterparam bbefore=3
alterparam bafter=7
alterparam cbefore=1
alterparam cafter=1
reset
tran 5p 12n 0 10p
meas tran d_s0 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s0) val=0.9 cross=last td=5.5n
meas tran d_s1 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s1) val=0.9 cross=last td=5.5n
meas tran d_s2 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s2) val=0.9 cross=last td=5.5n
meas tran d_s3 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s3) val=0.9 cross=last td=5.5n
meas tran d_c4 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.c4) val=0.9 cross=last td=5.5n
echo CASE k=6 A=11 B=3 C=1 to A=11 B=7 C=1
alterparam abefore=11
alterparam aafter=11
alterparam bbefore=3
alterparam bafter=7
alterparam cbefore=1
alterparam cafter=1
reset
tran 5p 12n 0 10p
meas tran d_s0 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s0) val=0.9 cross=last td=5.5n
meas tran d_s1 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s1) val=0.9 cross=last td=5.5n
meas tran d_s2 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s2) val=0.9 cross=last td=5.5n
meas tran d_s3 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s3) val=0.9 cross=last td=5.5n
meas tran d_c4 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.c4) val=0.9 cross=last td=5.5n
echo CASE k=6 A=3 B=4 C=1 to A=3 B=0 C=1
alterparam abefore=3
alterparam aafter=3
alterparam bbefore=4
alterparam bafter=0
alterparam cbefore=1
alterparam cafter=1
reset
tran 5p 12n 0 10p
meas tran d_s0 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s0) val=0.9 cross=last td=5.5n
meas tran d_s1 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s1) val=0.9 cross=last td=5.5n
meas tran d_s2 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s2) val=0.9 cross=last td=5.5n
meas tran d_s3 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s3) val=0.9 cross=last td=5.5n
meas tran d_c4 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.c4) val=0.9 cross=last td=5.5n
echo CASE k=6 A=4 B=4 C=1 to A=4 B=0 C=1
alterparam abefore=4
alterparam aafter=4
alterparam bbefore=4
alterparam bafter=0
alterparam cbefore=1
alterparam cafter=1
reset
tran 5p 12n 0 10p
meas tran d_s0 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s0) val=0.9 cross=last td=5.5n
meas tran d_s1 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s1) val=0.9 cross=last td=5.5n
meas tran d_s2 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s2) val=0.9 cross=last td=5.5n
meas tran d_s3 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s3) val=0.9 cross=last td=5.5n
meas tran d_c4 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.c4) val=0.9 cross=last td=5.5n
echo CASE k=6 A=5 B=4 C=1 to A=5 B=0 C=1
alterparam abefore=5
alterparam aafter=5
alterparam bbefore=4
alterparam bafter=0
alterparam cbefore=1
alterparam cafter=1
reset
tran 5p 12n 0 10p
meas tran d_s0 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s0) val=0.9 cross=last td=5.5n
meas tran d_s1 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s1) val=0.9 cross=last td=5.5n
meas tran d_s2 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s2) val=0.9 cross=last td=5.5n
meas tran d_s3 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s3) val=0.9 cross=last td=5.5n
meas tran d_c4 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.c4) val=0.9 cross=last td=5.5n
echo CASE k=6 A=6 B=4 C=1 to A=6 B=0 C=1
alterparam abefore=6
alterparam aafter=6
alterparam bbefore=4
alterparam bafter=0
alterparam cbefore=1
alterparam cafter=1
reset
tran 5p 12n 0 10p
meas tran d_s0 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s0) val=0.9 cross=last td=5.5n
meas tran d_s1 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s1) val=0.9 cross=last td=5.5n
meas tran d_s2 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s2) val=0.9 cross=last td=5.5n
meas tran d_s3 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s3) val=0.9 cross=last td=5.5n
meas tran d_c4 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.c4) val=0.9 cross=last td=5.5n
echo CASE k=6 A=11 B=4 C=1 to A=11 B=0 C=1
alterparam abefore=11
alterparam aafter=11
alterparam bbefore=4
alterparam bafter=0
alterparam cbefore=1
alterparam cafter=1
reset
tran 5p 12n 0 10p
meas tran d_s0 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s0) val=0.9 cross=last td=5.5n
meas tran d_s1 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s1) val=0.9 cross=last td=5.5n
meas tran d_s2 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s2) val=0.9 cross=last td=5.5n
meas tran d_s3 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s3) val=0.9 cross=last td=5.5n
meas tran d_c4 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.c4) val=0.9 cross=last td=5.5n
echo CASE k=6 A=12 B=4 C=1 to A=12 B=0 C=1
alterparam abefore=12
alterparam aafter=12
alterparam bbefore=4
alterparam bafter=0
alterparam cbefore=1
alterparam cafter=1
reset
tran 5p 12n 0 10p
meas tran d_s0 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s0) val=0.9 cross=last td=5.5n
meas tran d_s1 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s1) val=0.9 cross=last td=5.5n
meas tran d_s2 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s2) val=0.9 cross=last td=5.5n
meas tran d_s3 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s3) val=0.9 cross=last td=5.5n
meas tran d_c4 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.c4) val=0.9 cross=last td=5.5n
echo CASE k=6 A=13 B=4 C=1 to A=13 B=0 C=1
alterparam abefore=13
alterparam aafter=13
alterparam bbefore=4
alterparam bafter=0
alterparam cbefore=1
alterparam cafter=1
reset
tran 5p 12n 0 10p
meas tran d_s0 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s0) val=0.9 cross=last td=5.5n
meas tran d_s1 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s1) val=0.9 cross=last td=5.5n
meas tran d_s2 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s2) val=0.9 cross=last td=5.5n
meas tran d_s3 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s3) val=0.9 cross=last td=5.5n
meas tran d_c4 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.c4) val=0.9 cross=last td=5.5n
echo CASE k=6 A=14 B=4 C=1 to A=14 B=0 C=1
alterparam abefore=14
alterparam aafter=14
alterparam bbefore=4
alterparam bafter=0
alterparam cbefore=1
alterparam cafter=1
reset
tran 5p 12n 0 10p
meas tran d_s0 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s0) val=0.9 cross=last td=5.5n
meas tran d_s1 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s1) val=0.9 cross=last td=5.5n
meas tran d_s2 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s2) val=0.9 cross=last td=5.5n
meas tran d_s3 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s3) val=0.9 cross=last td=5.5n
meas tran d_c4 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.c4) val=0.9 cross=last td=5.5n
echo CASE k=6 A=2 B=5 C=1 to A=2 B=1 C=1
alterparam abefore=2
alterparam aafter=2
alterparam bbefore=5
alterparam bafter=1
alterparam cbefore=1
alterparam cafter=1
reset
tran 5p 12n 0 10p
meas tran d_s0 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s0) val=0.9 cross=last td=5.5n
meas tran d_s1 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s1) val=0.9 cross=last td=5.5n
meas tran d_s2 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s2) val=0.9 cross=last td=5.5n
meas tran d_s3 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s3) val=0.9 cross=last td=5.5n
meas tran d_c4 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.c4) val=0.9 cross=last td=5.5n
echo CASE k=6 A=3 B=5 C=1 to A=3 B=1 C=1
alterparam abefore=3
alterparam aafter=3
alterparam bbefore=5
alterparam bafter=1
alterparam cbefore=1
alterparam cafter=1
reset
tran 5p 12n 0 10p
meas tran d_s0 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s0) val=0.9 cross=last td=5.5n
meas tran d_s1 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s1) val=0.9 cross=last td=5.5n
meas tran d_s2 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s2) val=0.9 cross=last td=5.5n
meas tran d_s3 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s3) val=0.9 cross=last td=5.5n
meas tran d_c4 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.c4) val=0.9 cross=last td=5.5n
echo CASE k=6 A=4 B=5 C=1 to A=4 B=1 C=1
alterparam abefore=4
alterparam aafter=4
alterparam bbefore=5
alterparam bafter=1
alterparam cbefore=1
alterparam cafter=1
reset
tran 5p 12n 0 10p
meas tran d_s0 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s0) val=0.9 cross=last td=5.5n
meas tran d_s1 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s1) val=0.9 cross=last td=5.5n
meas tran d_s2 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s2) val=0.9 cross=last td=5.5n
meas tran d_s3 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s3) val=0.9 cross=last td=5.5n
meas tran d_c4 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.c4) val=0.9 cross=last td=5.5n
echo CASE k=6 A=5 B=5 C=1 to A=5 B=1 C=1
alterparam abefore=5
alterparam aafter=5
alterparam bbefore=5
alterparam bafter=1
alterparam cbefore=1
alterparam cafter=1
reset
tran 5p 12n 0 10p
meas tran d_s0 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s0) val=0.9 cross=last td=5.5n
meas tran d_s1 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s1) val=0.9 cross=last td=5.5n
meas tran d_s2 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s2) val=0.9 cross=last td=5.5n
meas tran d_s3 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s3) val=0.9 cross=last td=5.5n
meas tran d_c4 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.c4) val=0.9 cross=last td=5.5n
echo CASE k=6 A=10 B=5 C=1 to A=10 B=1 C=1
alterparam abefore=10
alterparam aafter=10
alterparam bbefore=5
alterparam bafter=1
alterparam cbefore=1
alterparam cafter=1
reset
tran 5p 12n 0 10p
meas tran d_s0 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s0) val=0.9 cross=last td=5.5n
meas tran d_s1 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s1) val=0.9 cross=last td=5.5n
meas tran d_s2 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s2) val=0.9 cross=last td=5.5n
meas tran d_s3 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s3) val=0.9 cross=last td=5.5n
meas tran d_c4 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.c4) val=0.9 cross=last td=5.5n
echo CASE k=6 A=11 B=5 C=1 to A=11 B=1 C=1
alterparam abefore=11
alterparam aafter=11
alterparam bbefore=5
alterparam bafter=1
alterparam cbefore=1
alterparam cafter=1
reset
tran 5p 12n 0 10p
meas tran d_s0 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s0) val=0.9 cross=last td=5.5n
meas tran d_s1 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s1) val=0.9 cross=last td=5.5n
meas tran d_s2 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s2) val=0.9 cross=last td=5.5n
meas tran d_s3 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s3) val=0.9 cross=last td=5.5n
meas tran d_c4 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.c4) val=0.9 cross=last td=5.5n
echo CASE k=6 A=12 B=5 C=1 to A=12 B=1 C=1
alterparam abefore=12
alterparam aafter=12
alterparam bbefore=5
alterparam bafter=1
alterparam cbefore=1
alterparam cafter=1
reset
tran 5p 12n 0 10p
meas tran d_s0 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s0) val=0.9 cross=last td=5.5n
meas tran d_s1 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s1) val=0.9 cross=last td=5.5n
meas tran d_s2 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s2) val=0.9 cross=last td=5.5n
meas tran d_s3 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s3) val=0.9 cross=last td=5.5n
meas tran d_c4 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.c4) val=0.9 cross=last td=5.5n
echo CASE k=6 A=13 B=5 C=1 to A=13 B=1 C=1
alterparam abefore=13
alterparam aafter=13
alterparam bbefore=5
alterparam bafter=1
alterparam cbefore=1
alterparam cafter=1
reset
tran 5p 12n 0 10p
meas tran d_s0 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s0) val=0.9 cross=last td=5.5n
meas tran d_s1 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s1) val=0.9 cross=last td=5.5n
meas tran d_s2 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s2) val=0.9 cross=last td=5.5n
meas tran d_s3 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s3) val=0.9 cross=last td=5.5n
meas tran d_c4 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.c4) val=0.9 cross=last td=5.5n
echo CASE k=6 A=1 B=6 C=1 to A=1 B=2 C=1
alterparam abefore=1
alterparam aafter=1
alterparam bbefore=6
alterparam bafter=2
alterparam cbefore=1
alterparam cafter=1
reset
tran 5p 12n 0 10p
meas tran d_s0 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s0) val=0.9 cross=last td=5.5n
meas tran d_s1 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s1) val=0.9 cross=last td=5.5n
meas tran d_s2 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s2) val=0.9 cross=last td=5.5n
meas tran d_s3 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s3) val=0.9 cross=last td=5.5n
meas tran d_c4 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.c4) val=0.9 cross=last td=5.5n
echo CASE k=6 A=2 B=6 C=1 to A=2 B=2 C=1
alterparam abefore=2
alterparam aafter=2
alterparam bbefore=6
alterparam bafter=2
alterparam cbefore=1
alterparam cafter=1
reset
tran 5p 12n 0 10p
meas tran d_s0 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s0) val=0.9 cross=last td=5.5n
meas tran d_s1 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s1) val=0.9 cross=last td=5.5n
meas tran d_s2 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s2) val=0.9 cross=last td=5.5n
meas tran d_s3 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s3) val=0.9 cross=last td=5.5n
meas tran d_c4 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.c4) val=0.9 cross=last td=5.5n
echo CASE k=6 A=3 B=6 C=1 to A=3 B=2 C=1
alterparam abefore=3
alterparam aafter=3
alterparam bbefore=6
alterparam bafter=2
alterparam cbefore=1
alterparam cafter=1
reset
tran 5p 12n 0 10p
meas tran d_s0 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s0) val=0.9 cross=last td=5.5n
meas tran d_s1 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s1) val=0.9 cross=last td=5.5n
meas tran d_s2 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s2) val=0.9 cross=last td=5.5n
meas tran d_s3 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s3) val=0.9 cross=last td=5.5n
meas tran d_c4 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.c4) val=0.9 cross=last td=5.5n
echo CASE k=6 A=4 B=6 C=1 to A=4 B=2 C=1
alterparam abefore=4
alterparam aafter=4
alterparam bbefore=6
alterparam bafter=2
alterparam cbefore=1
alterparam cafter=1
reset
tran 5p 12n 0 10p
meas tran d_s0 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s0) val=0.9 cross=last td=5.5n
meas tran d_s1 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s1) val=0.9 cross=last td=5.5n
meas tran d_s2 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s2) val=0.9 cross=last td=5.5n
meas tran d_s3 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s3) val=0.9 cross=last td=5.5n
meas tran d_c4 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.c4) val=0.9 cross=last td=5.5n
echo CASE k=6 A=9 B=6 C=1 to A=9 B=2 C=1
alterparam abefore=9
alterparam aafter=9
alterparam bbefore=6
alterparam bafter=2
alterparam cbefore=1
alterparam cafter=1
reset
tran 5p 12n 0 10p
meas tran d_s0 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s0) val=0.9 cross=last td=5.5n
meas tran d_s1 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s1) val=0.9 cross=last td=5.5n
meas tran d_s2 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s2) val=0.9 cross=last td=5.5n
meas tran d_s3 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s3) val=0.9 cross=last td=5.5n
meas tran d_c4 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.c4) val=0.9 cross=last td=5.5n
echo CASE k=6 A=10 B=6 C=1 to A=10 B=2 C=1
alterparam abefore=10
alterparam aafter=10
alterparam bbefore=6
alterparam bafter=2
alterparam cbefore=1
alterparam cafter=1
reset
tran 5p 12n 0 10p
meas tran d_s0 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s0) val=0.9 cross=last td=5.5n
meas tran d_s1 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s1) val=0.9 cross=last td=5.5n
meas tran d_s2 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s2) val=0.9 cross=last td=5.5n
meas tran d_s3 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s3) val=0.9 cross=last td=5.5n
meas tran d_c4 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.c4) val=0.9 cross=last td=5.5n
echo CASE k=6 A=11 B=6 C=1 to A=11 B=2 C=1
alterparam abefore=11
alterparam aafter=11
alterparam bbefore=6
alterparam bafter=2
alterparam cbefore=1
alterparam cafter=1
reset
tran 5p 12n 0 10p
meas tran d_s0 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s0) val=0.9 cross=last td=5.5n
meas tran d_s1 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s1) val=0.9 cross=last td=5.5n
meas tran d_s2 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s2) val=0.9 cross=last td=5.5n
meas tran d_s3 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s3) val=0.9 cross=last td=5.5n
meas tran d_c4 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.c4) val=0.9 cross=last td=5.5n
echo CASE k=6 A=12 B=6 C=1 to A=12 B=2 C=1
alterparam abefore=12
alterparam aafter=12
alterparam bbefore=6
alterparam bafter=2
alterparam cbefore=1
alterparam cafter=1
reset
tran 5p 12n 0 10p
meas tran d_s0 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s0) val=0.9 cross=last td=5.5n
meas tran d_s1 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s1) val=0.9 cross=last td=5.5n
meas tran d_s2 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s2) val=0.9 cross=last td=5.5n
meas tran d_s3 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s3) val=0.9 cross=last td=5.5n
meas tran d_c4 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.c4) val=0.9 cross=last td=5.5n
echo CASE k=6 A=0 B=7 C=1 to A=0 B=3 C=1
alterparam abefore=0
alterparam aafter=0
alterparam bbefore=7
alterparam bafter=3
alterparam cbefore=1
alterparam cafter=1
reset
tran 5p 12n 0 10p
meas tran d_s0 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s0) val=0.9 cross=last td=5.5n
meas tran d_s1 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s1) val=0.9 cross=last td=5.5n
meas tran d_s2 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s2) val=0.9 cross=last td=5.5n
meas tran d_s3 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s3) val=0.9 cross=last td=5.5n
meas tran d_c4 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.c4) val=0.9 cross=last td=5.5n
echo CASE k=6 A=1 B=7 C=1 to A=1 B=3 C=1
alterparam abefore=1
alterparam aafter=1
alterparam bbefore=7
alterparam bafter=3
alterparam cbefore=1
alterparam cafter=1
reset
tran 5p 12n 0 10p
meas tran d_s0 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s0) val=0.9 cross=last td=5.5n
meas tran d_s1 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s1) val=0.9 cross=last td=5.5n
meas tran d_s2 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s2) val=0.9 cross=last td=5.5n
meas tran d_s3 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s3) val=0.9 cross=last td=5.5n
meas tran d_c4 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.c4) val=0.9 cross=last td=5.5n
echo CASE k=6 A=2 B=7 C=1 to A=2 B=3 C=1
alterparam abefore=2
alterparam aafter=2
alterparam bbefore=7
alterparam bafter=3
alterparam cbefore=1
alterparam cafter=1
reset
tran 5p 12n 0 10p
meas tran d_s0 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s0) val=0.9 cross=last td=5.5n
meas tran d_s1 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s1) val=0.9 cross=last td=5.5n
meas tran d_s2 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s2) val=0.9 cross=last td=5.5n
meas tran d_s3 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s3) val=0.9 cross=last td=5.5n
meas tran d_c4 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.c4) val=0.9 cross=last td=5.5n
echo CASE k=6 A=3 B=7 C=1 to A=3 B=3 C=1
alterparam abefore=3
alterparam aafter=3
alterparam bbefore=7
alterparam bafter=3
alterparam cbefore=1
alterparam cafter=1
reset
tran 5p 12n 0 10p
meas tran d_s0 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s0) val=0.9 cross=last td=5.5n
meas tran d_s1 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s1) val=0.9 cross=last td=5.5n
meas tran d_s2 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s2) val=0.9 cross=last td=5.5n
meas tran d_s3 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s3) val=0.9 cross=last td=5.5n
meas tran d_c4 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.c4) val=0.9 cross=last td=5.5n
echo CASE k=6 A=8 B=7 C=1 to A=8 B=3 C=1
alterparam abefore=8
alterparam aafter=8
alterparam bbefore=7
alterparam bafter=3
alterparam cbefore=1
alterparam cafter=1
reset
tran 5p 12n 0 10p
meas tran d_s0 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s0) val=0.9 cross=last td=5.5n
meas tran d_s1 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s1) val=0.9 cross=last td=5.5n
meas tran d_s2 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s2) val=0.9 cross=last td=5.5n
meas tran d_s3 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s3) val=0.9 cross=last td=5.5n
meas tran d_c4 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.c4) val=0.9 cross=last td=5.5n
echo CASE k=6 A=9 B=7 C=1 to A=9 B=3 C=1
alterparam abefore=9
alterparam aafter=9
alterparam bbefore=7
alterparam bafter=3
alterparam cbefore=1
alterparam cafter=1
reset
tran 5p 12n 0 10p
meas tran d_s0 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s0) val=0.9 cross=last td=5.5n
meas tran d_s1 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s1) val=0.9 cross=last td=5.5n
meas tran d_s2 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s2) val=0.9 cross=last td=5.5n
meas tran d_s3 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s3) val=0.9 cross=last td=5.5n
meas tran d_c4 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.c4) val=0.9 cross=last td=5.5n
echo CASE k=6 A=10 B=7 C=1 to A=10 B=3 C=1
alterparam abefore=10
alterparam aafter=10
alterparam bbefore=7
alterparam bafter=3
alterparam cbefore=1
alterparam cafter=1
reset
tran 5p 12n 0 10p
meas tran d_s0 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s0) val=0.9 cross=last td=5.5n
meas tran d_s1 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s1) val=0.9 cross=last td=5.5n
meas tran d_s2 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s2) val=0.9 cross=last td=5.5n
meas tran d_s3 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s3) val=0.9 cross=last td=5.5n
meas tran d_c4 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.c4) val=0.9 cross=last td=5.5n
echo CASE k=6 A=11 B=7 C=1 to A=11 B=3 C=1
alterparam abefore=11
alterparam aafter=11
alterparam bbefore=7
alterparam bafter=3
alterparam cbefore=1
alterparam cafter=1
reset
tran 5p 12n 0 10p
meas tran d_s0 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s0) val=0.9 cross=last td=5.5n
meas tran d_s1 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s1) val=0.9 cross=last td=5.5n
meas tran d_s2 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s2) val=0.9 cross=last td=5.5n
meas tran d_s3 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s3) val=0.9 cross=last td=5.5n
meas tran d_c4 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.c4) val=0.9 cross=last td=5.5n
echo CASE k=6 A=3 B=8 C=1 to A=3 B=12 C=1
alterparam abefore=3
alterparam aafter=3
alterparam bbefore=8
alterparam bafter=12
alterparam cbefore=1
alterparam cafter=1
reset
tran 5p 12n 0 10p
meas tran d_s0 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s0) val=0.9 cross=last td=5.5n
meas tran d_s1 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s1) val=0.9 cross=last td=5.5n
meas tran d_s2 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s2) val=0.9 cross=last td=5.5n
meas tran d_s3 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s3) val=0.9 cross=last td=5.5n
meas tran d_c4 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.c4) val=0.9 cross=last td=5.5n
echo CASE k=6 A=4 B=8 C=1 to A=4 B=12 C=1
alterparam abefore=4
alterparam aafter=4
alterparam bbefore=8
alterparam bafter=12
alterparam cbefore=1
alterparam cafter=1
reset
tran 5p 12n 0 10p
meas tran d_s0 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s0) val=0.9 cross=last td=5.5n
meas tran d_s1 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s1) val=0.9 cross=last td=5.5n
meas tran d_s2 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s2) val=0.9 cross=last td=5.5n
meas tran d_s3 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s3) val=0.9 cross=last td=5.5n
meas tran d_c4 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.c4) val=0.9 cross=last td=5.5n
echo CASE k=6 A=5 B=8 C=1 to A=5 B=12 C=1
alterparam abefore=5
alterparam aafter=5
alterparam bbefore=8
alterparam bafter=12
alterparam cbefore=1
alterparam cafter=1
reset
tran 5p 12n 0 10p
meas tran d_s0 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s0) val=0.9 cross=last td=5.5n
meas tran d_s1 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s1) val=0.9 cross=last td=5.5n
meas tran d_s2 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s2) val=0.9 cross=last td=5.5n
meas tran d_s3 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s3) val=0.9 cross=last td=5.5n
meas tran d_c4 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.c4) val=0.9 cross=last td=5.5n
echo CASE k=6 A=6 B=8 C=1 to A=6 B=12 C=1
alterparam abefore=6
alterparam aafter=6
alterparam bbefore=8
alterparam bafter=12
alterparam cbefore=1
alterparam cafter=1
reset
tran 5p 12n 0 10p
meas tran d_s0 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s0) val=0.9 cross=last td=5.5n
meas tran d_s1 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s1) val=0.9 cross=last td=5.5n
meas tran d_s2 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s2) val=0.9 cross=last td=5.5n
meas tran d_s3 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s3) val=0.9 cross=last td=5.5n
meas tran d_c4 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.c4) val=0.9 cross=last td=5.5n
echo CASE k=6 A=11 B=8 C=1 to A=11 B=12 C=1
alterparam abefore=11
alterparam aafter=11
alterparam bbefore=8
alterparam bafter=12
alterparam cbefore=1
alterparam cafter=1
reset
tran 5p 12n 0 10p
meas tran d_s0 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s0) val=0.9 cross=last td=5.5n
meas tran d_s1 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s1) val=0.9 cross=last td=5.5n
meas tran d_s2 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s2) val=0.9 cross=last td=5.5n
meas tran d_s3 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s3) val=0.9 cross=last td=5.5n
meas tran d_c4 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.c4) val=0.9 cross=last td=5.5n
echo CASE k=6 A=12 B=8 C=1 to A=12 B=12 C=1
alterparam abefore=12
alterparam aafter=12
alterparam bbefore=8
alterparam bafter=12
alterparam cbefore=1
alterparam cafter=1
reset
tran 5p 12n 0 10p
meas tran d_s0 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s0) val=0.9 cross=last td=5.5n
meas tran d_s1 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s1) val=0.9 cross=last td=5.5n
meas tran d_s2 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s2) val=0.9 cross=last td=5.5n
meas tran d_s3 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s3) val=0.9 cross=last td=5.5n
meas tran d_c4 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.c4) val=0.9 cross=last td=5.5n
echo CASE k=6 A=13 B=8 C=1 to A=13 B=12 C=1
alterparam abefore=13
alterparam aafter=13
alterparam bbefore=8
alterparam bafter=12
alterparam cbefore=1
alterparam cafter=1
reset
tran 5p 12n 0 10p
meas tran d_s0 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s0) val=0.9 cross=last td=5.5n
meas tran d_s1 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s1) val=0.9 cross=last td=5.5n
meas tran d_s2 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s2) val=0.9 cross=last td=5.5n
meas tran d_s3 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s3) val=0.9 cross=last td=5.5n
meas tran d_c4 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.c4) val=0.9 cross=last td=5.5n
echo CASE k=6 A=14 B=8 C=1 to A=14 B=12 C=1
alterparam abefore=14
alterparam aafter=14
alterparam bbefore=8
alterparam bafter=12
alterparam cbefore=1
alterparam cafter=1
reset
tran 5p 12n 0 10p
meas tran d_s0 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s0) val=0.9 cross=last td=5.5n
meas tran d_s1 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s1) val=0.9 cross=last td=5.5n
meas tran d_s2 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s2) val=0.9 cross=last td=5.5n
meas tran d_s3 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s3) val=0.9 cross=last td=5.5n
meas tran d_c4 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.c4) val=0.9 cross=last td=5.5n
echo CASE k=6 A=2 B=9 C=1 to A=2 B=13 C=1
alterparam abefore=2
alterparam aafter=2
alterparam bbefore=9
alterparam bafter=13
alterparam cbefore=1
alterparam cafter=1
reset
tran 5p 12n 0 10p
meas tran d_s0 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s0) val=0.9 cross=last td=5.5n
meas tran d_s1 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s1) val=0.9 cross=last td=5.5n
meas tran d_s2 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s2) val=0.9 cross=last td=5.5n
meas tran d_s3 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s3) val=0.9 cross=last td=5.5n
meas tran d_c4 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.c4) val=0.9 cross=last td=5.5n
echo CASE k=6 A=3 B=9 C=1 to A=3 B=13 C=1
alterparam abefore=3
alterparam aafter=3
alterparam bbefore=9
alterparam bafter=13
alterparam cbefore=1
alterparam cafter=1
reset
tran 5p 12n 0 10p
meas tran d_s0 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s0) val=0.9 cross=last td=5.5n
meas tran d_s1 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s1) val=0.9 cross=last td=5.5n
meas tran d_s2 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s2) val=0.9 cross=last td=5.5n
meas tran d_s3 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s3) val=0.9 cross=last td=5.5n
meas tran d_c4 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.c4) val=0.9 cross=last td=5.5n
echo CASE k=6 A=4 B=9 C=1 to A=4 B=13 C=1
alterparam abefore=4
alterparam aafter=4
alterparam bbefore=9
alterparam bafter=13
alterparam cbefore=1
alterparam cafter=1
reset
tran 5p 12n 0 10p
meas tran d_s0 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s0) val=0.9 cross=last td=5.5n
meas tran d_s1 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s1) val=0.9 cross=last td=5.5n
meas tran d_s2 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s2) val=0.9 cross=last td=5.5n
meas tran d_s3 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s3) val=0.9 cross=last td=5.5n
meas tran d_c4 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.c4) val=0.9 cross=last td=5.5n
echo CASE k=6 A=5 B=9 C=1 to A=5 B=13 C=1
alterparam abefore=5
alterparam aafter=5
alterparam bbefore=9
alterparam bafter=13
alterparam cbefore=1
alterparam cafter=1
reset
tran 5p 12n 0 10p
meas tran d_s0 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s0) val=0.9 cross=last td=5.5n
meas tran d_s1 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s1) val=0.9 cross=last td=5.5n
meas tran d_s2 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s2) val=0.9 cross=last td=5.5n
meas tran d_s3 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s3) val=0.9 cross=last td=5.5n
meas tran d_c4 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.c4) val=0.9 cross=last td=5.5n
echo CASE k=6 A=10 B=9 C=1 to A=10 B=13 C=1
alterparam abefore=10
alterparam aafter=10
alterparam bbefore=9
alterparam bafter=13
alterparam cbefore=1
alterparam cafter=1
reset
tran 5p 12n 0 10p
meas tran d_s0 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s0) val=0.9 cross=last td=5.5n
meas tran d_s1 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s1) val=0.9 cross=last td=5.5n
meas tran d_s2 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s2) val=0.9 cross=last td=5.5n
meas tran d_s3 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s3) val=0.9 cross=last td=5.5n
meas tran d_c4 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.c4) val=0.9 cross=last td=5.5n
echo CASE k=6 A=11 B=9 C=1 to A=11 B=13 C=1
alterparam abefore=11
alterparam aafter=11
alterparam bbefore=9
alterparam bafter=13
alterparam cbefore=1
alterparam cafter=1
reset
tran 5p 12n 0 10p
meas tran d_s0 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s0) val=0.9 cross=last td=5.5n
meas tran d_s1 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s1) val=0.9 cross=last td=5.5n
meas tran d_s2 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s2) val=0.9 cross=last td=5.5n
meas tran d_s3 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s3) val=0.9 cross=last td=5.5n
meas tran d_c4 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.c4) val=0.9 cross=last td=5.5n
echo CASE k=6 A=12 B=9 C=1 to A=12 B=13 C=1
alterparam abefore=12
alterparam aafter=12
alterparam bbefore=9
alterparam bafter=13
alterparam cbefore=1
alterparam cafter=1
reset
tran 5p 12n 0 10p
meas tran d_s0 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s0) val=0.9 cross=last td=5.5n
meas tran d_s1 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s1) val=0.9 cross=last td=5.5n
meas tran d_s2 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s2) val=0.9 cross=last td=5.5n
meas tran d_s3 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s3) val=0.9 cross=last td=5.5n
meas tran d_c4 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.c4) val=0.9 cross=last td=5.5n
echo CASE k=6 A=13 B=9 C=1 to A=13 B=13 C=1
alterparam abefore=13
alterparam aafter=13
alterparam bbefore=9
alterparam bafter=13
alterparam cbefore=1
alterparam cafter=1
reset
tran 5p 12n 0 10p
meas tran d_s0 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s0) val=0.9 cross=last td=5.5n
meas tran d_s1 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s1) val=0.9 cross=last td=5.5n
meas tran d_s2 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s2) val=0.9 cross=last td=5.5n
meas tran d_s3 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s3) val=0.9 cross=last td=5.5n
meas tran d_c4 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.c4) val=0.9 cross=last td=5.5n
echo CASE k=6 A=1 B=10 C=1 to A=1 B=14 C=1
alterparam abefore=1
alterparam aafter=1
alterparam bbefore=10
alterparam bafter=14
alterparam cbefore=1
alterparam cafter=1
reset
tran 5p 12n 0 10p
meas tran d_s0 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s0) val=0.9 cross=last td=5.5n
meas tran d_s1 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s1) val=0.9 cross=last td=5.5n
meas tran d_s2 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s2) val=0.9 cross=last td=5.5n
meas tran d_s3 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s3) val=0.9 cross=last td=5.5n
meas tran d_c4 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.c4) val=0.9 cross=last td=5.5n
echo CASE k=6 A=2 B=10 C=1 to A=2 B=14 C=1
alterparam abefore=2
alterparam aafter=2
alterparam bbefore=10
alterparam bafter=14
alterparam cbefore=1
alterparam cafter=1
reset
tran 5p 12n 0 10p
meas tran d_s0 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s0) val=0.9 cross=last td=5.5n
meas tran d_s1 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s1) val=0.9 cross=last td=5.5n
meas tran d_s2 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s2) val=0.9 cross=last td=5.5n
meas tran d_s3 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s3) val=0.9 cross=last td=5.5n
meas tran d_c4 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.c4) val=0.9 cross=last td=5.5n
echo CASE k=6 A=3 B=10 C=1 to A=3 B=14 C=1
alterparam abefore=3
alterparam aafter=3
alterparam bbefore=10
alterparam bafter=14
alterparam cbefore=1
alterparam cafter=1
reset
tran 5p 12n 0 10p
meas tran d_s0 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s0) val=0.9 cross=last td=5.5n
meas tran d_s1 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s1) val=0.9 cross=last td=5.5n
meas tran d_s2 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s2) val=0.9 cross=last td=5.5n
meas tran d_s3 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s3) val=0.9 cross=last td=5.5n
meas tran d_c4 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.c4) val=0.9 cross=last td=5.5n
echo CASE k=6 A=4 B=10 C=1 to A=4 B=14 C=1
alterparam abefore=4
alterparam aafter=4
alterparam bbefore=10
alterparam bafter=14
alterparam cbefore=1
alterparam cafter=1
reset
tran 5p 12n 0 10p
meas tran d_s0 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s0) val=0.9 cross=last td=5.5n
meas tran d_s1 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s1) val=0.9 cross=last td=5.5n
meas tran d_s2 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s2) val=0.9 cross=last td=5.5n
meas tran d_s3 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s3) val=0.9 cross=last td=5.5n
meas tran d_c4 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.c4) val=0.9 cross=last td=5.5n
echo CASE k=6 A=9 B=10 C=1 to A=9 B=14 C=1
alterparam abefore=9
alterparam aafter=9
alterparam bbefore=10
alterparam bafter=14
alterparam cbefore=1
alterparam cafter=1
reset
tran 5p 12n 0 10p
meas tran d_s0 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s0) val=0.9 cross=last td=5.5n
meas tran d_s1 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s1) val=0.9 cross=last td=5.5n
meas tran d_s2 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s2) val=0.9 cross=last td=5.5n
meas tran d_s3 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s3) val=0.9 cross=last td=5.5n
meas tran d_c4 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.c4) val=0.9 cross=last td=5.5n
echo CASE k=6 A=10 B=10 C=1 to A=10 B=14 C=1
alterparam abefore=10
alterparam aafter=10
alterparam bbefore=10
alterparam bafter=14
alterparam cbefore=1
alterparam cafter=1
reset
tran 5p 12n 0 10p
meas tran d_s0 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s0) val=0.9 cross=last td=5.5n
meas tran d_s1 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s1) val=0.9 cross=last td=5.5n
meas tran d_s2 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s2) val=0.9 cross=last td=5.5n
meas tran d_s3 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s3) val=0.9 cross=last td=5.5n
meas tran d_c4 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.c4) val=0.9 cross=last td=5.5n
echo CASE k=6 A=11 B=10 C=1 to A=11 B=14 C=1
alterparam abefore=11
alterparam aafter=11
alterparam bbefore=10
alterparam bafter=14
alterparam cbefore=1
alterparam cafter=1
reset
tran 5p 12n 0 10p
meas tran d_s0 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s0) val=0.9 cross=last td=5.5n
meas tran d_s1 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s1) val=0.9 cross=last td=5.5n
meas tran d_s2 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s2) val=0.9 cross=last td=5.5n
meas tran d_s3 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s3) val=0.9 cross=last td=5.5n
meas tran d_c4 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.c4) val=0.9 cross=last td=5.5n
echo CASE k=6 A=12 B=10 C=1 to A=12 B=14 C=1
alterparam abefore=12
alterparam aafter=12
alterparam bbefore=10
alterparam bafter=14
alterparam cbefore=1
alterparam cafter=1
reset
tran 5p 12n 0 10p
meas tran d_s0 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s0) val=0.9 cross=last td=5.5n
meas tran d_s1 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s1) val=0.9 cross=last td=5.5n
meas tran d_s2 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s2) val=0.9 cross=last td=5.5n
meas tran d_s3 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s3) val=0.9 cross=last td=5.5n
meas tran d_c4 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.c4) val=0.9 cross=last td=5.5n
echo CASE k=6 A=0 B=11 C=1 to A=0 B=15 C=1
alterparam abefore=0
alterparam aafter=0
alterparam bbefore=11
alterparam bafter=15
alterparam cbefore=1
alterparam cafter=1
reset
tran 5p 12n 0 10p
meas tran d_s0 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s0) val=0.9 cross=last td=5.5n
meas tran d_s1 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s1) val=0.9 cross=last td=5.5n
meas tran d_s2 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s2) val=0.9 cross=last td=5.5n
meas tran d_s3 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s3) val=0.9 cross=last td=5.5n
meas tran d_c4 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.c4) val=0.9 cross=last td=5.5n
echo CASE k=6 A=1 B=11 C=1 to A=1 B=15 C=1
alterparam abefore=1
alterparam aafter=1
alterparam bbefore=11
alterparam bafter=15
alterparam cbefore=1
alterparam cafter=1
reset
tran 5p 12n 0 10p
meas tran d_s0 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s0) val=0.9 cross=last td=5.5n
meas tran d_s1 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s1) val=0.9 cross=last td=5.5n
meas tran d_s2 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s2) val=0.9 cross=last td=5.5n
meas tran d_s3 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s3) val=0.9 cross=last td=5.5n
meas tran d_c4 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.c4) val=0.9 cross=last td=5.5n
echo CASE k=6 A=2 B=11 C=1 to A=2 B=15 C=1
alterparam abefore=2
alterparam aafter=2
alterparam bbefore=11
alterparam bafter=15
alterparam cbefore=1
alterparam cafter=1
reset
tran 5p 12n 0 10p
meas tran d_s0 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s0) val=0.9 cross=last td=5.5n
meas tran d_s1 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s1) val=0.9 cross=last td=5.5n
meas tran d_s2 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s2) val=0.9 cross=last td=5.5n
meas tran d_s3 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s3) val=0.9 cross=last td=5.5n
meas tran d_c4 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.c4) val=0.9 cross=last td=5.5n
echo CASE k=6 A=3 B=11 C=1 to A=3 B=15 C=1
alterparam abefore=3
alterparam aafter=3
alterparam bbefore=11
alterparam bafter=15
alterparam cbefore=1
alterparam cafter=1
reset
tran 5p 12n 0 10p
meas tran d_s0 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s0) val=0.9 cross=last td=5.5n
meas tran d_s1 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s1) val=0.9 cross=last td=5.5n
meas tran d_s2 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s2) val=0.9 cross=last td=5.5n
meas tran d_s3 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s3) val=0.9 cross=last td=5.5n
meas tran d_c4 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.c4) val=0.9 cross=last td=5.5n
echo CASE k=6 A=8 B=11 C=1 to A=8 B=15 C=1
alterparam abefore=8
alterparam aafter=8
alterparam bbefore=11
alterparam bafter=15
alterparam cbefore=1
alterparam cafter=1
reset
tran 5p 12n 0 10p
meas tran d_s0 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s0) val=0.9 cross=last td=5.5n
meas tran d_s1 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s1) val=0.9 cross=last td=5.5n
meas tran d_s2 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s2) val=0.9 cross=last td=5.5n
meas tran d_s3 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s3) val=0.9 cross=last td=5.5n
meas tran d_c4 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.c4) val=0.9 cross=last td=5.5n
echo CASE k=6 A=9 B=11 C=1 to A=9 B=15 C=1
alterparam abefore=9
alterparam aafter=9
alterparam bbefore=11
alterparam bafter=15
alterparam cbefore=1
alterparam cafter=1
reset
tran 5p 12n 0 10p
meas tran d_s0 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s0) val=0.9 cross=last td=5.5n
meas tran d_s1 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s1) val=0.9 cross=last td=5.5n
meas tran d_s2 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s2) val=0.9 cross=last td=5.5n
meas tran d_s3 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s3) val=0.9 cross=last td=5.5n
meas tran d_c4 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.c4) val=0.9 cross=last td=5.5n
echo CASE k=6 A=10 B=11 C=1 to A=10 B=15 C=1
alterparam abefore=10
alterparam aafter=10
alterparam bbefore=11
alterparam bafter=15
alterparam cbefore=1
alterparam cafter=1
reset
tran 5p 12n 0 10p
meas tran d_s0 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s0) val=0.9 cross=last td=5.5n
meas tran d_s1 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s1) val=0.9 cross=last td=5.5n
meas tran d_s2 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s2) val=0.9 cross=last td=5.5n
meas tran d_s3 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s3) val=0.9 cross=last td=5.5n
meas tran d_c4 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.c4) val=0.9 cross=last td=5.5n
echo CASE k=6 A=11 B=11 C=1 to A=11 B=15 C=1
alterparam abefore=11
alterparam aafter=11
alterparam bbefore=11
alterparam bafter=15
alterparam cbefore=1
alterparam cafter=1
reset
tran 5p 12n 0 10p
meas tran d_s0 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s0) val=0.9 cross=last td=5.5n
meas tran d_s1 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s1) val=0.9 cross=last td=5.5n
meas tran d_s2 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s2) val=0.9 cross=last td=5.5n
meas tran d_s3 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s3) val=0.9 cross=last td=5.5n
meas tran d_c4 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.c4) val=0.9 cross=last td=5.5n
echo CASE k=6 A=3 B=12 C=1 to A=3 B=8 C=1
alterparam abefore=3
alterparam aafter=3
alterparam bbefore=12
alterparam bafter=8
alterparam cbefore=1
alterparam cafter=1
reset
tran 5p 12n 0 10p
meas tran d_s0 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s0) val=0.9 cross=last td=5.5n
meas tran d_s1 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s1) val=0.9 cross=last td=5.5n
meas tran d_s2 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s2) val=0.9 cross=last td=5.5n
meas tran d_s3 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s3) val=0.9 cross=last td=5.5n
meas tran d_c4 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.c4) val=0.9 cross=last td=5.5n
echo CASE k=6 A=4 B=12 C=1 to A=4 B=8 C=1
alterparam abefore=4
alterparam aafter=4
alterparam bbefore=12
alterparam bafter=8
alterparam cbefore=1
alterparam cafter=1
reset
tran 5p 12n 0 10p
meas tran d_s0 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s0) val=0.9 cross=last td=5.5n
meas tran d_s1 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s1) val=0.9 cross=last td=5.5n
meas tran d_s2 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s2) val=0.9 cross=last td=5.5n
meas tran d_s3 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s3) val=0.9 cross=last td=5.5n
meas tran d_c4 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.c4) val=0.9 cross=last td=5.5n
echo CASE k=6 A=5 B=12 C=1 to A=5 B=8 C=1
alterparam abefore=5
alterparam aafter=5
alterparam bbefore=12
alterparam bafter=8
alterparam cbefore=1
alterparam cafter=1
reset
tran 5p 12n 0 10p
meas tran d_s0 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s0) val=0.9 cross=last td=5.5n
meas tran d_s1 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s1) val=0.9 cross=last td=5.5n
meas tran d_s2 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s2) val=0.9 cross=last td=5.5n
meas tran d_s3 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s3) val=0.9 cross=last td=5.5n
meas tran d_c4 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.c4) val=0.9 cross=last td=5.5n
echo CASE k=6 A=6 B=12 C=1 to A=6 B=8 C=1
alterparam abefore=6
alterparam aafter=6
alterparam bbefore=12
alterparam bafter=8
alterparam cbefore=1
alterparam cafter=1
reset
tran 5p 12n 0 10p
meas tran d_s0 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s0) val=0.9 cross=last td=5.5n
meas tran d_s1 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s1) val=0.9 cross=last td=5.5n
meas tran d_s2 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s2) val=0.9 cross=last td=5.5n
meas tran d_s3 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s3) val=0.9 cross=last td=5.5n
meas tran d_c4 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.c4) val=0.9 cross=last td=5.5n
echo CASE k=6 A=11 B=12 C=1 to A=11 B=8 C=1
alterparam abefore=11
alterparam aafter=11
alterparam bbefore=12
alterparam bafter=8
alterparam cbefore=1
alterparam cafter=1
reset
tran 5p 12n 0 10p
meas tran d_s0 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s0) val=0.9 cross=last td=5.5n
meas tran d_s1 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s1) val=0.9 cross=last td=5.5n
meas tran d_s2 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s2) val=0.9 cross=last td=5.5n
meas tran d_s3 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s3) val=0.9 cross=last td=5.5n
meas tran d_c4 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.c4) val=0.9 cross=last td=5.5n
echo CASE k=6 A=12 B=12 C=1 to A=12 B=8 C=1
alterparam abefore=12
alterparam aafter=12
alterparam bbefore=12
alterparam bafter=8
alterparam cbefore=1
alterparam cafter=1
reset
tran 5p 12n 0 10p
meas tran d_s0 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s0) val=0.9 cross=last td=5.5n
meas tran d_s1 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s1) val=0.9 cross=last td=5.5n
meas tran d_s2 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s2) val=0.9 cross=last td=5.5n
meas tran d_s3 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s3) val=0.9 cross=last td=5.5n
meas tran d_c4 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.c4) val=0.9 cross=last td=5.5n
echo CASE k=6 A=13 B=12 C=1 to A=13 B=8 C=1
alterparam abefore=13
alterparam aafter=13
alterparam bbefore=12
alterparam bafter=8
alterparam cbefore=1
alterparam cafter=1
reset
tran 5p 12n 0 10p
meas tran d_s0 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s0) val=0.9 cross=last td=5.5n
meas tran d_s1 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s1) val=0.9 cross=last td=5.5n
meas tran d_s2 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s2) val=0.9 cross=last td=5.5n
meas tran d_s3 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s3) val=0.9 cross=last td=5.5n
meas tran d_c4 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.c4) val=0.9 cross=last td=5.5n
echo CASE k=6 A=14 B=12 C=1 to A=14 B=8 C=1
alterparam abefore=14
alterparam aafter=14
alterparam bbefore=12
alterparam bafter=8
alterparam cbefore=1
alterparam cafter=1
reset
tran 5p 12n 0 10p
meas tran d_s0 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s0) val=0.9 cross=last td=5.5n
meas tran d_s1 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s1) val=0.9 cross=last td=5.5n
meas tran d_s2 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s2) val=0.9 cross=last td=5.5n
meas tran d_s3 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s3) val=0.9 cross=last td=5.5n
meas tran d_c4 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.c4) val=0.9 cross=last td=5.5n
echo CASE k=6 A=2 B=13 C=1 to A=2 B=9 C=1
alterparam abefore=2
alterparam aafter=2
alterparam bbefore=13
alterparam bafter=9
alterparam cbefore=1
alterparam cafter=1
reset
tran 5p 12n 0 10p
meas tran d_s0 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s0) val=0.9 cross=last td=5.5n
meas tran d_s1 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s1) val=0.9 cross=last td=5.5n
meas tran d_s2 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s2) val=0.9 cross=last td=5.5n
meas tran d_s3 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s3) val=0.9 cross=last td=5.5n
meas tran d_c4 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.c4) val=0.9 cross=last td=5.5n
echo CASE k=6 A=3 B=13 C=1 to A=3 B=9 C=1
alterparam abefore=3
alterparam aafter=3
alterparam bbefore=13
alterparam bafter=9
alterparam cbefore=1
alterparam cafter=1
reset
tran 5p 12n 0 10p
meas tran d_s0 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s0) val=0.9 cross=last td=5.5n
meas tran d_s1 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s1) val=0.9 cross=last td=5.5n
meas tran d_s2 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s2) val=0.9 cross=last td=5.5n
meas tran d_s3 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s3) val=0.9 cross=last td=5.5n
meas tran d_c4 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.c4) val=0.9 cross=last td=5.5n
echo CASE k=6 A=4 B=13 C=1 to A=4 B=9 C=1
alterparam abefore=4
alterparam aafter=4
alterparam bbefore=13
alterparam bafter=9
alterparam cbefore=1
alterparam cafter=1
reset
tran 5p 12n 0 10p
meas tran d_s0 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s0) val=0.9 cross=last td=5.5n
meas tran d_s1 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s1) val=0.9 cross=last td=5.5n
meas tran d_s2 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s2) val=0.9 cross=last td=5.5n
meas tran d_s3 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s3) val=0.9 cross=last td=5.5n
meas tran d_c4 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.c4) val=0.9 cross=last td=5.5n
echo CASE k=6 A=5 B=13 C=1 to A=5 B=9 C=1
alterparam abefore=5
alterparam aafter=5
alterparam bbefore=13
alterparam bafter=9
alterparam cbefore=1
alterparam cafter=1
reset
tran 5p 12n 0 10p
meas tran d_s0 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s0) val=0.9 cross=last td=5.5n
meas tran d_s1 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s1) val=0.9 cross=last td=5.5n
meas tran d_s2 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s2) val=0.9 cross=last td=5.5n
meas tran d_s3 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s3) val=0.9 cross=last td=5.5n
meas tran d_c4 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.c4) val=0.9 cross=last td=5.5n
echo CASE k=6 A=10 B=13 C=1 to A=10 B=9 C=1
alterparam abefore=10
alterparam aafter=10
alterparam bbefore=13
alterparam bafter=9
alterparam cbefore=1
alterparam cafter=1
reset
tran 5p 12n 0 10p
meas tran d_s0 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s0) val=0.9 cross=last td=5.5n
meas tran d_s1 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s1) val=0.9 cross=last td=5.5n
meas tran d_s2 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s2) val=0.9 cross=last td=5.5n
meas tran d_s3 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s3) val=0.9 cross=last td=5.5n
meas tran d_c4 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.c4) val=0.9 cross=last td=5.5n
echo CASE k=6 A=11 B=13 C=1 to A=11 B=9 C=1
alterparam abefore=11
alterparam aafter=11
alterparam bbefore=13
alterparam bafter=9
alterparam cbefore=1
alterparam cafter=1
reset
tran 5p 12n 0 10p
meas tran d_s0 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s0) val=0.9 cross=last td=5.5n
meas tran d_s1 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s1) val=0.9 cross=last td=5.5n
meas tran d_s2 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s2) val=0.9 cross=last td=5.5n
meas tran d_s3 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s3) val=0.9 cross=last td=5.5n
meas tran d_c4 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.c4) val=0.9 cross=last td=5.5n
echo CASE k=6 A=12 B=13 C=1 to A=12 B=9 C=1
alterparam abefore=12
alterparam aafter=12
alterparam bbefore=13
alterparam bafter=9
alterparam cbefore=1
alterparam cafter=1
reset
tran 5p 12n 0 10p
meas tran d_s0 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s0) val=0.9 cross=last td=5.5n
meas tran d_s1 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s1) val=0.9 cross=last td=5.5n
meas tran d_s2 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s2) val=0.9 cross=last td=5.5n
meas tran d_s3 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s3) val=0.9 cross=last td=5.5n
meas tran d_c4 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.c4) val=0.9 cross=last td=5.5n
echo CASE k=6 A=13 B=13 C=1 to A=13 B=9 C=1
alterparam abefore=13
alterparam aafter=13
alterparam bbefore=13
alterparam bafter=9
alterparam cbefore=1
alterparam cafter=1
reset
tran 5p 12n 0 10p
meas tran d_s0 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s0) val=0.9 cross=last td=5.5n
meas tran d_s1 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s1) val=0.9 cross=last td=5.5n
meas tran d_s2 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s2) val=0.9 cross=last td=5.5n
meas tran d_s3 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s3) val=0.9 cross=last td=5.5n
meas tran d_c4 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.c4) val=0.9 cross=last td=5.5n
echo CASE k=6 A=1 B=14 C=1 to A=1 B=10 C=1
alterparam abefore=1
alterparam aafter=1
alterparam bbefore=14
alterparam bafter=10
alterparam cbefore=1
alterparam cafter=1
reset
tran 5p 12n 0 10p
meas tran d_s0 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s0) val=0.9 cross=last td=5.5n
meas tran d_s1 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s1) val=0.9 cross=last td=5.5n
meas tran d_s2 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s2) val=0.9 cross=last td=5.5n
meas tran d_s3 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s3) val=0.9 cross=last td=5.5n
meas tran d_c4 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.c4) val=0.9 cross=last td=5.5n
echo CASE k=6 A=2 B=14 C=1 to A=2 B=10 C=1
alterparam abefore=2
alterparam aafter=2
alterparam bbefore=14
alterparam bafter=10
alterparam cbefore=1
alterparam cafter=1
reset
tran 5p 12n 0 10p
meas tran d_s0 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s0) val=0.9 cross=last td=5.5n
meas tran d_s1 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s1) val=0.9 cross=last td=5.5n
meas tran d_s2 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s2) val=0.9 cross=last td=5.5n
meas tran d_s3 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s3) val=0.9 cross=last td=5.5n
meas tran d_c4 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.c4) val=0.9 cross=last td=5.5n
echo CASE k=6 A=3 B=14 C=1 to A=3 B=10 C=1
alterparam abefore=3
alterparam aafter=3
alterparam bbefore=14
alterparam bafter=10
alterparam cbefore=1
alterparam cafter=1
reset
tran 5p 12n 0 10p
meas tran d_s0 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s0) val=0.9 cross=last td=5.5n
meas tran d_s1 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s1) val=0.9 cross=last td=5.5n
meas tran d_s2 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s2) val=0.9 cross=last td=5.5n
meas tran d_s3 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s3) val=0.9 cross=last td=5.5n
meas tran d_c4 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.c4) val=0.9 cross=last td=5.5n
echo CASE k=6 A=4 B=14 C=1 to A=4 B=10 C=1
alterparam abefore=4
alterparam aafter=4
alterparam bbefore=14
alterparam bafter=10
alterparam cbefore=1
alterparam cafter=1
reset
tran 5p 12n 0 10p
meas tran d_s0 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s0) val=0.9 cross=last td=5.5n
meas tran d_s1 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s1) val=0.9 cross=last td=5.5n
meas tran d_s2 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s2) val=0.9 cross=last td=5.5n
meas tran d_s3 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s3) val=0.9 cross=last td=5.5n
meas tran d_c4 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.c4) val=0.9 cross=last td=5.5n
echo CASE k=6 A=9 B=14 C=1 to A=9 B=10 C=1
alterparam abefore=9
alterparam aafter=9
alterparam bbefore=14
alterparam bafter=10
alterparam cbefore=1
alterparam cafter=1
reset
tran 5p 12n 0 10p
meas tran d_s0 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s0) val=0.9 cross=last td=5.5n
meas tran d_s1 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s1) val=0.9 cross=last td=5.5n
meas tran d_s2 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s2) val=0.9 cross=last td=5.5n
meas tran d_s3 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s3) val=0.9 cross=last td=5.5n
meas tran d_c4 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.c4) val=0.9 cross=last td=5.5n
echo CASE k=6 A=10 B=14 C=1 to A=10 B=10 C=1
alterparam abefore=10
alterparam aafter=10
alterparam bbefore=14
alterparam bafter=10
alterparam cbefore=1
alterparam cafter=1
reset
tran 5p 12n 0 10p
meas tran d_s0 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s0) val=0.9 cross=last td=5.5n
meas tran d_s1 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s1) val=0.9 cross=last td=5.5n
meas tran d_s2 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s2) val=0.9 cross=last td=5.5n
meas tran d_s3 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s3) val=0.9 cross=last td=5.5n
meas tran d_c4 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.c4) val=0.9 cross=last td=5.5n
echo CASE k=6 A=11 B=14 C=1 to A=11 B=10 C=1
alterparam abefore=11
alterparam aafter=11
alterparam bbefore=14
alterparam bafter=10
alterparam cbefore=1
alterparam cafter=1
reset
tran 5p 12n 0 10p
meas tran d_s0 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s0) val=0.9 cross=last td=5.5n
meas tran d_s1 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s1) val=0.9 cross=last td=5.5n
meas tran d_s2 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s2) val=0.9 cross=last td=5.5n
meas tran d_s3 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s3) val=0.9 cross=last td=5.5n
meas tran d_c4 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.c4) val=0.9 cross=last td=5.5n
echo CASE k=6 A=12 B=14 C=1 to A=12 B=10 C=1
alterparam abefore=12
alterparam aafter=12
alterparam bbefore=14
alterparam bafter=10
alterparam cbefore=1
alterparam cafter=1
reset
tran 5p 12n 0 10p
meas tran d_s0 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s0) val=0.9 cross=last td=5.5n
meas tran d_s1 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s1) val=0.9 cross=last td=5.5n
meas tran d_s2 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s2) val=0.9 cross=last td=5.5n
meas tran d_s3 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s3) val=0.9 cross=last td=5.5n
meas tran d_c4 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.c4) val=0.9 cross=last td=5.5n
echo CASE k=6 A=0 B=15 C=1 to A=0 B=11 C=1
alterparam abefore=0
alterparam aafter=0
alterparam bbefore=15
alterparam bafter=11
alterparam cbefore=1
alterparam cafter=1
reset
tran 5p 12n 0 10p
meas tran d_s0 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s0) val=0.9 cross=last td=5.5n
meas tran d_s1 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s1) val=0.9 cross=last td=5.5n
meas tran d_s2 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s2) val=0.9 cross=last td=5.5n
meas tran d_s3 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s3) val=0.9 cross=last td=5.5n
meas tran d_c4 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.c4) val=0.9 cross=last td=5.5n
echo CASE k=6 A=1 B=15 C=1 to A=1 B=11 C=1
alterparam abefore=1
alterparam aafter=1
alterparam bbefore=15
alterparam bafter=11
alterparam cbefore=1
alterparam cafter=1
reset
tran 5p 12n 0 10p
meas tran d_s0 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s0) val=0.9 cross=last td=5.5n
meas tran d_s1 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s1) val=0.9 cross=last td=5.5n
meas tran d_s2 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s2) val=0.9 cross=last td=5.5n
meas tran d_s3 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s3) val=0.9 cross=last td=5.5n
meas tran d_c4 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.c4) val=0.9 cross=last td=5.5n
echo CASE k=6 A=2 B=15 C=1 to A=2 B=11 C=1
alterparam abefore=2
alterparam aafter=2
alterparam bbefore=15
alterparam bafter=11
alterparam cbefore=1
alterparam cafter=1
reset
tran 5p 12n 0 10p
meas tran d_s0 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s0) val=0.9 cross=last td=5.5n
meas tran d_s1 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s1) val=0.9 cross=last td=5.5n
meas tran d_s2 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s2) val=0.9 cross=last td=5.5n
meas tran d_s3 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s3) val=0.9 cross=last td=5.5n
meas tran d_c4 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.c4) val=0.9 cross=last td=5.5n
echo CASE k=6 A=3 B=15 C=1 to A=3 B=11 C=1
alterparam abefore=3
alterparam aafter=3
alterparam bbefore=15
alterparam bafter=11
alterparam cbefore=1
alterparam cafter=1
reset
tran 5p 12n 0 10p
meas tran d_s0 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s0) val=0.9 cross=last td=5.5n
meas tran d_s1 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s1) val=0.9 cross=last td=5.5n
meas tran d_s2 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s2) val=0.9 cross=last td=5.5n
meas tran d_s3 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s3) val=0.9 cross=last td=5.5n
meas tran d_c4 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.c4) val=0.9 cross=last td=5.5n
echo CASE k=6 A=8 B=15 C=1 to A=8 B=11 C=1
alterparam abefore=8
alterparam aafter=8
alterparam bbefore=15
alterparam bafter=11
alterparam cbefore=1
alterparam cafter=1
reset
tran 5p 12n 0 10p
meas tran d_s0 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s0) val=0.9 cross=last td=5.5n
meas tran d_s1 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s1) val=0.9 cross=last td=5.5n
meas tran d_s2 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s2) val=0.9 cross=last td=5.5n
meas tran d_s3 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s3) val=0.9 cross=last td=5.5n
meas tran d_c4 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.c4) val=0.9 cross=last td=5.5n
echo CASE k=6 A=9 B=15 C=1 to A=9 B=11 C=1
alterparam abefore=9
alterparam aafter=9
alterparam bbefore=15
alterparam bafter=11
alterparam cbefore=1
alterparam cafter=1
reset
tran 5p 12n 0 10p
meas tran d_s0 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s0) val=0.9 cross=last td=5.5n
meas tran d_s1 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s1) val=0.9 cross=last td=5.5n
meas tran d_s2 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s2) val=0.9 cross=last td=5.5n
meas tran d_s3 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s3) val=0.9 cross=last td=5.5n
meas tran d_c4 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.c4) val=0.9 cross=last td=5.5n
echo CASE k=6 A=10 B=15 C=1 to A=10 B=11 C=1
alterparam abefore=10
alterparam aafter=10
alterparam bbefore=15
alterparam bafter=11
alterparam cbefore=1
alterparam cafter=1
reset
tran 5p 12n 0 10p
meas tran d_s0 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s0) val=0.9 cross=last td=5.5n
meas tran d_s1 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s1) val=0.9 cross=last td=5.5n
meas tran d_s2 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s2) val=0.9 cross=last td=5.5n
meas tran d_s3 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s3) val=0.9 cross=last td=5.5n
meas tran d_c4 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.c4) val=0.9 cross=last td=5.5n
echo CASE k=6 A=11 B=15 C=1 to A=11 B=11 C=1
alterparam abefore=11
alterparam aafter=11
alterparam bbefore=15
alterparam bafter=11
alterparam cbefore=1
alterparam cafter=1
reset
tran 5p 12n 0 10p
meas tran d_s0 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s0) val=0.9 cross=last td=5.5n
meas tran d_s1 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s1) val=0.9 cross=last td=5.5n
meas tran d_s2 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s2) val=0.9 cross=last td=5.5n
meas tran d_s3 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.s3) val=0.9 cross=last td=5.5n
meas tran d_c4 trig v(xdut.y2) val=0.9 cross=1 td=5.5n targ v(xdut.c4) val=0.9 cross=last td=5.5n
quit
.endc
.end
