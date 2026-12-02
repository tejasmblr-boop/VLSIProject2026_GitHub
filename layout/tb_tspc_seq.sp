* sequential check tspc
.include TSMC_180nm.txt
.include cells_lay.sub
.include cells_ext.sub
Vdd vdd 0 1.8
Vd d 0 pwl(0 1.8 1.5n 1.8 1.55n 0.0 5.5n 0.0 5.55n 1.8 9.5n 1.8 9.55n 0.0 11.5n 0.0 11.55n 1.8 13.5n 1.8 13.55n 0.0 15.5n 0.0 15.55n 1.8 19.5n 1.8 19.55n 0.0 25.5n 0.0 25.55n 1.8 27.5n 1.8 27.55n 0.0 29.5n 0.0 29.55n 1.8 33.5n 1.8 33.55n 0.0 35.5n 0.0 35.55n 1.8)
Vc clk 0 pulse(0 1.8 0.5n 50p 50p 1n 2n)
Xs d clk qs vdd tspc
Xl d clk ql nc_y nc_clk_2 nc_x nc_x_t nc_y_t vdd tspc_x
Cs qs 0 5f
Cl ql 0 5f
.tran 5p 41.0n 0 10p
.meas tran qs0 find v(qs) at=1.4n
.meas tran ql0 find v(ql) at=1.4n
.meas tran qs1 find v(qs) at=3.4n
.meas tran ql1 find v(ql) at=3.4n
.meas tran qs2 find v(qs) at=5.4n
.meas tran ql2 find v(ql) at=5.4n
.meas tran qs3 find v(qs) at=7.4n
.meas tran ql3 find v(ql) at=7.4n
.meas tran qs4 find v(qs) at=9.4n
.meas tran ql4 find v(ql) at=9.4n
.meas tran qs5 find v(qs) at=11.4n
.meas tran ql5 find v(ql) at=11.4n
.meas tran qs6 find v(qs) at=13.4n
.meas tran ql6 find v(ql) at=13.4n
.meas tran qs7 find v(qs) at=15.4n
.meas tran ql7 find v(ql) at=15.4n
.meas tran qs8 find v(qs) at=17.4n
.meas tran ql8 find v(ql) at=17.4n
.meas tran qs9 find v(qs) at=19.4n
.meas tran ql9 find v(ql) at=19.4n
.meas tran qs10 find v(qs) at=21.4n
.meas tran ql10 find v(ql) at=21.4n
.meas tran qs11 find v(qs) at=23.4n
.meas tran ql11 find v(ql) at=23.4n
.meas tran qs12 find v(qs) at=25.4n
.meas tran ql12 find v(ql) at=25.4n
.meas tran qs13 find v(qs) at=27.4n
.meas tran ql13 find v(ql) at=27.4n
.meas tran qs14 find v(qs) at=29.4n
.meas tran ql14 find v(ql) at=29.4n
.meas tran qs15 find v(qs) at=31.4n
.meas tran ql15 find v(ql) at=31.4n
.meas tran qs16 find v(qs) at=33.4n
.meas tran ql16 find v(ql) at=33.4n
.meas tran qs17 find v(qs) at=35.4n
.meas tran ql17 find v(ql) at=35.4n
.meas tran qs18 find v(qs) at=37.4n
.meas tran ql18 find v(ql) at=37.4n
.meas tran qs19 find v(qs) at=39.4n
.meas tran ql19 find v(ql) at=39.4n
.meas tran tcqh trig v(clk) val=0.9 rise=3 targ v(ql) val=0.9 cross=3
.meas tran tcqs trig v(clk) val=0.9 rise=3 targ v(qs) val=0.9 cross=3
.end
