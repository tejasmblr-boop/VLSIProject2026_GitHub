* functional check oai21
.include TSMC_180nm.txt
.include cells_lay.sub
.include cells_ext.sub
Vdd vdd 0 1.8
Vi0 i0 0 pwl(0 0 1.0n 0.0 1.05n 1.8 2.0n 1.8 2.05n 0.0 3.0n 0.0 3.05n 1.8 4.0n 1.8 4.05n 0.0 5.0n 0.0 5.05n 1.8 6.0n 1.8 6.05n 0.0 7.0n 0.0 7.05n 1.8)
Vi1 i1 0 pwl(0 0 2.0n 0.0 2.05n 1.8 4.0n 1.8 4.05n 0.0 6.0n 0.0 6.05n 1.8)
Vi2 i2 0 pwl(0 0 4.0n 0.0 4.05n 1.8)
Xs i0 i1 i2 ys vdd oai21
Xl i0 i1 i2 yl vdd oai21_x
Cs ys 0 5f
Cl yl 0 5f
.tran 5p 8.0n 0 10p
Bchk chk 0 V = (abs(V(ys)-V(yl))>0.6 && (time*1e9-floor(time*1e9))>0.8) ? 1 : 0
.meas tran nbad integ v(chk) from=0 to=8.0n
.meas tran vl0 find v(yl) at=0.95n
.meas tran vl1 find v(yl) at=1.95n
.meas tran vl2 find v(yl) at=2.95n
.meas tran vl3 find v(yl) at=3.95n
.meas tran vl4 find v(yl) at=4.95n
.meas tran vl5 find v(yl) at=5.95n
.meas tran vl6 find v(yl) at=6.95n
.meas tran vl7 find v(yl) at=7.95n
.end
