* delay aoi22 lay
.include TSMC_180nm.txt
.include cells_lay.sub
.include cells_ext.sub
Vdd vdd 0 1.8
Va in_a 0 pulse(0 1.8 0.5n 50p 50p 1n 2n)
Vb in_b 0 1.8
Vc in_c 0 0.0
Vd in_d 0 0.0
X1 in_a in_b in_c in_d y vdd aoi22_x
Cl y 0 10f
.tran 2p 4n 0 10p
.meas tran tphl trig v(in_a) val=0.9 rise=1 targ v(y) val=0.9 fall=1
.meas tran tplh trig v(in_a) val=0.9 fall=1 targ v(y) val=0.9 rise=1
.end
