* Average power of the registered 4-bit adder at the clock period T (default 0.72 ns), pure NGSPICE.  Run: ngspice -b tb_power.sp
* Test vectors, expected result and checker are behavioural sources.  Run:  ngspice -b tb_func.sp
* vector n (0..511):  a = floor(n/32),  b = floor(n/2) mod 16,  cin = n mod 2   -> all 512 input combinations
.include ../TSMC_180nm.txt
.include cells.sub
.include tspc.sub
.include cla4.sub
.param wn0=0.45u wp0=0.9u lch=0.18u ld=0.5u
.param mg=1.5 mt=1.5 mx=1.5 mi=2 mo=2 ma=2 mc4=2 ms=1.5 mf1=1.5 mf2=3 mfi=4 mfo=4
.param T=1n nstart=0
Vdd vdd 0 1.8
Vclk clk 0 PULSE(0 1.8 {T} 50p 50p {T/2-50p} {T})

* ---- stimulus: vector index changes half a period after each rising edge, is captured at the next rising edge ----
Bn   nvec 0 V = max(floor((time - T/2)/T), 0) + nstart
Bav  avec 0 V = floor(V(nvec)/32) - 16*floor(V(nvec)/512)
Bbv  bvec 0 V = floor(V(nvec)/2) - 16*floor(V(nvec)/32)
Bcv  cvec 0 V = V(nvec) - 2*floor(V(nvec)/2)
Ba0 a0r 0 V = 1.8*(floor(V(avec)) - 2*floor(V(avec)/2))
Ba1 a1r 0 V = 1.8*(floor(V(avec)/2) - 2*floor(V(avec)/4))
Ba2 a2r 0 V = 1.8*(floor(V(avec)/4) - 2*floor(V(avec)/8))
Ba3 a3r 0 V = 1.8*(floor(V(avec)/8) - 2*floor(V(avec)/16))
Bb0 b0r 0 V = 1.8*(floor(V(bvec)) - 2*floor(V(bvec)/2))
Bb1 b1r 0 V = 1.8*(floor(V(bvec)/2) - 2*floor(V(bvec)/4))
Bb2 b2r 0 V = 1.8*(floor(V(bvec)/4) - 2*floor(V(bvec)/8))
Bb3 b3r 0 V = 1.8*(floor(V(bvec)/8) - 2*floor(V(bvec)/16))
Bc0 c0r 0 V = 1.8*V(cvec)
* finite edge times: RC low-pass (tau = 30 ps)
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
* handout load: inverter Wp/Wn = 20 lambda / 10 lambda on every output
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

* ---- checker: expected = a+b+cin of the vector captured two edges earlier; compared 0.65T..0.85T after each edge ----
Bnx  nx 0 V = max(floor(time/T) - 2, 0) + nstart
Bex  expv 0 V = floor(V(nx)/32) - 16*floor(V(nx)/512) + (floor(V(nx)/2) - 16*floor(V(nx)/32)) + (V(nx) - 2*floor(V(nx)/2))
Bact actv 0 V = u(V(q0)-0.9) + 2*u(V(q1)-0.9) + 4*u(V(q2)-0.9) + 8*u(V(q3)-0.9) + 16*u(V(qc)-0.9)
Berr errv 0 V = u(time-2*T) * u(time/T - floor(time/T) - 0.65) * u(0.85 - (time/T - floor(time/T))) * u(abs(V(actv)-V(expv)) - 0.5)

.option reltol=1e-3
.control
* data stream: vectors n = nstart ... (consecutive vectors of the exhaustive sequence => b and cin toggle every cycle, a changes every 32 vectors)
foreach ns 0 200 400
  alterparam nstart = $ns
  alterparam T = 0.72n
  reset
  tran 5p 30n 0 10p
  meas tran iavg avg i(vdd) from=5.76n to=25.92n
  let pw = -1.8*iavg
  echo "RESULT power: vectors from n= $ns  average supply current (A)=" $&iavg " power (W)=" $&pw
end
quit
.endc
.end