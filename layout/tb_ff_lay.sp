* Flip-flop characterisation testbench - run from this folder:  ngspice -b tb_tspc.sp
* Q drives the handout load inverter (Wn=10 lambda, Wp=20 lambda, L=2 lambda, lambda=0.09 um)
.include TSMC_180nm.txt
.include cells_ext.sub
.param lch=0.18u ld=0.5u wn=0.9u wp=1.8u fwn=0.45u fwp=0.9u
Vdd vdd 0 1.8
Vclk clk 0 PULSE(0 1.8 1n 50p 50p 0.95n 2n)
Vd   d   0 PULSE(0 1.8 1.975n 50p 50p 1.95n 10n)
Xff d clk q n1 n2 n3 n4 n5 vdd tspc_x
Mldn lo q 0 0 CMOSN W=0.9u L=0.18u AD=0.45p AS=0.45p PD=2.8u PS=2.8u
Mldp lo q vdd vdd CMOSP W=1.8u L=0.18u AD=0.9p AS=0.9p PD=4.6u PS=4.6u
.option reltol=1e-4 abstol=1e-13 vntol=1e-7
.tran 2p 7n 0 10p

.control
* ---------- 1. polarity and clock-to-Q (D rises at 2 ns, falls at 4 ns; clock edges at 3 ns, 5 ns) ----------
run
meas tran qhi find v(q) at=3.9n
set invs = 0
if qhi < 0.9
  set invs = 1
end
echo "tspc inverting? (1=yes):" $invs
if $invs = 0
  meas tran tcq_lh trig v(clk) val=0.9 rise=2 targ v(q) val=0.9 rise=1
  meas tran tcq_hl trig v(clk) val=0.9 rise=3 targ v(q) val=0.9 fall=1
else
  meas tran tcq_hl trig v(clk) val=0.9 rise=2 targ v(q) val=0.9 fall=1
  meas tran tcq_lh trig v(clk) val=0.9 rise=3 targ v(q) val=0.9 rise=2
end
echo "RESULT tspc tcq_LH_s" $&tcq_lh
echo "RESULT tspc tcq_HL_s" $&tcq_hl
set hcopydevtype=postscript
set hcopypscolor=1
hardcopy ff_lay_tcq.ps v(clk) v(d)+2 v(q)+4 title "Tejas-2025112012-Q1-Part1-FFcompare-TSPC-clk-to-Q"

* ---------- 2. setup / hold by bisection on the data-to-clock offset ----------
* data changes with its 50% point at (edge + delta); edge 50% point = 3.025 ns.
* new value captured for delta <= delta*.   setup(new data) = -delta*,  hold(old data) = +delta*.
* state is kept in set variables because let vectors live in the current plot which changes at every tran
set lo_s = -300e-12
set hi_s = 300e-12
foreach it 1 2 3 4 5 6 7 8 9 10
  let lo = $lo_s
  let hi = $hi_s
  let mid = (lo + hi)/2
  let td = 3.025e-9 + mid - 25e-12
  alter @vd[pulse] = [ 0 1.8 $&td 50p 50p 1 2 ]
  tran 2p 4.2n 0 10p
  meas tran qv find v(q) at=3.9n
  let lo = $lo_s
  let hi = $hi_s
  let mid = (lo + hi)/2
  set qlog = 0
  if qv > 0.9
    set qlog = 1
  end
  if $invs = 1
    if $qlog = 1
      set qlog = 0
    else
      set qlog = 1
    end
  end
  if $qlog = 1
    set lo_s = $&mid
  else
    set hi_s = $&mid
  end
end
let lo = $lo_s
let hi = $hi_s
let dstar = (lo + hi)/2
echo "RESULT tspc delta_star_rise (s)" $&dstar
set lo_s = -300e-12
set hi_s = 300e-12
foreach it 1 2 3 4 5 6 7 8 9 10
  let lo = $lo_s
  let hi = $hi_s
  let mid = (lo + hi)/2
  let td = 3.025e-9 + mid - 25e-12
  alter @vd[pulse] = [ 1.8 0 $&td 50p 50p 1 2 ]
  tran 2p 4.2n 0 10p
  meas tran qv find v(q) at=3.9n
  let lo = $lo_s
  let hi = $hi_s
  let mid = (lo + hi)/2
  set qlog = 0
  if qv > 0.9
    set qlog = 1
  end
  if $invs = 1
    if $qlog = 1
      set qlog = 0
    else
      set qlog = 1
    end
  end
  if $qlog = 0
    set lo_s = $&mid
  else
    set hi_s = $&mid
  end
end
let lo = $lo_s
let hi = $hi_s
let dstar = (lo + hi)/2
echo "RESULT tspc delta_star_fall (s)" $&dstar

* ---------- 3. average power at 500 MHz, data toggling every cycle (10 cycles, includes the load inverter) ----------
alter @vd[pulse] = [ 0 1.8 1.975n 50p 50p 1.95n 4n ]
tran 2p 26n 0 10p
meas tran iavg avg i(vdd) from=6n to=26n
let pwr = -1.8*iavg
echo "RESULT tspc power_avg_500MHz (W)" $&pwr
quit
.endc
.end

