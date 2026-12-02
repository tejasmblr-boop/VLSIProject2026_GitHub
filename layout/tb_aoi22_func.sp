* functional check aoi22
.include TSMC_180nm.txt
.include cells_lay.sub
.include cells_ext.sub
Vdd vdd 0 1.8
Vi0 i0 0 pwl(0 0 1.0n 0.0 1.05n 1.8 2.0n 1.8 2.05n 0.0 3.0n 0.0 3.05n 1.8 4.0n 1.8 4.05n 0.0 5.0n 0.0 5.05n 1.8 6.0n 1.8 6.05n 0.0 7.0n 0.0 7.05n 1.8 8.0n 1.8 8.05n 0.0 9.0n 0.0 9.05n 1.8 10.0n 1.8 10.05n 0.0 11.0n 0.0 11.05n 1.8 12.0n 1.8 12.05n 0.0 13.0n 0.0 13.05n 1.8 14.0n 1.8 14.05n 0.0 15.0n 0.0 15.05n 1.8)
Vi1 i1 0 pwl(0 0 2.0n 0.0 2.05n 1.8 4.0n 1.8 4.05n 0.0 6.0n 0.0 6.05n 1.8 8.0n 1.8 8.05n 0.0 10.0n 0.0 10.05n 1.8 12.0n 1.8 12.05n 0.0 14.0n 0.0 14.05n 1.8)
Vi2 i2 0 pwl(0 0 4.0n 0.0 4.05n 1.8 8.0n 1.8 8.05n 0.0 12.0n 0.0 12.05n 1.8)
Vi3 i3 0 pwl(0 0 8.0n 0.0 8.05n 1.8)
Xs i0 i1 i2 i3 ys vdd aoi22
Xl i0 i1 i2 i3 yl vdd aoi22_x
Cs ys 0 5f
Cl yl 0 5f
.tran 5p 16.0n 0 10p
Bchk chk 0 V = (abs(V(ys)-V(yl))>0.6 && (time*1e9-floor(time*1e9))>0.8) ? 1 : 0
.meas tran nbad integ v(chk) from=0 to=16.0n
.meas tran vl0 find v(yl) at=0.95n
.meas tran vl1 find v(yl) at=1.95n
.meas tran vl2 find v(yl) at=2.95n
.meas tran vl3 find v(yl) at=3.95n
.meas tran vl4 find v(yl) at=4.95n
.meas tran vl5 find v(yl) at=5.95n
.meas tran vl6 find v(yl) at=6.95n
.meas tran vl7 find v(yl) at=7.95n
.meas tran vl8 find v(yl) at=8.95n
.meas tran vl9 find v(yl) at=9.95n
.meas tran vl10 find v(yl) at=10.95n
.meas tran vl11 find v(yl) at=11.95n
.meas tran vl12 find v(yl) at=12.95n
.meas tran vl13 find v(yl) at=13.95n
.meas tran vl14 find v(yl) at=14.95n
.meas tran vl15 find v(yl) at=15.95n
.end
