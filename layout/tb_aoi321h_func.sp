* functional check aoi321h
.include TSMC_180nm.txt
.include cells_lay.sub
.include cells_ext.sub
Vdd vdd 0 1.8
Vi0 i0 0 pwl(0 0 1.0n 0.0 1.05n 1.8 2.0n 1.8 2.05n 0.0 3.0n 0.0 3.05n 1.8 4.0n 1.8 4.05n 0.0 5.0n 0.0 5.05n 1.8 6.0n 1.8 6.05n 0.0 7.0n 0.0 7.05n 1.8 8.0n 1.8 8.05n 0.0 9.0n 0.0 9.05n 1.8 10.0n 1.8 10.05n 0.0 11.0n 0.0 11.05n 1.8 12.0n 1.8 12.05n 0.0 13.0n 0.0 13.05n 1.8 14.0n 1.8 14.05n 0.0 15.0n 0.0 15.05n 1.8 16.0n 1.8 16.05n 0.0 17.0n 0.0 17.05n 1.8 18.0n 1.8 18.05n 0.0 19.0n 0.0 19.05n 1.8 20.0n 1.8 20.05n 0.0 21.0n 0.0 21.05n 1.8 22.0n 1.8 22.05n 0.0 23.0n 0.0 23.05n 1.8 24.0n 1.8 24.05n 0.0 25.0n 0.0 25.05n 1.8 26.0n 1.8 26.05n 0.0 27.0n 0.0 27.05n 1.8 28.0n 1.8 28.05n 0.0 29.0n 0.0 29.05n 1.8 30.0n 1.8 30.05n 0.0 31.0n 0.0 31.05n 1.8 32.0n 1.8 32.05n 0.0 33.0n 0.0 33.05n 1.8 34.0n 1.8 34.05n 0.0 35.0n 0.0 35.05n 1.8 36.0n 1.8 36.05n 0.0 37.0n 0.0 37.05n 1.8 38.0n 1.8 38.05n 0.0 39.0n 0.0 39.05n 1.8 40.0n 1.8 40.05n 0.0 41.0n 0.0 41.05n 1.8 42.0n 1.8 42.05n 0.0 43.0n 0.0 43.05n 1.8 44.0n 1.8 44.05n 0.0 45.0n 0.0 45.05n 1.8 46.0n 1.8 46.05n 0.0 47.0n 0.0 47.05n 1.8 48.0n 1.8 48.05n 0.0 49.0n 0.0 49.05n 1.8 50.0n 1.8 50.05n 0.0 51.0n 0.0 51.05n 1.8 52.0n 1.8 52.05n 0.0 53.0n 0.0 53.05n 1.8 54.0n 1.8 54.05n 0.0 55.0n 0.0 55.05n 1.8 56.0n 1.8 56.05n 0.0 57.0n 0.0 57.05n 1.8 58.0n 1.8 58.05n 0.0 59.0n 0.0 59.05n 1.8 60.0n 1.8 60.05n 0.0 61.0n 0.0 61.05n 1.8 62.0n 1.8 62.05n 0.0 63.0n 0.0 63.05n 1.8)
Vi1 i1 0 pwl(0 0 2.0n 0.0 2.05n 1.8 4.0n 1.8 4.05n 0.0 6.0n 0.0 6.05n 1.8 8.0n 1.8 8.05n 0.0 10.0n 0.0 10.05n 1.8 12.0n 1.8 12.05n 0.0 14.0n 0.0 14.05n 1.8 16.0n 1.8 16.05n 0.0 18.0n 0.0 18.05n 1.8 20.0n 1.8 20.05n 0.0 22.0n 0.0 22.05n 1.8 24.0n 1.8 24.05n 0.0 26.0n 0.0 26.05n 1.8 28.0n 1.8 28.05n 0.0 30.0n 0.0 30.05n 1.8 32.0n 1.8 32.05n 0.0 34.0n 0.0 34.05n 1.8 36.0n 1.8 36.05n 0.0 38.0n 0.0 38.05n 1.8 40.0n 1.8 40.05n 0.0 42.0n 0.0 42.05n 1.8 44.0n 1.8 44.05n 0.0 46.0n 0.0 46.05n 1.8 48.0n 1.8 48.05n 0.0 50.0n 0.0 50.05n 1.8 52.0n 1.8 52.05n 0.0 54.0n 0.0 54.05n 1.8 56.0n 1.8 56.05n 0.0 58.0n 0.0 58.05n 1.8 60.0n 1.8 60.05n 0.0 62.0n 0.0 62.05n 1.8)
Vi2 i2 0 pwl(0 0 4.0n 0.0 4.05n 1.8 8.0n 1.8 8.05n 0.0 12.0n 0.0 12.05n 1.8 16.0n 1.8 16.05n 0.0 20.0n 0.0 20.05n 1.8 24.0n 1.8 24.05n 0.0 28.0n 0.0 28.05n 1.8 32.0n 1.8 32.05n 0.0 36.0n 0.0 36.05n 1.8 40.0n 1.8 40.05n 0.0 44.0n 0.0 44.05n 1.8 48.0n 1.8 48.05n 0.0 52.0n 0.0 52.05n 1.8 56.0n 1.8 56.05n 0.0 60.0n 0.0 60.05n 1.8)
Vi3 i3 0 pwl(0 0 8.0n 0.0 8.05n 1.8 16.0n 1.8 16.05n 0.0 24.0n 0.0 24.05n 1.8 32.0n 1.8 32.05n 0.0 40.0n 0.0 40.05n 1.8 48.0n 1.8 48.05n 0.0 56.0n 0.0 56.05n 1.8)
Vi4 i4 0 pwl(0 0 16.0n 0.0 16.05n 1.8 32.0n 1.8 32.05n 0.0 48.0n 0.0 48.05n 1.8)
Vi5 i5 0 pwl(0 0 32.0n 0.0 32.05n 1.8)
Xs i0 i1 i2 i3 i4 i5 ys vdd aoi321h
Xl i0 i1 i2 i3 i4 i5 yl vdd aoi321h_x
Cs ys 0 5f
Cl yl 0 5f
.tran 5p 64.0n 0 10p
Bchk chk 0 V = (abs(V(ys)-V(yl))>0.6 && (time*1e9-floor(time*1e9))>0.8) ? 1 : 0
.meas tran nbad integ v(chk) from=0 to=64.0n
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
.meas tran vl16 find v(yl) at=16.95n
.meas tran vl17 find v(yl) at=17.95n
.meas tran vl18 find v(yl) at=18.95n
.meas tran vl19 find v(yl) at=19.95n
.meas tran vl20 find v(yl) at=20.95n
.meas tran vl21 find v(yl) at=21.95n
.meas tran vl22 find v(yl) at=22.95n
.meas tran vl23 find v(yl) at=23.95n
.meas tran vl24 find v(yl) at=24.95n
.meas tran vl25 find v(yl) at=25.95n
.meas tran vl26 find v(yl) at=26.95n
.meas tran vl27 find v(yl) at=27.95n
.meas tran vl28 find v(yl) at=28.95n
.meas tran vl29 find v(yl) at=29.95n
.meas tran vl30 find v(yl) at=30.95n
.meas tran vl31 find v(yl) at=31.95n
.meas tran vl32 find v(yl) at=32.95n
.meas tran vl33 find v(yl) at=33.95n
.meas tran vl34 find v(yl) at=34.95n
.meas tran vl35 find v(yl) at=35.95n
.meas tran vl36 find v(yl) at=36.95n
.meas tran vl37 find v(yl) at=37.95n
.meas tran vl38 find v(yl) at=38.95n
.meas tran vl39 find v(yl) at=39.95n
.meas tran vl40 find v(yl) at=40.95n
.meas tran vl41 find v(yl) at=41.95n
.meas tran vl42 find v(yl) at=42.95n
.meas tran vl43 find v(yl) at=43.95n
.meas tran vl44 find v(yl) at=44.95n
.meas tran vl45 find v(yl) at=45.95n
.meas tran vl46 find v(yl) at=46.95n
.meas tran vl47 find v(yl) at=47.95n
.meas tran vl48 find v(yl) at=48.95n
.meas tran vl49 find v(yl) at=49.95n
.meas tran vl50 find v(yl) at=50.95n
.meas tran vl51 find v(yl) at=51.95n
.meas tran vl52 find v(yl) at=52.95n
.meas tran vl53 find v(yl) at=53.95n
.meas tran vl54 find v(yl) at=54.95n
.meas tran vl55 find v(yl) at=55.95n
.meas tran vl56 find v(yl) at=56.95n
.meas tran vl57 find v(yl) at=57.95n
.meas tran vl58 find v(yl) at=58.95n
.meas tran vl59 find v(yl) at=59.95n
.meas tran vl60 find v(yl) at=60.95n
.meas tran vl61 find v(yl) at=61.95n
.meas tran vl62 find v(yl) at=62.95n
.meas tran vl63 find v(yl) at=63.95n
.end
