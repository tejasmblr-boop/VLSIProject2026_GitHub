* functional check inv_x15
.include TSMC_180nm.txt
.include cells_lay.sub
.include cells_ext.sub
Vdd vdd 0 1.8
Vi0 i0 0 pwl(0 0 1.0n 0.0 1.05n 1.8)
Xs i0 ys vdd inv_x15
Xl i0 yl vdd inv_x15_x
Cs ys 0 5f
Cl yl 0 5f
.tran 5p 2.0n 0 10p
Bchk chk 0 V = (abs(V(ys)-V(yl))>0.6 && (time*1e9-floor(time*1e9))>0.8) ? 1 : 0
.meas tran nbad integ v(chk) from=0 to=2.0n
.meas tran vl0 find v(yl) at=0.95n
.meas tran vl1 find v(yl) at=1.95n
.end
