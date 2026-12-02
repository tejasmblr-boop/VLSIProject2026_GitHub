* delay aoi321h lay
.include TSMC_180nm.txt
.include cells_lay.sub
.include cells_ext.sub
Vdd vdd 0 1.8
Va in_a 0 0.0
Vb in_b 0 0.0
Vc in_c 0 0.0
Vd in_d 0 pulse(0 1.8 0.5n 50p 50p 1n 2n)
Ve in_e 0 1.8
Vf in_f 0 1.8
X1 in_a in_b in_c in_d in_e in_f y vdd aoi321h_x
Cl y 0 10f
.tran 2p 4n 0 10p
.meas tran tphl trig v(in_d) val=0.9 rise=1 targ v(y) val=0.9 fall=1
.meas tran tplh trig v(in_d) val=0.9 fall=1 targ v(y) val=0.9 rise=1
.end
