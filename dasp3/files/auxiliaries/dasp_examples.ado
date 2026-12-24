/*
*  ----------------------------------------------------------------------------
*  1. Main program                                                             
*  ----------------------------------------------------------------------------
*/
cap program drop dasp_examples
program dasp_examples
version 14
args EXAMPLE
set more off
`EXAMPLE'
end

/* POVERTY DYNAMICS EXAMPLES (DASP 3.10) */

cap program drop ex_povsp_01
program ex_povsp_01
sysuse china_rur, clear
povsp pccon87 pccon89 pccon91 pccon93 pccon95 pccon97 pccon99 pccon01, pline(1) hsize(hs)
end

cap program drop ex_povsp_02
program ex_povsp_02
sysuse china_rur, clear
povsp pccon87 pccon89 pccon91 pccon93 pccon95 pccon97 pccon99 pccon01, pline(1) hsize(hs) rule(spell 3)
end

cap program drop ex_povsp_03
program ex_povsp_03
sysuse china_rur, clear
povsp pccon87 pccon89 pccon91 pccon93 pccon95 pccon97 pccon99 pccon01, pline(1) hsize(hs) hazard graph(3)
end

cap program drop ex_povsp_04
program ex_povsp_04
sysuse china_rur, clear
povsp pccon87 pccon89 pccon91 pccon93 pccon95 pccon97 pccon99 pccon01, pline(1) hsize(hs) trans(3 5)
end

cap program drop ex_povsp_db_01
program ex_povsp_db_01
sysuse china_rur, clear
discard
db povsp
.povsp_dlg.main.vl_var.setvalue "pccon87 pccon89 pccon91 pccon93 pccon95 pccon97 pccon99 pccon01"
.povsp_dlg.main.vn_hhs.setvalue hs
.povsp_dlg.main.ed_pl.setvalue 1
end

cap program drop ex_povul_01
program ex_povul_01
sysuse bkf98I, clear
povul exppc size i.sex i.zone i.gse, pline(80000) hsize(size)
end

cap program drop ex_povul_02
program ex_povul_02
sysuse bkf98I, clear
povul exppc size i.sex i.zone i.gse, pline(80000) hsize(size) hgroup(zone) twostage
end

cap program drop ex_povul_03
program ex_povul_03
sysuse china_rur, clear
povul pccon99 hs i.strata, pline(1) hsize(hs) test(pccon01)
end

cap program drop ex_povul_04
program ex_povul_04
sysuse bkf98I, clear
povul exppc size i.sex i.zone i.gse, pline(80000) hsize(size) vmodel(kernel)
end

cap program drop ex_povul_db_01
program ex_povul_db_01
sysuse bkf98I, clear
discard
db povul
.povul_dlg.main.vn_y.setvalue exppc
.povul_dlg.main.vl_x.setvalue "size i.sex i.zone i.gse"
.povul_dlg.main.vn_hhs.setvalue size
.povul_dlg.main.ed_pl.setvalue 80000
end

/* POVERTY EXAMPLES */

cap program drop ex_ipov_01
program ex_ipov_01
sysuse bkf98I, replace
ipov exppc, alpha(0) hsize(size) hgroup(gse) index(fgt) pline(pline) inisave(example1)
end



cap program drop ex_ipov_db_01
program ex_ipov_db_01
sysuse bkf98I, replace
discard
db ipov
.ipov_dlg.main.dbsamex.setvalue "example1"
.ipov_dlg.main.cb_index.setvalue   fgt  
.ipov_dlg.main.vn_y.setvalue   exppc  
.ipov_dlg.main.vn_hs.setvalue  size 
.ipov_dlg.main.vn_gr.setvalue  gse 
.ipov_dlg.main.rb_a1.seton  
.ipov_dlg.main.vn_pl1.setvalue   pline  
.ipov_dlg.confop.sp_level.setvalue  95  
.ipov_dlg.resop.sp_dec1.setvalue 6 
.ipov_dlg.resop.sp_dec2.setvalue 6 
end

cap program drop ex_ipov_02
program ex_ipov_02
sysuse bkf98I, replace
ipov exppc, alpha(0) hsize(size) hgroup(gse) index(fgt) pline(pline) inisave(example1)
ipov exppc, alpha(1) hsize(size) hgroup(gse) index(fgt)  opl(mean) prop(50) inisave(example2)
end



cap program drop ex_ipov_db_02
program ex_ipov_db_02
sysuse bkf98I, replace 
discard
db ipov
.ipov_dlg.main.dbsamex.setvalue "example2"
.ipov_dlg.main.cb_index.setvalue   fgt  
.ipov_dlg.main.vn_y.setvalue   exppc  
.ipov_dlg.main.vn_hs.setvalue  size 
.ipov_dlg.main.vn_gr.setvalue  gse 
.ipov_dlg.main..rb_r1.seton 
.ipov_dlg.main.cb_pl1.setvalue mean 
.ipov_dlg.main.prop1.setvalue 50 
.ipov_dlg.main.cb_rela.setvalue  
.ipov_dlg.main.ed_al.setvalue    1  
.ipov_dlg.confop.sp_level.setvalue  95  
.ipov_dlg.resop.sp_dec1.setvalue 6 
.ipov_dlg.resop.sp_dec2.setvalue 6  
end


cap program drop ex_ipov_03
program ex_ipov_03
sysuse bkf98I, replace
ipov exppc, alpha(1) hsize(size) hgroup(gse) index(fgt) opl(mean) prop(50) rel(group) inisave(example3)
end



cap program drop ex_ipov_db_03
program ex_ipov_db_03
sysuse bkf98I, replace
discard
db ipov
.ipov_dlg.main.dbsamex.setvalue "example2"
.ipov_dlg.main.cb_index.setvalue   fgt  
.ipov_dlg.main.vn_y.setvalue   exppc  
.ipov_dlg.main.vn_hs.setvalue  size 
.ipov_dlg.main.vn_gr.setvalue  gse 
.ipov_dlg.main..rb_r1.seton 
.ipov_dlg.main.cb_pl1.setvalue mean 
.ipov_dlg.main.prop1.setvalue 50 
.ipov_dlg.main.cb_rela.setvalue group
.ipov_dlg.main.ed_al.setvalue    1  
.ipov_dlg.confop.sp_level.setvalue  95  
.ipov_dlg.resop.sp_dec1.setvalue 6 
.ipov_dlg.resop.sp_dec2.setvalue 6   
end






cap program drop ex_dipov_01
program ex_dipov_01
sysuse bkf98I, replace
dipov exppc exppc, hsize1(size) cond1(sex==1) hsize2(size) cond2(sex==2) pline1(60000) pline2(60000) alpha(0) inisave(myexample) index(fgt)
end

cap program drop ex_dipov_db_01
program ex_dipov_db_01
sysuse bkf98I, replace
discard
db dipov
.dipov_dlg.main.dbsamex.setvalue "myexample"
.dipov_dlg.main.cb_index.setvalue   fgt  
.dipov_dlg.main.vn_y_d1.setvalue   exppc  
.dipov_dlg.main.vn_hhs_d1.setvalue  size 
.dipov_dlg.main.chk_cd1.seton 
.dipov_dlg.main.ed_d1c1.setvalue "sex==1"
.dipov_dlg.main.vn_y_d2.setvalue   exppc 
.dipov_dlg.main.vn_hhs_d2.setvalue  size 
.dipov_dlg.main.chk_cd2.seton 
.dipov_dlg.main.ed_d2c1.setvalue "sex==2"
.dipov_dlg.main.rb_a1.seton  
.dipov_dlg.main.vn_pl1.setvalue   60000  
.dipov_dlg.main.rb_a2.seton  
.dipov_dlg.main.vn_pl2.setvalue   60000  
.dipov_dlg.main.ed_al.setvalue    0  
.dipov_dlg.confop.sp_level.setvalue  95 
end

cap program drop ex_dipov_02
program ex_dipov_02
sysuse bkf94I, replace
save file_1994, replace
sysuse bkf98I, replace
dipov exppc exppc, file1(file_1994.dta) hsize1(size) hsize2(size) pline1(60000) pline2(pline) hgroup(sex zone gse) alpha(0) xfil(example.xlsx) xshe(Table 01) inisave(myexample) index(fgt)
end

cap program drop ex_dipov_db_02
program ex_dipov_db_02
sysuse bkf94I, replace
save file_1994, replace
sysuse bkf98I, replace
discard
db dipov
.dipov_dlg.main.dbsamex.setvalue "myexample"
.dipov_dlg.main.cb_index.setvalue   fgt  
.dipov_dlg.main.vn_gr.setvalue sex zone gse  
.dipov_dlg.main.ed_gr.setvalue sex zone gse
.dipov_dlg.main.fi_d1.setvalue 2 
.dipov_dlg.isLoading1.setfalse 
.dipov_dlg.main.file_d1.setvalue "file_1994.dta"
.dipov_dlg.isLoading1.setfalse  
 GetLevels_DB  file_1994.dta , mia(en_y_d1  en_hhs_d1 en_pl1) ndb(dipov) 
.dipov_dlg.main.en_y_d1.setvalue   exppc 
.dipov_dlg.main.en_hhs_d1.setvalue  size 
.dipov_dlg.main.ed_d1c1.setvalue ""
.dipov_dlg.main.ed_gr.setvalue   
.dipov_dlg.main.vn_y_d2.setvalue   exppc 
.dipov_dlg.main.vn_hhs_d2.setvalue  size 
.dipov_dlg.main.ed_d2c1.setvalue ""
.dipov_dlg.main.rb_a1.seton  
.dipov_dlg.main.en_pl1.setvalue  60000 
.dipov_dlg.main.rb_a2.seton  
.dipov_dlg.main.vn_pl2.setvalue   pline  
.dipov_dlg.main.ed_al.setvalue    0  
.dipov_dlg.confop.sp_level.setvalue  95  
.dipov_dlg.resop.sp_dec1.setvalue 4  
.dipov_dlg.resop.sp_dec1.setvalue 4  
.dipov_dlg.resop.fnamex.setvalue example.xlsx  
.dipov_dlg.resop.ck_xls.seton  
.dipov_dlg.resop.ed_she.setvalue Table 01   
end


/* INEQUALITY EXAMPLES*/

cap program drop ex_ineq_01
program ex_ineq_01
sysuse bkf98I, replace
ineq exppc, hsize(size) hgroup(gse sex) index(gini) inisave(myexample)
end

sysuse bkf98I


cap program drop ex_ineq_db_01
program ex_ineq_db_01
sysuse bkf98I, replace
discard
db ineq
.ineq_dlg.main.dbsamex.setvalue "myexample"
.ineq_dlg.main.cb_index.setvalue   gini  
.ineq_dlg.main.vn_y.setvalue   exppc  
.ineq_dlg.main.vn_hs.setvalue  size 
.ineq_dlg.main.vn_gr.setvalue  gse sex
.ineq_dlg.main.edt_index5.setvalue .5   
.ineq_dlg.main.edt_index6.setvalue  1  
.ineq_dlg.confop.sp_level.setvalue  95  
.ineq_dlg.resop.sp_dec1.setvalue 6 
.ineq_dlg.resop.sp_dec2.setvalue 6   
end

cap program drop ex_ineq_02
program ex_ineq_02
sysuse bkf98I, replace
ineq exppc, hsize(size) hgroup(gse) index(atk) inisave(myexample)
end



cap program drop ex_ineq_db_02
program ex_ineq_db_02
sysuse bkf98I, replace 
discard
db ineq
.ineq_dlg.main.dbsamex.setvalue "myexample"
.ineq_dlg.main.cb_index.setvalue   atk  
.ineq_dlg.main.vn_y.setvalue   exppc  
.ineq_dlg.main.vn_hs.setvalue  size 
.ineq_dlg.main.vn_gr.setvalue  gse sex
.ineq_dlg.main.edt_index5.setvalue .5   
.ineq_dlg.main.edt_index6.setvalue  1  
.ineq_dlg.confop.sp_level.setvalue  95  
.ineq_dlg.resop.sp_dec1.setvalue 6 
.ineq_dlg.resop.sp_dec2.setvalue 6 
end




cap program drop ex_dineq_01
program ex_dineq_01
sysuse bkf94I,  replace
save file_1994, replace
sysuse bkf98I,  replace
save file_1998, replace
dineq exppc exppc, file1(file_1994) hsize1(size) file2(file_1998) hsize2(size) test(0) inisave(myexample) index(gini) hgroup(gse sex)
end



cap program drop ex_dineq_db_01
program ex_dineq_db_01
sysuse bkf94I,  replace
save file_1994, replace
sysuse bkf98I,  replace
save file_1998, replace
discard
db dineq
.dineq_dlg.main.dbsamex.setvalue "myexample"
.dineq_dlg.main.cb_index.setvalue   gini  
.dineq_dlg.main.fi_d1.setvalue 2 
.dineq_dlg.isLoading1.setfalse 
.dineq_dlg.main.file_d1.setvalue "file_1994"
.dineq_dlg.isLoading1.setfalse  
 GetLevels_DB  file_1994 , mia(en_y_d1  en_hhs_d1 en_rank_d1) ndb(dineq) 
.dineq_dlg.main.en_y_d1.setvalue   exppc 
.dineq_dlg.main.en_hhs_d1.setvalue  size 
.dineq_dlg.main.ed_d1c1.setvalue ""
.dineq_dlg.main.fi_d2.setvalue 2 
.dineq_dlg.isLoading2.setfalse 
.dineq_dlg.main.file_d2.setvalue "file_1998"
.dineq_dlg.isLoading2.setfalse  
 GetLevels_DB  file_1998 , mia(en_y_d2  en_hhs_d2 en_rank_d2) ndb(dineq) 
.dineq_dlg.main.en_y_d2.setvalue   exppc 
.dineq_dlg.main.en_hhs_d2.setvalue  size 
.dineq_dlg.main.ed_d2c1.setvalue ""
.dineq_dlg.main.edt_index5.setvalue .5   
.dineq_dlg.main.edt_index6.setvalue  1  
.dineq_dlg.main.vn_gr.setvalue  gse sex
.dineq_dlg.main.ed_gr.setvalue  gse sex
.dineq_dlg.confop.sp_level.setvalue  95  
.dineq_dlg.confop.ck_test.seton  
.dineq_dlg.confop.en_test.setvalue 0 
end

cap program drop ex_dineq_02
program ex_dineq_02
sysuse bkf98I, replace
dineq exppc exppc, hsize1(size) cond1(sex==1) hsize2(size) cond2(sex==2) theta(0) test(0) inisave(myexample) index(entropy)
end



cap program drop ex_dineq_db_02
program ex_dineq_db_02
sysuse bkf98I, replace 
discard
db dineq
.dineq_dlg.main.dbsamex.setvalue "myexample"
.dineq_dlg.main.cb_index.setvalue   entropy  
.dineq_dlg.main.vn_y_d1.setvalue   exppc  
.dineq_dlg.main.vn_hhs_d1.setvalue  size 
.dineq_dlg.main.chk_cd1.seton 
.dineq_dlg.main.ed_d1c1.setvalue "sex==1"
.dineq_dlg.main.vn_y_d2.setvalue   exppc 
.dineq_dlg.main.vn_hhs_d2.setvalue  size 
.dineq_dlg.main.chk_cd2.seton 
.dineq_dlg.main.ed_d2c1.setvalue "sex==2"
.dineq_dlg.main.edt_index5.setvalue .5   
.dineq_dlg.main.edt_index6.setvalue  0  
.dineq_dlg.confop.sp_level.setvalue  95  
.dineq_dlg.confop.ck_test.seton  
.dineq_dlg.confop.en_test.setvalue 0 
end




/* POLARISATION EXAMPLES*/

cap program drop ex_ipola_01
program ex_ipola_01
sysuse bkf98I, replace
ipola exppc, hsize(size) hgroup(zone) index(der) inisave(myexample) alpha(0.5) 
end

sysuse bkf98I


cap program drop ex_ipola_db_01
program ex_ipola_db_01
sysuse bkf98I, replace
discard
db ipola
.ipola_dlg.main.dbsamex.setvalue "myexample"
.ipola_dlg.main.cb_index.setvalue   der  
.ipola_dlg.main.vn_y.setvalue   exppc  
.ipola_dlg.main.vn_hs.setvalue  size 
.ipola_dlg.main.vn_gr.setvalue  zone 
.ipola_dlg.main.ed_al1.setvalue  .5 
.ipola_dlg.confop.sp_level.setvalue  95  
.ipola_dlg.resop.sp_dec.setvalue 6 
end

cap program drop ex_ipola_02
program ex_ipola_02
sysuse bkf98I, replace
ipola exppc, hsize(size) hgroup(gse) index(fw) inisave(myexample) 
end



cap program drop ex_ipola_db_02
program ex_ipola_db_02
sysuse bkf98I, replace 
discard
db ipola
.ipola_dlg.main.dbsamex.setvalue "myexample"
.ipola_dlg.main.cb_index.setvalue   fw  
.ipola_dlg.main.vn_y.setvalue   exppc  
.ipola_dlg.main.vn_hs.setvalue  size 
.ipola_dlg.main.vn_gr.setvalue  gse 
.ipola_dlg.confop.sp_level.setvalue  95  
.ipola_dlg.resop.sp_dec.setvalue 6  
 
end




cap program drop ex_dipola_01
program ex_dipola_01
sysuse bkf94I,  replace
save file_1994, replace
sysuse bkf98I,  replace
save file_1998, replace
dipola exppc exppc, file1(file_1994) hsize1(size) file2(file_1998) hsize2(size) test(0) inisave(myexample) index(der)
end



cap program drop ex_dipola_db_01
program ex_dipola_db_01
sysuse bkf94I,  replace
save file_1994, replace
sysuse bkf98I,  replace
save file_1998, replace
discard
db dipola
.dipola_dlg.main.dbsamex.setvalue "myexample"
.dipola_dlg.main.cb_index.setvalue   der  
.dipola_dlg.main.fi_d1.setvalue 2 
.dipola_dlg.isLoading1.setfalse 
.dipola_dlg.main.file_d1.setvalue "file_1994"
.dipola_dlg.isLoading1.setfalse  
 GetLevels_DB  file_1994 , mia(en_y_d1  en_hhs_d1) ndb(dipola) 
.dipola_dlg.main.en_y_d1.setvalue   exppc 
.dipola_dlg.main.en_hhs_d1.setvalue  size 
.dipola_dlg.main.ed_d1c1.setvalue ""
.dipola_dlg.main.fi_d2.setvalue 2 
.dipola_dlg.isLoading2.setfalse 
.dipola_dlg.main.file_d2.setvalue "file_1998"
.dipola_dlg.isLoading2.setfalse  
 GetLevels_DB  file_1998 , mia(en_y_d2  en_hhs_d2) ndb(dipola) 
.dipola_dlg.main.en_y_d2.setvalue   exppc 
.dipola_dlg.main.en_hhs_d2.setvalue  size 
.dipola_dlg.main.ed_d2c1.setvalue ""
.dipola_dlg.confop.en_test.setvalue 0 
.dipola_dlg.confop.ck_test.seton 
end

cap program drop ex_dipola_02
program ex_dipola_02
sysuse bkf98I, replace
dipola exppc exppc, hsize1(size) cond1(sex==1) hsize2(size) cond2(sex==2) test(0) inisave(myexample) index(fw) 
end



cap program drop ex_dipola_db_02
program ex_dipola_db_02
sysuse bkf98I, replace 
discard
db dipola
.dipola_dlg.main.dbsamex.setvalue "myexample"
.dipola_dlg.main.cb_index.setvalue   fw  
.dipola_dlg.main.vn_y_d1.setvalue   exppc  
.dipola_dlg.main.vn_hhs_d1.setvalue  size 
.dipola_dlg.main.chk_cd1.seton 
.dipola_dlg.main.ed_d1c1.setvalue "sex==1"
.dipola_dlg.main.vn_y_d2.setvalue   exppc 
.dipola_dlg.main.vn_hhs_d2.setvalue  size 
.dipola_dlg.main.chk_cd2.seton 
.dipola_dlg.main.ed_d2c1.setvalue "sex==2"
.dipola_dlg.confop.sp_level.setvalue  97 
.dipola_dlg.confop.ck_test.seton 
.dipola_dlg.confop.en_test.setvalue 0 
end

/* EXAMPLES OF BIAN */

cap program drop ex_bian_01
program ex_bian_01
sysuse perede94I, clear
bian exppc, mainlab(Public Education) approach(1) frq1(frq_prim) sz1(el_prim) lbs1(Primary) sz2(el_sec) frq2(frq_sec) lbs2(Secondary)
end

cap program drop ex_bian_db_01
program ex_bian_db_01
sysuse perede94I, clear
discard
db bian
.bian_dlg.main.cb_sectors.setvalue 2
.bian_dlg.main.vn_stliv.setvalue exppc
.bian_dlg.main.ed_pubser.setvalue "Public Education"
.bian_dlg.main.cb_bi_apr.setvalue 1
.bian_dlg.main.vn_fr1.setvalue frq_prim
.bian_dlg.main.vn_sz1.setvalue el_prim
.bian_dlg.main.ed_lbs1.setvalue Primary
.bian_dlg.main.vn_sz2.setvalue el_sec
.bian_dlg.main.vn_fr2.setvalue frq_sec
.bian_dlg.main.ed_lbs2.setvalue Secondary
end

cap program drop ex_bian_02
program ex_bian_02
sysuse perede94I, clear
bian exppc, mainlab(Education) approach(2) frq1(frq_prim) sz1(el_prim) din1(pri_pub_exp) lbs1(Primary) sz2(el_sec) frq2(frq_sec) din2(sec_pub_exp) lbs2(Secondary)
end

cap program drop ex_bian_db_02
program ex_bian_db_02
sysuse perede94I, clear
discard
db bian
.bian_dlg.main.cb_sectors.setvalue 2
.bian_dlg.main.vn_stliv.setvalue exppc
.bian_dlg.main.ed_pubser.setvalue Education
.bian_dlg.main.cb_bi_apr.setvalue 2
.bian_dlg.main.vn_fr1.setvalue frq_prim
.bian_dlg.main.vn_sz1.setvalue el_prim
.bian_dlg.main.vn_din1.setvalue pri_pub_exp
.bian_dlg.main.ed_lbs1.setvalue Primary
.bian_dlg.main.vn_sz2.setvalue el_sec
.bian_dlg.main.vn_fr2.setvalue frq_sec
.bian_dlg.main.vn_din2.setvalue sec_pub_exp
.bian_dlg.main.ed_lbs2.setvalue Secondary
end

cap program drop ex_bian_03
program ex_bian_03
sysuse perede94I, clear
bian exppc, mainlab(Education) approach(2) frq1(frq_prim) sz1(el_prim) din1(pri_pub_exp) lbs1(Primary) sz2(el_sec) frq2(frq_sec) din2(sec_pub_exp) lbs2(Secondary) hsize(size) dste(1) dgra(1 4) dci(yes)
end

cap program drop ex_bian_db_03
program ex_bian_db_03
sysuse perede94I, clear
discard
db bian
.bian_dlg.main.cb_sectors.setvalue 2
.bian_dlg.main.vn_stliv.setvalue exppc
.bian_dlg.main.ed_pubser.setvalue Education
.bian_dlg.main.cb_bi_apr.setvalue 2
.bian_dlg.main.vn_fr1.setvalue frq_prim
.bian_dlg.main.vn_sz1.setvalue el_prim
.bian_dlg.main.vn_din1.setvalue pri_pub_exp
.bian_dlg.main.ed_lbs1.setvalue Primary
.bian_dlg.main.vn_sz2.setvalue el_sec
.bian_dlg.main.vn_fr2.setvalue frq_sec
.bian_dlg.main.vn_din2.setvalue sec_pub_exp
.bian_dlg.main.ed_lbs2.setvalue Secondary
.bian_dlg.res.rad_bu1.seton
.bian_dlg.res.vn_hs.setvalue size
.bian_dlg.res.chk_ste.seton
.bian_dlg.res.ck_g1.seton
.bian_dlg.res.ck_g4.seton
.bian_dlg.res.ck_dci.seton
end


/* EXAMPLES OF IMBI */

cap program drop ex_imbi_01
program ex_imbi_01
sysuse imbi_data, clear
imbi u_pri e_pri, welfare(pcexpdr) hregion(state) appr(aq)
end

cap program drop ex_imbi_db_01
program ex_imbi_db_01
sysuse imbi_data, clear
discard
db imbi
.imbi_dlg.main.v_var3.setvalue u_pri
.imbi_dlg.main.v_var2.setvalue e_pri
.imbi_dlg.main.v_var1.setvalue pcexpdr
.imbi_dlg.main.v_var4.setvalue state
.imbi_dlg.main.cb_appr.setvalue aq
end

cap program drop ex_imbi_02
program ex_imbi_02
sysuse imbi_data, clear
imbi u_pri e_pri, welfare(pcexpdr) hregion(state) appr(aq) dste(1) dgra(1 2) dci(yes)
end

cap program drop ex_imbi_db_02
program ex_imbi_db_02
sysuse imbi_data, clear
discard
db imbi
.imbi_dlg.main.v_var3.setvalue u_pri
.imbi_dlg.main.v_var2.setvalue e_pri
.imbi_dlg.main.v_var1.setvalue pcexpdr
.imbi_dlg.main.v_var4.setvalue state
.imbi_dlg.main.cb_appr.setvalue aq
.imbi_dlg.resop.chk_ste.seton
.imbi_dlg.resop.ck_g1.seton
.imbi_dlg.resop.ck_g2.seton
.imbi_dlg.resop.ck_dci.seton
end

cap program drop ex_imbi_03
program ex_imbi_03
sysuse imbi_data, clear
imbi u_pri e_pri, welfare(pcexpdr) hregion(state) min(0.7) max(0.9) band(0.1) appr(dlle)
end

cap program drop ex_imbi_db_03
program ex_imbi_db_03
sysuse imbi_data, clear
discard
db imbi
.imbi_dlg.main.v_var3.setvalue u_pri
.imbi_dlg.main.v_var2.setvalue e_pri
.imbi_dlg.main.v_var1.setvalue pcexpdr
.imbi_dlg.main.v_var4.setvalue state
.imbi_dlg.main.ed_min.setvalue 0.7
.imbi_dlg.main.ed_max.setvalue 0.9
.imbi_dlg.main.ck_width.setoff
.imbi_dlg.main.en_width.setvalue 0.1
.imbi_dlg.main.cb_appr.setvalue dlle
end


/* EXAMPLES OF DENTROPYG */

cap program drop ex_dentropyg_01
program ex_dentropyg_01
sysuse bkf98I, clear
dentropyg exppc, hgroup(gse) hsize(size) theta(0)
end

cap program drop ex_dentropyg_db_01
program ex_dentropyg_db_01
sysuse bkf98I, clear
discard
db dentropyg
.dentropyg_dlg.main.vn_y.setvalue exppc
.dentropyg_dlg.main.vn_gr.setvalue gse
.dentropyg_dlg.main.vn_hs.setvalue size
.dentropyg_dlg.main.ed_theta.setvalue 0
end

cap program drop ex_dentropyg_02
program ex_dentropyg_02
sysuse bkf94I, clear
dentropyg exppc, hgroup(zone) hsize(size) theta(0) dgra(1)
end

cap program drop ex_dentropyg_db_02
program ex_dentropyg_db_02
sysuse bkf94I, clear
discard
db dentropyg
.dentropyg_dlg.main.vn_y.setvalue exppc
.dentropyg_dlg.main.vn_gr.setvalue zone
.dentropyg_dlg.main.vn_hs.setvalue size
.dentropyg_dlg.main.ed_theta.setvalue 0
.dentropyg_dlg.gra.ck_gr.seton
.dentropyg_dlg.gra.cb_gt.setvalue 1
end


/* EXAMPLES OF DFGTG */

cap program drop ex_dfgtg_01
program ex_dfgtg_01
sysuse bkf98I, clear
dfgtg exppc, hgroup(gse) hsize(size) alpha(0) pline(pline)
end

cap program drop ex_dfgtg_db_01
program ex_dfgtg_db_01
sysuse bkf98I, clear
discard
db dfgtg
.dfgtg_dlg.main.vn_y.setvalue exppc
.dfgtg_dlg.main.vn_gr.setvalue gse
.dfgtg_dlg.main.vn_hs.setvalue size
.dfgtg_dlg.main.ed_al.setvalue 0
.dfgtg_dlg.main.vn_pl.setvalue pline
end

cap program drop ex_dfgtg_02
program ex_dfgtg_02
sysuse bkf94I, clear
dfgtg exppc, hgroup(gse) hsize(size) alpha(1) pline(41099) dgra(5)
end

cap program drop ex_dfgtg_db_02
program ex_dfgtg_db_02
sysuse bkf94I, clear
discard
db dfgtg
.dfgtg_dlg.main.vn_y.setvalue exppc
.dfgtg_dlg.main.vn_gr.setvalue gse
.dfgtg_dlg.main.vn_hs.setvalue size
.dfgtg_dlg.main.ed_al.setvalue 1
.dfgtg_dlg.main.vn_pl.setvalue 41099
.dfgtg_dlg.gra.ck_gr.seton
.dfgtg_dlg.gra.cb_gt.setvalue 5
end


/* EXAMPLES OF DFGTG2D */

cap program drop ex_dfgtg2d_01
program ex_dfgtg2d_01
sysuse bkf94I, clear
save file_1994, replace
sysuse bkf98I, clear
save file_1998, replace
dfgtg2d exppc exppcz, file1(file_1994.dta) hsize1(size) file2(file_1998.dta) hsize2(size) alpha(0) pline(40000) hgroup(sex) ref(0)
end

cap program drop ex_dfgtg2d_db_01
program ex_dfgtg2d_db_01
sysuse bkf94I, clear
save file_1994, replace
sysuse bkf98I, clear
save file_1998, replace
discard
db dfgtg2d
.dfgtg2d_dlg.isLoading1.setfalse
.dfgtg2d_dlg.isLoading2.setfalse
.dfgtg2d_dlg.main.fi_d1.setvalue 2
.dfgtg2d_dlg.main.fi_d2.setvalue 2
.dfgtg2d_dlg.main.file_d1.setvalue file_1994.dta
GetLevels_DB file_1994.dta , mia(en_y_d1  en_hhs_d1) ndb(dfgtg2d) gro(en_gr_d1)
.dfgtg2d_dlg.main.file_d2.setvalue file_1998.dta
GetLevels_DB file_1998.dta , mia(en_y_d2  en_hhs_d2) ndb(dfgtg2d) gro(en_gr_d1)
.dfgtg2d_dlg.main.en_y_d1.setvalue exppc
.dfgtg2d_dlg.main.en_y_d2.setvalue exppcz
.dfgtg2d_dlg.main.en_hhs_d1.setvalue size
.dfgtg2d_dlg.main.en_hhs_d2.setvalue size
.dfgtg2d_dlg.main.ed_al.setvalue 0
.dfgtg2d_dlg.main.ed_pl.setvalue 40000
.dfgtg2d_dlg.main.en_gr_d1.setvalue sex
.dfgtg2d_dlg.main.cb_ref.setvalue 0
.dfgtg2d_dlg.isLoading1.settrue
.dfgtg2d_dlg.isLoading2.settrue
end

cap program drop ex_dfgtg2d_02
program ex_dfgtg2d_02
sysuse bkf94I, clear
save file_1994, replace
sysuse bkf98I, clear
save file_1998, replace
dfgtg2d exppc exppcz, file1(file_1994.dta) hsize1(size) file2(file_1998.dta) hsize2(size) alpha(0) pline(41099) hgroup(zone) ref(0) dgra(1)
end

cap program drop ex_dfgtg2d_db_02
program ex_dfgtg2d_db_02
sysuse bkf94I, clear
save file_1994, replace
sysuse bkf98I, clear
save file_1998, replace
discard
db dfgtg2d
.dfgtg2d_dlg.isLoading1.setfalse
.dfgtg2d_dlg.isLoading2.setfalse
.dfgtg2d_dlg.main.fi_d1.setvalue 2
.dfgtg2d_dlg.main.fi_d2.setvalue 2
.dfgtg2d_dlg.main.file_d1.setvalue file_1994.dta
GetLevels_DB file_1994.dta , mia(en_y_d1  en_hhs_d1) ndb(dfgtg2d) gro(en_gr_d1)
.dfgtg2d_dlg.main.file_d2.setvalue file_1998.dta
GetLevels_DB file_1998.dta , mia(en_y_d2  en_hhs_d2) ndb(dfgtg2d) gro(en_gr_d1)
.dfgtg2d_dlg.main.en_y_d1.setvalue exppc
.dfgtg2d_dlg.main.en_y_d2.setvalue exppcz
.dfgtg2d_dlg.main.en_hhs_d1.setvalue size
.dfgtg2d_dlg.main.en_hhs_d2.setvalue size
.dfgtg2d_dlg.main.ed_al.setvalue 0
.dfgtg2d_dlg.main.ed_pl.setvalue 41099
.dfgtg2d_dlg.main.en_gr_d1.setvalue zone
.dfgtg2d_dlg.main.cb_ref.setvalue 0
.dfgtg2d_dlg.gra.ck_gr.seton
.dfgtg2d_dlg.isLoading1.settrue
.dfgtg2d_dlg.isLoading2.settrue
end


/* EXAMPLES OF DFGTGR */

cap program drop ex_dfgtgr_01
program ex_dfgtgr_01
sysuse bkf94I, clear
save   data94, replace
sysuse bkf98I, clear
save   data98, replace
dfgtgr exppc exppc, pline(80000) file1(data94) hsize1(size) file2(data98) hsize2(size) alpha(1)
end

cap program drop ex_dfgtgr_db_01
program ex_dfgtgr_db_01
sysuse bkf94I, clear
save   data94, replace
sysuse bkf98I, clear
save   data98, replace
discard
db dfgtgr
.dfgtgr_dlg.isLoading1.setfalse
.dfgtgr_dlg.isLoading2.setfalse
.dfgtgr_dlg.main.fi_d1.setvalue 2
.dfgtgr_dlg.main.fi_d2.setvalue 2
.dfgtgr_dlg.main.file_d1.setvalue data94
GetLevels_DB data94 , mia(en_y_d1  en_hhs_d1) ndb(dfgtgr)
.dfgtgr_dlg.main.file_d2.setvalue data98
GetLevels_DB data98 , mia(en_y_d2  en_hhs_d2) ndb(dfgtgr)
.dfgtgr_dlg.main.en_y_d1.setvalue exppc
.dfgtgr_dlg.main.en_y_d2.setvalue exppc
.dfgtgr_dlg.main.ed_pl.setvalue 80000
.dfgtgr_dlg.main.en_hhs_d1.setvalue size
.dfgtgr_dlg.main.en_hhs_d2.setvalue size
.dfgtgr_dlg.main.ed_al.setvalue 1
.dfgtgr_dlg.isLoading1.settrue
.dfgtgr_dlg.isLoading2.settrue
end

cap program drop ex_dfgtgr_02
program ex_dfgtgr_02
sysuse bkf94I, clear
save   data94, replace
sysuse bkf98I, clear
save   data98, replace
dfgtgr exppc exppcz, pline(41099) file1(data94) hsize1(size) file2(data98) hsize2(size) dgra(1)
end

cap program drop ex_dfgtgr_db_02
program ex_dfgtgr_db_02
sysuse bkf94I, clear
save   data94, replace
sysuse bkf98I, clear
save   data98, replace
discard
db dfgtgr
.dfgtgr_dlg.isLoading1.setfalse
.dfgtgr_dlg.isLoading2.setfalse
.dfgtgr_dlg.main.fi_d1.setvalue 2
.dfgtgr_dlg.main.fi_d2.setvalue 2
.dfgtgr_dlg.main.file_d1.setvalue data94
GetLevels_DB data94 , mia(en_y_d1  en_hhs_d1) ndb(dfgtgr)
.dfgtgr_dlg.main.file_d2.setvalue data98
GetLevels_DB data98 , mia(en_y_d2  en_hhs_d2) ndb(dfgtgr)
.dfgtgr_dlg.main.en_y_d1.setvalue exppc
.dfgtgr_dlg.main.en_y_d2.setvalue exppcz
.dfgtgr_dlg.main.ed_pl.setvalue 41099
.dfgtgr_dlg.main.en_hhs_d1.setvalue size
.dfgtgr_dlg.main.en_hhs_d2.setvalue size
.dfgtgr_dlg.gra.ck_gr.seton
.dfgtgr_dlg.isLoading1.settrue
.dfgtgr_dlg.isLoading2.settrue
end


/* EXAMPLES OF DFGTS */

cap program drop ex_dfgts_01
program ex_dfgts_01
sysuse Nigeria_2004I, clear
dfgts source1-source6, hsize(hhsize) alpha(0) pline(10000)
end

cap program drop ex_dfgts_db_01
program ex_dfgts_db_01
sysuse Nigeria_2004I, clear
discard
db dfgts
.dfgts_dlg.main.vl_list.setvalue source1-source6
.dfgts_dlg.main.vn_hs.setvalue hhsize
.dfgts_dlg.main.ed_al.setvalue 0
.dfgts_dlg.main.vn_pl.setvalue 10000
end

cap program drop ex_dfgts_02
program ex_dfgts_02
sysuse Nigeria_2004I, clear
dfgts source1-source6, hsize(hhsize) alpha(0) pline(15000) dgra(5)
end

cap program drop ex_dfgts_db_02
program ex_dfgts_db_02
sysuse Nigeria_2004I, clear
discard
db dfgts
.dfgts_dlg.main.vl_list.setvalue source1-source6
.dfgts_dlg.main.vn_hs.setvalue hhsize
.dfgts_dlg.main.ed_al.setvalue 0
.dfgts_dlg.main.vn_pl.setvalue 15000
.dfgts_dlg.gra.ck_gr.seton
.dfgts_dlg.gra.cb_gt.setvalue 5
end


/* EXAMPLES OF DIGINIG */

cap program drop ex_diginig_01
program ex_diginig_01
sysuse bkf98I, clear
diginig exppc, hgroup(gse) hsize(size) dec(4)
end

cap program drop ex_diginig_db_01
program ex_diginig_db_01
sysuse bkf98I, clear
discard
db diginig
.diginig_dlg.main.vn_y.setvalue exppc
.diginig_dlg.main.vn_gr.setvalue gse
.diginig_dlg.main.vn_hs.setvalue size
.diginig_dlg.resop.sp_dec.setvalue 4
end

cap program drop ex_diginig_02
program ex_diginig_02
sysuse bkf94I, clear
diginig exppc, hgroup(zone) hsize(size) dgra(4)
end

cap program drop ex_diginig_db_02
program ex_diginig_db_02
sysuse bkf94I, clear
discard
db diginig
.diginig_dlg.main.vn_y.setvalue exppc
.diginig_dlg.main.vn_gr.setvalue zone
.diginig_dlg.main.vn_hs.setvalue size
.diginig_dlg.gra.ck_gr.seton
.diginig_dlg.gra.cb_gt.setvalue 4
end


/* EXAMPLES OF DIGINIS */

cap program drop ex_diginis_01
program ex_diginis_01
sysuse Nigeria_2004I, clear
diginis source1 source2 source3, hsize(hhsize)
end

cap program drop ex_diginis_db_01
program ex_diginis_db_01
sysuse Nigeria_2004I, clear
discard
db diginis
.diginis_dlg.main.vl_list.setvalue "source1 source2 source3"
.diginis_dlg.main.vn_hs.setvalue hhsize
end

cap program drop ex_diginis_02
program ex_diginis_02
sysuse Nigeria_2004I, clear
diginis source1 source2 source3, hsize(hhsize) appr(sha)
end

cap program drop ex_diginis_db_02
program ex_diginis_db_02
sysuse Nigeria_2004I, clear
discard
db diginis
.diginis_dlg.main.vl_list.setvalue "source1 source2 source3"
.diginis_dlg.main.vn_hs.setvalue hhsize
.diginis_dlg.main.cb_appr.setvalue sha
end

cap program drop ex_diginis_03
program ex_diginis_03
sysuse Nigeria_2004I, clear
diginis source1-source6, hsize(hhsize) dgra(1)
end

cap program drop ex_diginis_db_03
program ex_diginis_db_03
sysuse Nigeria_2004I, clear
discard
db diginis
.diginis_dlg.main.vl_list.setvalue source1-source6
.diginis_dlg.main.vn_hs.setvalue hhsize
.diginis_dlg.gra.ck_gr.seton
.diginis_dlg.gra.cb_gt.setvalue 1
end


/* EXAMPLES OF DMDAFG */

cap program drop ex_dmdafg_01
program ex_dmdafg_01
sysuse targeting, clear
dmdafg tot98eq haz, hgroup(urban92) dcut(0.5) w1(0.5) pl1(1790) w2(0.5) pl2(8)
end

cap program drop ex_dmdafg_db_01
program ex_dmdafg_db_01
sysuse targeting, clear
discard
db dmdafg
.dmdafg_dlg.main.cb_dims.setvalue 2
.dmdafg_dlg.main.vn_dim1.setvalue tot98eq
.dmdafg_dlg.main.vn_dim2.setvalue haz
.dmdafg_dlg.main.vn_hhg.setvalue urban92
.dmdafg_dlg.main.ed_dcut.setvalue 0.5
.dmdafg_dlg.main.en_pr_w1.setvalue 0.5
.dmdafg_dlg.main.en_pl1.setvalue 1790
.dmdafg_dlg.main.en_pr_w2.setvalue 0.5
.dmdafg_dlg.main.en_pl2.setvalue 8
end

cap program drop ex_dmdafg_02
program ex_dmdafg_02
sysuse imdi_data, clear
dmdafg nsc_hab nsc_etu nsc_san, hsize(size) hgroup(area) dcut(2) pl1(1) pl2(1) pl3(1) dgra(1)
end

cap program drop ex_dmdafg_db_02
program ex_dmdafg_db_02
sysuse imdi_data, clear
discard
db dmdafg
.dmdafg_dlg.main.cb_dims.setvalue 3
.dmdafg_dlg.main.vn_dim1.setvalue nsc_hab
.dmdafg_dlg.main.vn_dim2.setvalue nsc_etu
.dmdafg_dlg.main.vn_dim3.setvalue nsc_san
.dmdafg_dlg.main.vn_hhs.setvalue size
.dmdafg_dlg.main.vn_hhg.setvalue area
.dmdafg_dlg.main.ed_dcut.setvalue 2
.dmdafg_dlg.main.en_pl1.setvalue 1
.dmdafg_dlg.main.en_pl2.setvalue 1
.dmdafg_dlg.main.en_pl3.setvalue 1
.dmdafg_dlg.gra.ck_gr.seton
.dmdafg_dlg.gra.cb_gt.setvalue 1
end


/* EXAMPLES OF DMDAFS */

cap program drop ex_dmdafs_01
program ex_dmdafs_01
sysuse targeting, clear
dmdafs tot98eq haz, dcut(0.5) pl1(1790) pl2(8)
end

cap program drop ex_dmdafs_db_01
program ex_dmdafs_db_01
sysuse targeting, clear
discard
db dmdafs
.dmdafs_dlg.main.cb_dims.setvalue 2
.dmdafs_dlg.main.vn_dim1.setvalue tot98eq
.dmdafs_dlg.main.vn_dim2.setvalue haz
.dmdafs_dlg.main.ed_dcut.setvalue 0.5
.dmdafs_dlg.main.en_pl1.setvalue 1790
.dmdafs_dlg.main.en_pl2.setvalue 8
end

cap program drop ex_dmdafs_02
program ex_dmdafs_02
sysuse imdi_data, clear
dmdafs nsc_hab nsc_etu nsc_san, hsize(size) dcut(2) pl1(1) pl2(1) pl3(1) dgra(1)
end

cap program drop ex_dmdafs_db_02
program ex_dmdafs_db_02
sysuse imdi_data, clear
discard
db dmdafs
.dmdafs_dlg.main.cb_dims.setvalue 3
.dmdafs_dlg.main.vn_dim1.setvalue nsc_hab
.dmdafs_dlg.main.vn_dim2.setvalue nsc_etu
.dmdafs_dlg.main.vn_dim3.setvalue nsc_san
.dmdafs_dlg.main.vn_hhs.setvalue size
.dmdafs_dlg.main.ed_dcut.setvalue 2
.dmdafs_dlg.main.en_pl1.setvalue 1
.dmdafs_dlg.main.en_pl2.setvalue 1
.dmdafs_dlg.main.en_pl3.setvalue 1
.dmdafs_dlg.gra.ck_gr.seton
.dmdafs_dlg.gra.cb_gt.setvalue 1
end


/* EXAMPLES OF DPOLAG */

cap program drop ex_dpolag_01
program ex_dpolag_01
sysuse bkf98I, clear
dpolag exppcz, hgroup(gse) hsize(size)
end

cap program drop ex_dpolag_db_01
program ex_dpolag_db_01
sysuse bkf98I, clear
discard
db dpolag
.dpolag_dlg.main.vn_y.setvalue exppcz
.dpolag_dlg.main.vn_gr.setvalue gse
.dpolag_dlg.main.vn_hs.setvalue size
end

cap program drop ex_dpolag_02
program ex_dpolag_02
sysuse bkf98I, clear
dpolag exppcz, hgroup(gse) hsize(size) dgra(1)
end

cap program drop ex_dpolag_db_02
program ex_dpolag_db_02
sysuse bkf98I, clear
discard
db dpolag
.dpolag_dlg.main.vn_y.setvalue exppcz
.dpolag_dlg.main.vn_gr.setvalue gse
.dpolag_dlg.main.vn_hs.setvalue size
.dpolag_dlg.gra.ck_gr.seton
.dpolag_dlg.gra.cb_gt.setvalue 1
end


/* EXAMPLES OF DPOLAS */

cap program drop ex_dpolas_01
program ex_dpolas_01
sysuse Nigeria_2004I, clear
dpolas source1-source6, hsize(hhsize)
end

cap program drop ex_dpolas_db_01
program ex_dpolas_db_01
sysuse Nigeria_2004I, clear
discard
db dpolas
.dpolas_dlg.main.vl_list.setvalue source1-source6
.dpolas_dlg.main.vn_hs.setvalue hhsize
end

cap program drop ex_dpolas_02
program ex_dpolas_02
sysuse Nigeria_2004I, clear
dpolas source1-source6, hsize(hhsize) dgra(1)
end

cap program drop ex_dpolas_db_02
program ex_dpolas_db_02
sysuse Nigeria_2004I, clear
discard
db dpolas
.dpolas_dlg.main.vl_list.setvalue source1-source6
.dpolas_dlg.main.vn_hs.setvalue hhsize
.dpolas_dlg.gra.ck_gr.seton
.dpolas_dlg.gra.cb_gt.setvalue 1
end


/* EXAMPLES OF DPROGRESS */

cap program drop ex_dprogress_01
program ex_dprogress_01
sysuse vat_source_mx_2012, clear
svyset _n [pweight=factor_hog]
dprogress iva1_eq iva2_eq iva3_eq iva4_eq iva5_eq iva6_eq iva7_eq iva8_eq iva9_eq iva10_eq, grossinc(Xeq_12) dste(0)
end

cap program drop ex_dprogress_db_01
program ex_dprogress_db_01
sysuse vat_source_mx_2012, clear
svyset _n [pweight=factor_hog]
discard
db dprogress
.dprogress_dlg.main.vl_list.setvalue "iva1_eq iva2_eq iva3_eq iva4_eq iva5_eq iva6_eq iva7_eq iva8_eq iva9_eq iva10_eq"
.dprogress_dlg.main.vn_ginc.setvalue Xeq_12
.dprogress_dlg.resop.chk_opd.setoff
end

cap program drop ex_dprogress_02
program ex_dprogress_02
sysuse vat_source_mx_2012, clear
svyset _n [pweight=factor_hog]
dprogress iva1_eq-iva10_eq, grossinc(Xeq_12) dgra(1)
end

cap program drop ex_dprogress_db_02
program ex_dprogress_db_02
sysuse vat_source_mx_2012, clear
svyset _n [pweight=factor_hog]
discard
db dprogress
.dprogress_dlg.main.vl_list.setvalue iva1_eq-iva10_eq
.dprogress_dlg.main.vn_ginc.setvalue Xeq_12
.dprogress_dlg.gra.ck_gr.seton
end


/* EXAMPLES OF DSINEQG */

cap program drop ex_dsineqg_01
program ex_dsineqg_01
sysuse bkf98I, clear
dsineqg exppcz, hgroup(gse) index(atk) epsilon(0.5) hsize(size)
end

cap program drop ex_dsineqg_db_01
program ex_dsineqg_db_01
sysuse bkf98I, clear
discard
db dsineqg
.dsineqg_dlg.main.vn_int.setvalue exppcz
.dsineqg_dlg.main.vn_hhg.setvalue gse
.dsineqg_dlg.main.cb_index.setvalue atk
.dsineqg_dlg.main.edt_op3.setvalue 0.5
.dsineqg_dlg.main.vn_hhs.setvalue size
end

cap program drop ex_dsineqg_02
program ex_dsineqg_02
sysuse bkf94I, clear
dsineqg exppc, hgroup(gse) hsize(size) index(gini) dgra(1)
end

cap program drop ex_dsineqg_db_02
program ex_dsineqg_db_02
sysuse bkf94I, clear
discard
db dsineqg
.dsineqg_dlg.main.vn_int.setvalue exppc
.dsineqg_dlg.main.vn_hhg.setvalue gse
.dsineqg_dlg.main.vn_hhs.setvalue size
.dsineqg_dlg.main.cb_index.setvalue gini
.dsineqg_dlg.gra.ck_gr.seton
.dsineqg_dlg.gra.cb_gt.setvalue 1
end


/* EXAMPLES OF DSINEQS */

cap program drop ex_dsineqs_01
program ex_dsineqs_01
sysuse Nigeria_2004I, clear
dsineqs source1 source2, hsize(hhsize)
end

cap program drop ex_dsineqs_db_01
program ex_dsineqs_db_01
sysuse Nigeria_2004I, clear
discard
db dsineqs
.dsineqs_dlg.main.vl_list.setvalue "source1 source2"
.dsineqs_dlg.main.vn_hs.setvalue hhsize
end

cap program drop ex_dsineqs_02
program ex_dsineqs_02
sysuse Nigeria_2004I, clear
dsineqs source1-source6, hsize(hhsize) index(gini) dgra(4)
end

cap program drop ex_dsineqs_db_02
program ex_dsineqs_db_02
sysuse Nigeria_2004I, clear
discard
db dsineqs
.dsineqs_dlg.main.vl_list.setvalue source1-source6
.dsineqs_dlg.main.vn_hs.setvalue hhsize
.dsineqs_dlg.main.cb_index.setvalue gini
.dsineqs_dlg.gra.ck_gr.seton
.dsineqs_dlg.gra.cb_gt.setvalue 4
end


/* EXAMPLES OF DTCPOV */

cap program drop ex_dtcpov_01
program ex_dtcpov_01
sysuse china_rur, clear
dtcpov pccon87 pccon89 pccon91 pccon93, pline(1.0) alpha(2.0) hsize(hs) dec(6)
end

cap program drop ex_dtcpov_db_01
program ex_dtcpov_db_01
sysuse china_rur, clear
discard
db dtcpov
.dtcpov_dlg.main.vl_var.setvalue "pccon87 pccon89 pccon91 pccon93"
.dtcpov_dlg.main.ed_pl.setvalue 1.0
.dtcpov_dlg.main.ed_al.setvalue 2.0
.dtcpov_dlg.main.vn_hhs.setvalue hs
.dtcpov_dlg.resop.sp_dec.setvalue 6
end

cap program drop ex_dtcpov_02
program ex_dtcpov_02
sysuse china_rur, clear
dtcpov pccon87 pccon89 pccon91 pccon93, pline(1.0) alpha(2.0) hsize(hs) dec(6) cbias(anal)
end

cap program drop ex_dtcpov_db_02
program ex_dtcpov_db_02
sysuse china_rur, clear
discard
db dtcpov
.dtcpov_dlg.main.vl_var.setvalue "pccon87 pccon89 pccon91 pccon93"
.dtcpov_dlg.main.ed_pl.setvalue 1.0
.dtcpov_dlg.main.ed_al.setvalue 2.0
.dtcpov_dlg.main.vn_hhs.setvalue hs
.dtcpov_dlg.resop.sp_dec.setvalue 6
.dtcpov_dlg.main.ck_bias.seton
.dtcpov_dlg.main.cb_bia.setvalue anal
end

cap program drop ex_dtcpov_03
program ex_dtcpov_03
sysuse china_rur, clear
dtcpov pccon87 pccon89 pccon91 pccon93, pline(1.0) alpha(2.0) hsize(hs) dec(6) cbias(boot) cens(yes) nrep(100)
end

cap program drop ex_dtcpov_db_03
program ex_dtcpov_db_03
sysuse china_rur, clear
discard
db dtcpov
.dtcpov_dlg.main.vl_var.setvalue "pccon87 pccon89 pccon91 pccon93"
.dtcpov_dlg.main.ed_pl.setvalue 1.0
.dtcpov_dlg.main.ed_al.setvalue 2.0
.dtcpov_dlg.main.vn_hhs.setvalue hs
.dtcpov_dlg.resop.sp_dec.setvalue 6
.dtcpov_dlg.main.ck_bias.seton
.dtcpov_dlg.main.cb_bia.setvalue boot
.dtcpov_dlg.main.cens_appr.seton
.dtcpov_dlg.main.nrep.setvalue 100
end


/* EXAMPLES OF RBDINEQ */

cap program drop ex_rbdineq_01
program ex_rbdineq_01
sysuse Nigeria_2004I, clear
rbdineq income i.zone i.sector hhsize, model(semilog) hsize(hhsize) noconstant dregres(1)
end

cap program drop ex_rbdineq_db_01
program ex_rbdineq_db_01
sysuse Nigeria_2004I, clear
discard
db rbdineq
.rbdineq_dlg.main.vn_dv.setvalue income
.rbdineq_dlg.main.vl_ind.setvalue "i.zone i.sector hhsize"
.rbdineq_dlg.main.cb_mod.setvalue semilog
.rbdineq_dlg.main.vn_hhs.setvalue hhsize
.rbdineq_dlg.main.ck_nocons.seton
.rbdineq_dlg.resop.ck_dregres.seton
end

cap program drop ex_rbdineq_02
program ex_rbdineq_02
sysuse Nigeria_2004I, clear
rbdineq income i.zone i.sector hhsize, hsize(hhsize) dgra(1)
end

cap program drop ex_rbdineq_db_02
program ex_rbdineq_db_02
sysuse Nigeria_2004I, clear
discard
db rbdineq
.rbdineq_dlg.main.vn_dv.setvalue income
.rbdineq_dlg.main.vl_ind.setvalue "i.zone i.sector hhsize"
.rbdineq_dlg.main.vn_hhs.setvalue hhsize
.rbdineq_dlg.gra.ck_gr.seton
.rbdineq_dlg.gra.cb_gt.setvalue 1
end

cap program drop ex_rbdineq_03
program ex_rbdineq_03
sysuse Nigeria_2004I, clear
rbdineq income i.zone i.sector hhsize, hsize(hhsize) refcat(mean)
end

cap program drop ex_rbdineq_db_03
program ex_rbdineq_db_03
sysuse Nigeria_2004I, clear
discard
db rbdineq
.rbdineq_dlg.main.vn_dv.setvalue income
.rbdineq_dlg.main.vl_ind.setvalue "i.zone i.sector hhsize"
.rbdineq_dlg.main.vn_hhs.setvalue hhsize
.rbdineq_dlg.main.cb_ref.setvalue mean
end


/* EXAMPLES OF CDOMC */

cap program drop ex_cdomc_01
program ex_cdomc_01
sysuse Namibia_2004, clear
cdomc hcons1 hcons3, inc(apci) hsize(hsize) order(2) pline(262)
end

cap program drop ex_cdomc_db_01
program ex_cdomc_db_01
sysuse Namibia_2004, clear
discard
db cdomc
.cdomc_dlg.main.vl_clist.setvalue "hcons1 hcons3"
.cdomc_dlg.main.vn_inc.setvalue apci
.cdomc_dlg.main.vn_hs.setvalue hsize
.cdomc_dlg.main.ed_ord.setvalue 2
.cdomc_dlg.main.rad_bu3.seton
.cdomc_dlg.main.ed_pline.setvalue 262
end

cap program drop ex_cdomc_02
program ex_cdomc_02
sysuse Namibia_2004, clear
cdomc hcons1 hcons3, inc(apci) hsize(hsize) order(2) min(0) max(1000) cnor(yes)
end

cap program drop ex_cdomc_db_02
program ex_cdomc_db_02
sysuse Namibia_2004, clear
discard
db cdomc
.cdomc_dlg.main.vl_clist.setvalue "hcons1 hcons3"
.cdomc_dlg.main.vn_inc.setvalue apci
.cdomc_dlg.main.vn_hs.setvalue hsize
.cdomc_dlg.main.ed_ord.setvalue 2
.cdomc_dlg.main.rad_bu4.seton
.cdomc_dlg.main.ed_min.setvalue 0
.cdomc_dlg.main.ed_max.setvalue 1000
.cdomc_dlg.main.cb_cnor.setvalue yes
end

cap program drop ex_cdomc_03
program ex_cdomc_03
sysuse Namibia_2004, clear
cdomc hcons1 hcons3, inc(apci) hsize(hsize) order(2) min(0) max(1000) cnor(yes) dci(yes)
end

cap program drop ex_cdomc_db_03
program ex_cdomc_db_03
sysuse Namibia_2004, clear
discard
db cdomc
.cdomc_dlg.main.vl_clist.setvalue "hcons1 hcons3"
.cdomc_dlg.main.vn_inc.setvalue apci
.cdomc_dlg.main.vn_hs.setvalue hsize
.cdomc_dlg.main.ed_ord.setvalue 2
.cdomc_dlg.main.rad_bu4.seton
.cdomc_dlg.main.ed_min.setvalue 0
.cdomc_dlg.main.ed_max.setvalue 1000
.cdomc_dlg.main.cb_cnor.setvalue yes
.cdomc_dlg.res.cb_gt.setvalue yes
end


/* EXAMPLES OF CDOMC2D */

cap program drop ex_cdomc2d_01
program ex_cdomc2d_01
sysuse Namibia_2004, clear
cdomc2d hcons1 hcons3, inc(apci) hsize(hsize) order(2) pline(262) cnor(yes)
end

cap program drop ex_cdomc2d_db_01
program ex_cdomc2d_db_01
sysuse Namibia_2004, clear
discard
db cdomc2d
.cdomc2d_dlg.main.vn_c1.setvalue hcons1
.cdomc2d_dlg.main.vn_c2.setvalue hcons3
.cdomc2d_dlg.main.vn_inc.setvalue apci
.cdomc2d_dlg.main.vn_hs.setvalue hsize
.cdomc2d_dlg.main.ed_ord.setvalue 2
.cdomc2d_dlg.main.rad_bu3.seton
.cdomc2d_dlg.main.ed_pline.setvalue 262
.cdomc2d_dlg.main.cb_cnor.setvalue yes
end

cap program drop ex_cdomc2d_02
program ex_cdomc2d_02
sysuse Namibia_2004, clear
cdomc2d hcons1 hcons3, inc(apci) hsize(hsize) order(2) min(0) max(1000) cnor(yes) est(rat)
end

cap program drop ex_cdomc2d_db_02
program ex_cdomc2d_db_02
sysuse Namibia_2004, clear
discard
db cdomc2d
.cdomc2d_dlg.main.vn_c1.setvalue hcons1
.cdomc2d_dlg.main.vn_c2.setvalue hcons3
.cdomc2d_dlg.main.vn_inc.setvalue apci
.cdomc2d_dlg.main.vn_hs.setvalue hsize
.cdomc2d_dlg.main.ed_ord.setvalue 2
.cdomc2d_dlg.main.rad_bu4.seton
.cdomc2d_dlg.main.ed_min.setvalue 0
.cdomc2d_dlg.main.ed_max.setvalue 1000
.cdomc2d_dlg.main.cb_cnor.setvalue yes
.cdomc2d_dlg.main.cb_dr.setvalue rat
end

cap program drop ex_cdomc2d_03
program ex_cdomc2d_03
sysuse Namibia_2004, clear
cdomc2d hcons1 hcons3, inc(apci) hsize(hsize) order(2) min(0) max(1000) cnor(yes) dci(yes)
end

cap program drop ex_cdomc2d_db_03
program ex_cdomc2d_db_03
sysuse Namibia_2004, clear
discard
db cdomc2d
.cdomc2d_dlg.main.vn_c1.setvalue hcons1
.cdomc2d_dlg.main.vn_c2.setvalue hcons3
.cdomc2d_dlg.main.vn_inc.setvalue apci
.cdomc2d_dlg.main.vn_hs.setvalue hsize
.cdomc2d_dlg.main.ed_ord.setvalue 2
.cdomc2d_dlg.main.rad_bu4.seton
.cdomc2d_dlg.main.ed_min.setvalue 0
.cdomc2d_dlg.main.ed_max.setvalue 1000
.cdomc2d_dlg.main.cb_cnor.setvalue yes
.cdomc2d_dlg.res.cb_gt.setvalue yes
end


/* EXAMPLES OF DOMBDPOV */

cap program drop ex_dombdpov_01
program ex_dombdpov_01
sysuse bkf94I, clear
save file_1994, replace
sysuse bkf98I, clear
save file_1998, replace
dombdpov exppc gse exppcz gse, alpha1(0) alpha2(0) max1(100000) max2(4) file1(file_1994.dta) hsize1(size) file2(file_1998.dta) hsize2(size)
end

cap program drop ex_dombdpov_db_01
program ex_dombdpov_db_01
sysuse bkf94I, clear
save file_1994, replace
sysuse bkf98I, clear
save file_1998, replace
discard
db dombdpov
.dombdpov_dlg.isLoading1.setfalse
.dombdpov_dlg.isLoading2.setfalse
.dombdpov_dlg.main.fi_d1.setvalue 2
.dombdpov_dlg.main.fi_d2.setvalue 2
.dombdpov_dlg.main.file_d1.setvalue file_1994.dta
GetLevels_DB file_1994.dta , mia(en_y_d11 en_y_d12   en_hhs_d1) ndb(dombdpov)
.dombdpov_dlg.main.file_d2.setvalue file_1998.dta
GetLevels_DB file_1998.dta , mia(en_y_d21 en_y_d22  en_hhs_d2) ndb(dombdpov)
.dombdpov_dlg.main.en_y_d11.setvalue exppc
.dombdpov_dlg.main.en_y_d12.setvalue gse
.dombdpov_dlg.main.en_y_d21.setvalue exppcz
.dombdpov_dlg.main.en_y_d22.setvalue gse
.dombdpov_dlg.main.ed_alp1.setvalue 0
.dombdpov_dlg.main.ed_alp2.setvalue 0
.dombdpov_dlg.main.ed_max1.setvalue 100000
.dombdpov_dlg.main.ed_max2.setvalue 4
.dombdpov_dlg.main.en_hhs_d1.setvalue size
.dombdpov_dlg.main.en_hhs_d2.setvalue size
.dombdpov_dlg.isLoading1.settrue
.dombdpov_dlg.isLoading2.settrue
end


/* EXAMPLES OF DOMINEQ */

cap program drop ex_domineq_01
program ex_domineq_01
sysuse bkf94I, clear
save file_1994, replace
sysuse bkf98I, clear
save file_1998, replace
domineq exppc exppcz, file1(file_1994) hsize1(size) file2(file_1998) hsize2(size)
end

cap program drop ex_domineq_db_01
program ex_domineq_db_01
sysuse bkf94I, clear
save file_1994, replace
sysuse bkf98I, clear
save file_1998, replace
discard
db domineq
.domineq_dlg.isLoading1.setfalse
.domineq_dlg.isLoading2.setfalse
.domineq_dlg.main.fi_d1.setvalue 2
.domineq_dlg.main.fi_d2.setvalue 2
.domineq_dlg.main.file_d1.setvalue file_1994
GetLevels_DB file_1994 , mia(en_y_d1  en_hhs_d1 en_rank_d1) ndb(domineq)
.domineq_dlg.main.file_d2.setvalue file_1998
GetLevels_DB file_1998 , mia(en_y_d2  en_hhs_d2 en_rank_d2) ndb(domineq)
.domineq_dlg.main.en_y_d1.setvalue exppc
.domineq_dlg.main.en_y_d2.setvalue exppcz
.domineq_dlg.main.en_hhs_d1.setvalue size
.domineq_dlg.main.en_hhs_d2.setvalue size
.domineq_dlg.isLoading1.settrue
.domineq_dlg.isLoading2.settrue
end

cap program drop ex_domineq_02
program ex_domineq_02
sysuse bkf94I, clear
save file_1994, replace
sysuse bkf98I, clear
save file_1998, replace
domineq exppc exppcz, file1(file_1994) hsize1(size) file2(file_1998) hsize2(size) type(gen)
end

cap program drop ex_domineq_db_02
program ex_domineq_db_02
sysuse bkf94I, clear
save file_1994, replace
sysuse bkf98I, clear
save file_1998, replace
discard
db domineq
.domineq_dlg.isLoading1.setfalse
.domineq_dlg.isLoading2.setfalse
.domineq_dlg.main.fi_d1.setvalue 2
.domineq_dlg.main.fi_d2.setvalue 2
.domineq_dlg.main.file_d1.setvalue file_1994
GetLevels_DB file_1994 , mia(en_y_d1  en_hhs_d1 en_rank_d1) ndb(domineq)
.domineq_dlg.main.file_d2.setvalue file_1998
GetLevels_DB file_1998 , mia(en_y_d2  en_hhs_d2 en_rank_d2) ndb(domineq)
.domineq_dlg.main.en_y_d1.setvalue exppc
.domineq_dlg.main.en_y_d2.setvalue exppcz
.domineq_dlg.main.en_hhs_d1.setvalue size
.domineq_dlg.main.en_hhs_d2.setvalue size
.domineq_dlg.main.cb_nor.setvalue gen
.domineq_dlg.isLoading1.settrue
.domineq_dlg.isLoading2.settrue
end

cap program drop ex_domineq_03
program ex_domineq_03
sysuse can6, clear
domineq X N
end

cap program drop ex_domineq_db_03
program ex_domineq_db_03
sysuse can6, clear
discard
db domineq
.domineq_dlg.main.vn_y_d1.setvalue X
.domineq_dlg.main.vn_y_d2.setvalue N
end

cap program drop ex_domineq_04
program ex_domineq_04
sysuse can6, clear
domineq T X, rank1(X)
end

cap program drop ex_domineq_db_04
program ex_domineq_db_04
sysuse can6, clear
discard
db domineq
.domineq_dlg.main.vn_y_d1.setvalue T
.domineq_dlg.main.vn_y_d2.setvalue X
.domineq_dlg.main.chk_var01.seton
.domineq_dlg.main.vn_rank_d1.setvalue X
end


/* EXAMPLES OF DOMPOV */

cap program drop ex_dompov_01
program ex_dompov_01
sysuse bkf94I, clear
save file_1994, replace
sysuse bkf98I, clear
save file_1998, replace
dompov exppc exppcz, file1(file_1994) hsize1(size) file2(file_1998) hsize2(size) order(2)
end

cap program drop ex_dompov_db_01
program ex_dompov_db_01
sysuse bkf94I, clear
save file_1994, replace
sysuse bkf98I, clear
save file_1998, replace
discard
db dompov
.dompov_dlg.isLoading1.setfalse
.dompov_dlg.isLoading2.setfalse
.dompov_dlg.main.fi_d1.setvalue 2
.dompov_dlg.main.fi_d2.setvalue 2
.dompov_dlg.main.file_d1.setvalue file_1994
GetLevels_DB file_1994 , mia(en_y_d1  en_hhs_d1) ndb(dompov)
.dompov_dlg.main.file_d2.setvalue file_1998
GetLevels_DB file_1998 , mia(en_y_d2  en_hhs_d2) ndb(dompov)
.dompov_dlg.main.en_y_d1.setvalue exppc
.dompov_dlg.main.en_y_d2.setvalue exppcz
.dompov_dlg.main.en_hhs_d1.setvalue size
.dompov_dlg.main.en_hhs_d2.setvalue size
.dompov_dlg.main.dom_or.setvalue 2
.dompov_dlg.isLoading1.settrue
.dompov_dlg.isLoading2.settrue
end

cap program drop ex_dompov_02
program ex_dompov_02
sysuse bkf94I, clear
save file_1994, replace
sysuse bkf98I, clear
save file_1998, replace
dompov exppc exppcz, file1(file_1994) hsize1(size) file2(file_1998) hsize2(size) order(2) zmin(0) zmax(100000)
end

cap program drop ex_dompov_db_02
program ex_dompov_db_02
sysuse bkf94I, clear
save file_1994, replace
sysuse bkf98I, clear
save file_1998, replace
discard
db dompov
.dompov_dlg.isLoading1.setfalse
.dompov_dlg.isLoading2.setfalse
.dompov_dlg.main.fi_d1.setvalue 2
.dompov_dlg.main.fi_d2.setvalue 2
.dompov_dlg.main.file_d1.setvalue file_1994
GetLevels_DB file_1994 , mia(en_y_d1  en_hhs_d1) ndb(dompov)
.dompov_dlg.main.file_d2.setvalue file_1998
GetLevels_DB file_1998 , mia(en_y_d2  en_hhs_d2) ndb(dompov)
.dompov_dlg.main.en_y_d1.setvalue exppc
.dompov_dlg.main.en_y_d2.setvalue exppcz
.dompov_dlg.main.en_hhs_d1.setvalue size
.dompov_dlg.main.en_hhs_d2.setvalue size
.dompov_dlg.main.dom_or.setvalue 2
.dompov_dlg.main.ed_zmin.setvalue 0
.dompov_dlg.main.ed_zmax.setvalue 100000
.dompov_dlg.isLoading1.settrue
.dompov_dlg.isLoading2.settrue
end

cap program drop ex_dompov_03
program ex_dompov_03
sysuse bkf94I, clear
dompov exppc exppc, hsize1(size) hsize2(size) cond1(zone==1) cond2(zone==2)
end

cap program drop ex_dompov_db_03
program ex_dompov_db_03
sysuse bkf94I, clear
discard
db dompov
.dompov_dlg.main.vn_y_d1.setvalue exppc
.dompov_dlg.main.vn_y_d2.setvalue exppc
.dompov_dlg.main.vn_hhs_d1.setvalue size
.dompov_dlg.main.vn_hhs_d2.setvalue size
.dompov_dlg.main.chk_cd1.seton
.dompov_dlg.main.ed_d1c1.setvalue zone==1
.dompov_dlg.main.chk_cd2.seton
.dompov_dlg.main.ed_d2c1.setvalue zone==2
end


/* EXAMPLES OF C_QUANTILE */

cap program drop ex_c_quantile_01
program ex_c_quantile_01
sysuse bkf94I, clear
c_quantile exppc, hsize(size) hgroup(zone) max(0.95) partition(all)
end

cap program drop ex_c_quantile_db_01
program ex_c_quantile_db_01
sysuse bkf94I, clear
discard
db c_quantile
.c_quantile_dlg.main.vl_var.setvalue exppc
.c_quantile_dlg.main.vn_hhs.setvalue size
.c_quantile_dlg.main.vn_hhg.setvalue zone
.c_quantile_dlg.main.ed_max.setvalue 0.95
.c_quantile_dlg.main.ed_part.setvalue all
end

cap program drop ex_c_quantile_02
program ex_c_quantile_02
sysuse bkf94I, clear
c_quantile exppc, hsize(size) hgroup(zone) max(0.95) type(nor)
end

cap program drop ex_c_quantile_db_02
program ex_c_quantile_db_02
sysuse bkf94I, clear
discard
db c_quantile
.c_quantile_dlg.main.vl_var.setvalue exppc
.c_quantile_dlg.main.vn_hhs.setvalue size
.c_quantile_dlg.main.vn_hhg.setvalue zone
.c_quantile_dlg.main.ed_max.setvalue 0.95
.c_quantile_dlg.main.cb_type.setvalue nor
end

cap program drop ex_c_quantile_03
program ex_c_quantile_03
sysuse bkf94I, clear
c_quantile exppc, hsize(size) hgroup(zone) max(0.95) dci(yes)
end

cap program drop ex_c_quantile_db_03
program ex_c_quantile_db_03
sysuse bkf94I, clear
discard
db c_quantile
.c_quantile_dlg.main.vl_var.setvalue exppc
.c_quantile_dlg.main.vn_hhs.setvalue size
.c_quantile_dlg.main.vn_hhg.setvalue zone
.c_quantile_dlg.main.ed_max.setvalue 0.95
.c_quantile_dlg.main.cb_gt.setvalue yes
end

cap program drop ex_c_quantile_04
program ex_c_quantile_04
sysuse bkf94I, clear
c_quantile exppc, hsize(size) hgroup(zone) xval(0.5) approx(0)
end

cap program drop ex_c_quantile_db_04
program ex_c_quantile_db_04
sysuse bkf94I, clear
discard
db c_quantile
.c_quantile_dlg.main.vl_var.setvalue exppc
.c_quantile_dlg.main.vn_hhs.setvalue size
.c_quantile_dlg.main.vn_hhg.setvalue zone
.c_quantile_dlg.main.cb_gt.setvalue xv
.c_quantile_dlg.main.ed_val.setvalue 0.5
.c_quantile_dlg.main.cb_apx.setvalue 0
end


/* EXAMPLES OF CDENSITY */

cap program drop ex_cdensity_01
program ex_cdensity_01
sysuse bkf94I, clear
cdensity exppc, hsize(size) hgroup(zone) max(200000)
end

cap program drop ex_cdensity_db_01
program ex_cdensity_db_01
sysuse bkf94I, clear
discard
db cdensity
.cdensity_dlg.main.vl_var.setvalue exppc
.cdensity_dlg.main.vn_hhs.setvalue size
.cdensity_dlg.main.vn_hhg.setvalue zone
.cdensity_dlg.main.ed_max.setvalue 200000
end

cap program drop ex_cdensity_02
program ex_cdensity_02
sysuse bkf94I, clear
cdensity exppc, hsize(size) hgroup(zone) max(200000) popb(2) partition(500)
end

cap program drop ex_cdensity_db_02
program ex_cdensity_db_02
sysuse bkf94I, clear
discard
db cdensity
.cdensity_dlg.main.vl_var.setvalue exppc
.cdensity_dlg.main.vn_hhs.setvalue size
.cdensity_dlg.main.vn_hhg.setvalue zone
.cdensity_dlg.main.ed_max.setvalue 200000
.cdensity_dlg.main.cb_hhg.setvalue 2
.cdensity_dlg.main.ed_part.setvalue 500
end

cap program drop ex_cdensity_03
program ex_cdensity_03
sysuse bkf94I, clear
cdensity exppc, hsize(size) max(200000) bcor(renor) border(2)
end

cap program drop ex_cdensity_db_03
program ex_cdensity_db_03
sysuse bkf94I, clear
discard
db cdensity
.cdensity_dlg.main.vl_var.setvalue exppc
.cdensity_dlg.main.vn_hhs.setvalue size
.cdensity_dlg.main.ed_max.setvalue 200000
.cdensity_dlg.main.chk_var2.seton
.cdensity_dlg.main.cb_bias.setvalue renor
.cdensity_dlg.main.cb_order.setvalue 2
end

cap program drop ex_cdensity_04
program ex_cdensity_04
sysuse bkf94I, clear
cdensity exppc, hsize(size) hgroup(zone) max(200000) adapt(yes)
end

cap program drop ex_cdensity_db_04
program ex_cdensity_db_04
sysuse bkf94I, clear
discard
db cdensity
.cdensity_dlg.main.vl_var.setvalue exppc
.cdensity_dlg.main.vn_hhs.setvalue size
.cdensity_dlg.main.vn_hhg.setvalue zone
.cdensity_dlg.main.ed_max.setvalue 200000
.cdensity_dlg.main.ck_ad.seton
.cdensity_dlg.main.en_ad.setvalue yes
end

cap program drop ex_cdensity_05
program ex_cdensity_05
sysuse bkf94I, clear
cdensity exppc, hsize(size) hgroup(zone) xval(41099)
end

cap program drop ex_cdensity_db_05
program ex_cdensity_db_05
sysuse bkf94I, clear
discard
db cdensity
.cdensity_dlg.main.vl_var.setvalue exppc
.cdensity_dlg.main.vn_hhs.setvalue size
.cdensity_dlg.main.vn_hhg.setvalue zone
.cdensity_dlg.main.cb_gt.setvalue xv
.cdensity_dlg.main.ed_val.setvalue 41099
end


/* EXAMPLES OF CDF */

cap program drop ex_cdf_01
program ex_cdf_01
sysuse bkf94I, clear
cdf exppc expeq, hsize(size)
end

cap program drop ex_cdf_db_01
program ex_cdf_db_01
sysuse bkf94I, clear
discard
db cdf
.cdf_dlg.main.vl_var.setvalue "exppc expeq"
.cdf_dlg.main.vn_hhs.setvalue size
end

cap program drop ex_cdf_02
program ex_cdf_02
sysuse bkf94I, clear
cdf exppc, hsize(size) hgroup(zone) max(200000) partition(all)
end

cap program drop ex_cdf_db_02
program ex_cdf_db_02
sysuse bkf94I, clear
discard
db cdf
.cdf_dlg.main.vl_var.setvalue exppc
.cdf_dlg.main.vn_hhs.setvalue size
.cdf_dlg.main.vn_hhg.setvalue zone
.cdf_dlg.main.ed_max.setvalue 200000
.cdf_dlg.main.ed_part.setvalue all
end

cap program drop ex_cdf_03
program ex_cdf_03
sysuse bkf94I, clear
cdf exppc, hsize(size) hgroup(zone) max(200000) dci(yes)
end

cap program drop ex_cdf_db_03
program ex_cdf_db_03
sysuse bkf94I, clear
discard
db cdf
.cdf_dlg.main.vl_var.setvalue exppc
.cdf_dlg.main.vn_hhs.setvalue size
.cdf_dlg.main.vn_hhg.setvalue zone
.cdf_dlg.main.ed_max.setvalue 200000
.cdf_dlg.main.cb_gt.setvalue yes
end


/* EXAMPLES OF CNPE */

cap program drop ex_cnpe_01
program ex_cnpe_01
sysuse can6, clear
cnpe N T B, xvar(X) max(60000)
end

cap program drop ex_cnpe_db_01
program ex_cnpe_db_01
sysuse can6, clear
discard
db cnpe
.cnpe_dlg.main.vl_var.setvalue "N T B"
.cnpe_dlg.main.var_x.setvalue X
.cnpe_dlg.main.ed_max.setvalue 60000
end

cap program drop ex_cnpe_02
program ex_cnpe_02
sysuse can6, clear
cnpe T B, xvar(X) max(60000) type(dnp)
end

cap program drop ex_cnpe_db_02
program ex_cnpe_db_02
sysuse can6, clear
discard
db cnpe
.cnpe_dlg.main.vl_var.setvalue "T B"
.cnpe_dlg.main.var_x.setvalue X
.cnpe_dlg.main.ed_max.setvalue 60000
.cnpe_dlg.main.cb_reg.setvalue dnp
end

cap program drop ex_cnpe_03
program ex_cnpe_03
sysuse bkf94I, clear
cnpe size, xvar(exppc) hgroup(zone) max(200000) dci(yes)
end

cap program drop ex_cnpe_db_03
program ex_cnpe_db_03
sysuse bkf94I, clear
discard
db cnpe
.cnpe_dlg.main.vl_var.setvalue size
.cnpe_dlg.main.var_x.setvalue exppc
.cnpe_dlg.main.vn_hhg.setvalue zone
.cnpe_dlg.main.ed_max.setvalue 200000
.cnpe_dlg.main.cb_gt.setvalue yes
end

cap program drop ex_cnpe_04
program ex_cnpe_04
sysuse bkf94I, clear
cnpe size, xvar(exppc) hgroup(zone) max(200000) band(group) adapt(yes) scatter(yes)
end

cap program drop ex_cnpe_db_04
program ex_cnpe_db_04
sysuse bkf94I, clear
discard
db cnpe
.cnpe_dlg.main.vl_var.setvalue size
.cnpe_dlg.main.var_x.setvalue exppc
.cnpe_dlg.main.vn_hhg.setvalue zone
.cnpe_dlg.main.ed_max.setvalue 200000
.cnpe_dlg.main.cb_bw.setvalue group
.cnpe_dlg.main.ck_ad.seton
.cnpe_dlg.main.en_ad.setvalue yes
.cnpe_dlg.main.cb_sc.setvalue yes
end

cap program drop ex_cnpe_05
program ex_cnpe_05
sysuse bkf94I, clear
cnpe size, xvar(exppc) xval(41099)
end

cap program drop ex_cnpe_db_05
program ex_cnpe_db_05
sysuse bkf94I, clear
discard
db cnpe
.cnpe_dlg.main.vl_var.setvalue size
.cnpe_dlg.main.var_x.setvalue exppc
.cnpe_dlg.main.cb_gt.setvalue xv
.cnpe_dlg.main.ed_val.setvalue 41099
end


/* EXAMPLES OF DATEST */

cap program drop ex_datest_01
program ex_datest_01
datest 0.40, est(0.4446) ste(0.0161)
end

cap program drop ex_datest_db_01
program ex_datest_db_01
discard
db datest
.datest_dlg.main.ed_test.setvalue 0.40
.datest_dlg.main.ed_est.setvalue 0.4446
.datest_dlg.main.ed_ste.setvalue 0.0161
end

cap program drop ex_datest_02
program ex_datest_02
datest 0.40, est(0.4446) ste(0.0161) df(429) dgra(1)
end

cap program drop ex_datest_db_02
program ex_datest_db_02
discard
db datest
.datest_dlg.main.ed_test.setvalue 0.40
.datest_dlg.main.ed_est.setvalue 0.4446
.datest_dlg.main.ed_ste.setvalue 0.0161
.datest_dlg.main.cb_dist.setvalue tstud
.datest_dlg.main.ed_df.setvalue 429
.datest_dlg.main.ck_gr.seton
end

cap program drop ex_datest_03
program ex_datest_03
datest 0.40, est(0.4446) ste(0.0161) conf(lb) dgra(1)
end

cap program drop ex_datest_db_03
program ex_datest_db_03
discard
db datest
.datest_dlg.main.ed_test.setvalue 0.40
.datest_dlg.main.ed_est.setvalue 0.4446
.datest_dlg.main.ed_ste.setvalue 0.0161
.datest_dlg.main.cb_ci.setvalue lb
.datest_dlg.main.ck_gr.seton
end


/* EXAMPLES OF DECGRAPH */

cap program drop ex_decgraph_01
program ex_decgraph_01
sysuse bkf94I, clear
collapse (sum) totexp [pw=weight], by(gse)
decgraph ring totexp, names(gse) center("Expenditures" "Burkina Faso, 1994")
end

cap program drop ex_decgraph_02
program ex_decgraph_02
clear
set obs 3
gen str12 source = word("Wages Farming Prices", _n)
matrix C = (-15, -9.5, 4)
gen change = C[1,_n]
decgraph waterfall change, names(source) start(60) first("1994") last("1998") ytitle("Headcount (%)")
end

cap program drop ex_decgraph_03
program ex_decgraph_03
sysuse bkf94I, clear
gen persons = weight*size
gen income = persons*exppc
collapse (sum) persons income, by(gse)
egen tp = total(persons)
egen ti = total(income)
replace persons = 100*persons/tp
replace income = 100*income/ti
label var persons "Share of the population"
label var income "Share of the expenditures"
decgraph hist persons income, names(gse) xtitle("%")
end


/* EXAMPLES OF DIMEAN */

cap program drop ex_dimean_01
program ex_dimean_01
sysuse bkf98I, clear
save data98, replace
sysuse bkf94I, clear
save data94, replace
dimean exppc exppcz, file1(data94) hsize1(size) file2(data98) hsize2(size) test(0)
end

cap program drop ex_dimean_db_01
program ex_dimean_db_01
sysuse bkf98I, clear
save data98, replace
sysuse bkf94I, clear
save data94, replace
discard
db dimean
.dimean_dlg.isLoading.setfalse
.dimean_dlg.main.fi_d1.setvalue 2
.dimean_dlg.main.fi_d2.setvalue 2
.dimean_dlg.main.file_d1.setvalue data94
GetLevels_DB data94 , ndb(dimean) gro(ed_gr)
.dimean_dlg.main.file_d2.setvalue data98
GetLevels_DB data98 , ndb(dimean) gro(ed_gr) memory
.dimean_dlg.main.en_y_d1.setvalue exppc
.dimean_dlg.main.en_y_d2.setvalue exppcz
.dimean_dlg.main.en_hhs_d1.setvalue size
.dimean_dlg.main.en_hhs_d2.setvalue size
.dimean_dlg.confop.ck_test.seton
.dimean_dlg.confop.en_test.setvalue 0
.dimean_dlg.isLoading.settrue
end

cap program drop ex_dimean_02
program ex_dimean_02
sysuse bkf98I, clear
save data98, replace
sysuse bkf94I, clear
save data94, replace
dimean exppc exppcz, file1(data94) hsize1(size) file2(data98) hsize2(size) hgroup(zone)
end

cap program drop ex_dimean_db_02
program ex_dimean_db_02
sysuse bkf98I, clear
save data98, replace
sysuse bkf94I, clear
save data94, replace
discard
db dimean
.dimean_dlg.isLoading.setfalse
.dimean_dlg.main.fi_d1.setvalue 2
.dimean_dlg.main.fi_d2.setvalue 2
.dimean_dlg.main.file_d1.setvalue data94
GetLevels_DB data94 , ndb(dimean) gro(ed_gr)
.dimean_dlg.main.file_d2.setvalue data98
GetLevels_DB data98 , ndb(dimean) gro(ed_gr) memory
.dimean_dlg.main.en_y_d1.setvalue exppc
.dimean_dlg.main.en_y_d2.setvalue exppcz
.dimean_dlg.main.en_hhs_d1.setvalue size
.dimean_dlg.main.en_hhs_d2.setvalue size
.dimean_dlg.main.ed_gr.setvalue zone
.dimean_dlg.isLoading.settrue
end

cap program drop ex_dimean_03
program ex_dimean_03
sysuse bkf98I, clear
save data98, replace
sysuse bkf94I, clear
save data94, replace
dimean exppc exppc, hsize1(size) hsize2(size) cond1(zone==1) cond2(zone==2)
end

cap program drop ex_dimean_db_03
program ex_dimean_db_03
sysuse bkf98I, clear
save data98, replace
sysuse bkf94I, clear
save data94, replace
discard
db dimean
.dimean_dlg.main.vn_y_d1.setvalue exppc
.dimean_dlg.main.vn_y_d2.setvalue exppc
.dimean_dlg.main.vn_hhs_d1.setvalue size
.dimean_dlg.main.vn_hhs_d2.setvalue size
.dimean_dlg.main.chk_cd1.seton
.dimean_dlg.main.ed_d1c1.setvalue zone==1
.dimean_dlg.main.chk_cd2.seton
.dimean_dlg.main.ed_d2c1.setvalue zone==2
end


/* EXAMPLES OF DIPROP */

cap program drop ex_diprop_01
program ex_diprop_01
sysuse bkf98I, clear
save data98, replace
sysuse bkf94I, clear
save data94, replace
diprop gse, file1(data94) hsize1(size) file2(data98) hsize2(size)
end

cap program drop ex_diprop_db_01
program ex_diprop_db_01
sysuse bkf98I, clear
save data98, replace
sysuse bkf94I, clear
save data94, replace
discard
db diprop
.diprop_dlg.isLoading.setfalse
.diprop_dlg.main.fi_d1.setvalue 2
.diprop_dlg.main.fi_d2.setvalue 2
.diprop_dlg.main.file_d1.setvalue data94
GetLevels_DB data94 , ndb(diprop) gro(ed_gr)
.diprop_dlg.main.file_d2.setvalue data98
GetLevels_DB data98 , ndb(diprop) gro(ed_gr) memory
.diprop_dlg.main.ed_gr.setvalue gse
.diprop_dlg.main.en_hhs_d1.setvalue size
.diprop_dlg.main.en_hhs_d2.setvalue size
.diprop_dlg.isLoading.settrue
end

cap program drop ex_diprop_02
program ex_diprop_02
sysuse bkf98I, clear
save data98, replace
sysuse bkf94I, clear
save data94, replace
diprop gse, file1(data94) hsize1(size) file2(data98) hsize2(size) dgra(1)
end

cap program drop ex_diprop_db_02
program ex_diprop_db_02
sysuse bkf98I, clear
save data98, replace
sysuse bkf94I, clear
save data94, replace
discard
db diprop
.diprop_dlg.isLoading.setfalse
.diprop_dlg.main.fi_d1.setvalue 2
.diprop_dlg.main.fi_d2.setvalue 2
.diprop_dlg.main.file_d1.setvalue data94
GetLevels_DB data94 , ndb(diprop) gro(ed_gr)
.diprop_dlg.main.file_d2.setvalue data98
GetLevels_DB data98 , ndb(diprop) gro(ed_gr) memory
.diprop_dlg.main.ed_gr.setvalue gse
.diprop_dlg.main.en_hhs_d1.setvalue size
.diprop_dlg.main.en_hhs_d2.setvalue size
.diprop_dlg.gra.ck_gr.seton
.diprop_dlg.gra.cb_gt.setvalue 1
.diprop_dlg.isLoading.settrue
end

cap program drop ex_diprop_03
program ex_diprop_03
sysuse bkf98I, clear
save data98, replace
sysuse bkf94I, clear
save data94, replace
diprop gse, hsize1(size) cond1(zone==1) hsize2(size) cond2(zone==2)
end

cap program drop ex_diprop_db_03
program ex_diprop_db_03
sysuse bkf98I, clear
save data98, replace
sysuse bkf94I, clear
save data94, replace
discard
db diprop
.diprop_dlg.main.vn_gr.setvalue gse
.diprop_dlg.main.vn_hhs_d1.setvalue size
.diprop_dlg.main.chk_cd1.seton
.diprop_dlg.main.ed_d1c1.setvalue zone==1
.diprop_dlg.main.vn_hhs_d2.setvalue size
.diprop_dlg.main.chk_cd2.seton
.diprop_dlg.main.ed_d2c1.setvalue zone==2
end


/* EXAMPLES OF IMEAN */

cap program drop ex_imean_01
program ex_imean_01
sysuse bkf94I, clear
imean exppc expeq, hsize(size)
end

cap program drop ex_imean_db_01
program ex_imean_db_01
sysuse bkf94I, clear
discard
db imean
.imean_dlg.main.vl_var.setvalue "exppc expeq"
.imean_dlg.main.vn_hs.setvalue size
end

cap program drop ex_imean_02
program ex_imean_02
sysuse bkf94I, clear
imean exppc, hsize(size) hgroup(zone gse)
end

cap program drop ex_imean_db_02
program ex_imean_db_02
sysuse bkf94I, clear
discard
db imean
.imean_dlg.main.vl_var.setvalue exppc
.imean_dlg.main.vn_hs.setvalue size
.imean_dlg.main.vn_gr.setvalue "zone gse"
end

cap program drop ex_imean_03
program ex_imean_03
sysuse bkf94I, clear
imean exppc, hsize(size) hgroup(gse) dgra(1)
end

cap program drop ex_imean_db_03
program ex_imean_db_03
sysuse bkf94I, clear
discard
db imean
.imean_dlg.main.vl_var.setvalue exppc
.imean_dlg.main.vn_hs.setvalue size
.imean_dlg.main.vn_gr.setvalue gse
.imean_dlg.gra.ck_gr.seton
.imean_dlg.gra.cb_gt.setvalue 1
end


/* EXAMPLES OF INDGRAPH */

cap program drop ex_indgraph_01
program ex_indgraph_01
sysuse bkf94I, clear
ipov exppc, hsize(size) hgroup(gse) alpha(0) pline(41099) sres(y94)
sysuse bkf98I, clear
ipov exppcz, hsize(size) hgroup(gse) alpha(0) pline(41099) sres(y98)
indgraph ci using y94 y98, series("1994" "1998")
end

cap program drop ex_indgraph_02
program ex_indgraph_02
sysuse bkf94I, clear
ipov exppc, hsize(size) hgroup(gse) alpha(0) pline(41099) sres(y94)
sysuse bkf98I, clear
ipov exppcz, hsize(size) hgroup(gse) alpha(0) pline(41099) sres(y98)
indgraph hbar using y94 y98, series("1994" "1998")
end

cap program drop ex_indgraph_03
program ex_indgraph_03
sysuse bkf94I, clear
gen persons = weight*size
gen poor = persons*(exppc<41099)
collapse (sum) persons poor, by(gse)
gen head = 100*poor/persons
egen total = total(persons)
gen share = 100*persons/total
label var share "Share of the population (%)"
label var head "Headcount (%)"
indgraph bar share head, names(gse) ytitle("%")
end

cap program drop ex_indgraph_04
program ex_indgraph_04
clear
set obs 3
gen str12 country = "Country " + word("A B C", _n)
matrix E = (35, 33, 37 \ 42, 40, 44 \ 48, 44, 52)
gen est = E[_n,1]
gen lb = E[_n,2]
gen ub = E[_n,3]
indgraph ci est lb ub, names(country) xtitle("Gini index (%)")
end


/* EXAMPLES OF IPROP */

cap program drop ex_iprop_01
program ex_iprop_01
sysuse bkf94I, clear
iprop zone gse, hsize(size)
end

cap program drop ex_iprop_db_01
program ex_iprop_db_01
sysuse bkf94I, clear
discard
db iprop
.iprop_dlg.main.vn_gr.setvalue "zone gse"
.iprop_dlg.main.vn_hs.setvalue size
end

cap program drop ex_iprop_02
program ex_iprop_02
sysuse bkf94I, clear
iprop gse, hsize(size) dgra(2)
end

cap program drop ex_iprop_db_02
program ex_iprop_db_02
sysuse bkf94I, clear
discard
db iprop
.iprop_dlg.main.vn_gr.setvalue gse
.iprop_dlg.main.vn_hs.setvalue size
.iprop_dlg.gra.ck_gr.seton
.iprop_dlg.gra.cb_gt.setvalue 2
end


/* EXAMPLES OF QUINSH */

cap program drop ex_quinsh_01
program ex_quinsh_01
sysuse bkf94I, clear
quinsh exppc, hsize(size) partition(5)
end

cap program drop ex_quinsh_db_01
program ex_quinsh_db_01
sysuse bkf94I, clear
discard
db quinsh
.quinsh_dlg.main.vl_var.setvalue exppc
.quinsh_dlg.main.vn_hs.setvalue size
.quinsh_dlg.main.ed_par.setvalue 5
end

cap program drop ex_quinsh_02
program ex_quinsh_02
sysuse bkf94I, clear
quinsh exppc, hsize(size) partition(10) type(cum)
end

cap program drop ex_quinsh_db_02
program ex_quinsh_db_02
sysuse bkf94I, clear
discard
db quinsh
.quinsh_dlg.main.vl_var.setvalue exppc
.quinsh_dlg.main.vn_hs.setvalue size
.quinsh_dlg.main.ed_par.setvalue 10
.quinsh_dlg.main.cb_type.setvalue cum
end

cap program drop ex_quinsh_03
program ex_quinsh_03
sysuse can6, clear
quinsh X T B, rank(X) partition(5) dgra(3)
end

cap program drop ex_quinsh_db_03
program ex_quinsh_db_03
sysuse can6, clear
discard
db quinsh
.quinsh_dlg.main.vl_var.setvalue "X T B"
.quinsh_dlg.main.vn_rank.setvalue X
.quinsh_dlg.main.ed_par.setvalue 5
.quinsh_dlg.gra.ck_gr.seton
.quinsh_dlg.gra.cb_gt.setvalue 3
end


/* EXAMPLES OF SJDENSITY */

cap program drop ex_sjdensity_01
program ex_sjdensity_01
sysuse can6, clear
sjdensity X N, min1(0) max1(60000) min2(0) max2(60000)
end

cap program drop ex_sjdensity_db_01
program ex_sjdensity_db_01
sysuse can6, clear
discard
db sjdensity
.sjdensity_dlg.main.vn_x.setvalue X
.sjdensity_dlg.main.vn_y.setvalue N
.sjdensity_dlg.main.ed_min1.setvalue 0
.sjdensity_dlg.main.ed_max1.setvalue 60000
.sjdensity_dlg.main.ed_min2.setvalue 0
.sjdensity_dlg.main.ed_max2.setvalue 60000
end

cap program drop ex_sjdensity_02
program ex_sjdensity_02
sysuse can6, clear
sjdensity X N, min1(0) max1(60000) min2(0) max2(60000) tgr(2)
end

cap program drop ex_sjdensity_db_02
program ex_sjdensity_db_02
sysuse can6, clear
discard
db sjdensity
.sjdensity_dlg.main.vn_x.setvalue X
.sjdensity_dlg.main.vn_y.setvalue N
.sjdensity_dlg.main.ed_min1.setvalue 0
.sjdensity_dlg.main.ed_max1.setvalue 60000
.sjdensity_dlg.main.ed_min2.setvalue 0
.sjdensity_dlg.main.ed_max2.setvalue 60000
.sjdensity_dlg.main.cb_tgr.setvalue 2
end


/* EXAMPLES OF SJDISTRUB */

cap program drop ex_sjdistrub_01
program ex_sjdistrub_01
sysuse can6, clear
sjdistrub X N, min1(0) max1(60000) min2(0) max2(60000)
end

cap program drop ex_sjdistrub_db_01
program ex_sjdistrub_db_01
sysuse can6, clear
discard
db sjdistrub
.sjdistrub_dlg.main.vn_x.setvalue X
.sjdistrub_dlg.main.vn_y.setvalue N
.sjdistrub_dlg.main.ed_min1.setvalue 0
.sjdistrub_dlg.main.ed_max1.setvalue 60000
.sjdistrub_dlg.main.ed_min2.setvalue 0
.sjdistrub_dlg.main.ed_max2.setvalue 60000
end

cap program drop ex_sjdistrub_02
program ex_sjdistrub_02
sysuse can6, clear
sjdistrub X N, min1(0) max1(60000) min2(0) max2(60000) indep(1)
end

cap program drop ex_sjdistrub_db_02
program ex_sjdistrub_db_02
sysuse can6, clear
discard
db sjdistrub
.sjdistrub_dlg.main.vn_x.setvalue X
.sjdistrub_dlg.main.vn_y.setvalue N
.sjdistrub_dlg.main.ed_min1.setvalue 0
.sjdistrub_dlg.main.ed_max1.setvalue 60000
.sjdistrub_dlg.main.ed_min2.setvalue 0
.sjdistrub_dlg.main.ed_max2.setvalue 60000
.sjdistrub_dlg.main.ck_ind.seton
end


/* EXAMPLES OF CLORENZ */

cap program drop ex_clorenz_01
program ex_clorenz_01
sysuse can6, clear
clorenz X N
end

cap program drop ex_clorenz_db_01
program ex_clorenz_db_01
sysuse can6, clear
discard
db clorenz
.clorenz_dlg.main.vl_var.setvalue "X N"
end

cap program drop ex_clorenz_02
program ex_clorenz_02
sysuse can6, clear
clorenz X T, rank(X)
end

cap program drop ex_clorenz_db_02
program ex_clorenz_db_02
sysuse can6, clear
discard
db clorenz
.clorenz_dlg.main.vl_var.setvalue "X T"
.clorenz_dlg.main.chk_var0.seton
.clorenz_dlg.main.vn_rank.setvalue X
end

cap program drop ex_clorenz_03
program ex_clorenz_03
sysuse can6, clear
clorenz X N, partition(all) dif(ds)
end

cap program drop ex_clorenz_db_03
program ex_clorenz_db_03
sysuse can6, clear
discard
db clorenz
.clorenz_dlg.main.vl_var.setvalue "X N"
.clorenz_dlg.main.ed_part.setvalue all
.clorenz_dlg.main.chk_var2.seton
.clorenz_dlg.main.cb_dif.setvalue ds
end

cap program drop ex_clorenz_04
program ex_clorenz_04
sysuse bkf94I, clear
clorenz exppc, hsize(size) hgroup(zone)
end

cap program drop ex_clorenz_db_04
program ex_clorenz_db_04
sysuse bkf94I, clear
discard
db clorenz
.clorenz_dlg.main.vl_var.setvalue exppc
.clorenz_dlg.main.vn_hhs.setvalue size
.clorenz_dlg.main.vn_hhg.setvalue zone
end

cap program drop ex_clorenz_05
program ex_clorenz_05
sysuse bkf94I, clear
clorenz exppc, hsize(size) hgroup(zone) dci(yes)
end

cap program drop ex_clorenz_db_05
program ex_clorenz_db_05
sysuse bkf94I, clear
discard
db clorenz
.clorenz_dlg.main.vl_var.setvalue exppc
.clorenz_dlg.main.vn_hhs.setvalue size
.clorenz_dlg.main.vn_hhg.setvalue zone
.clorenz_dlg.main.cb_gt.setvalue yes
end

cap program drop ex_clorenz_06
program ex_clorenz_06
sysuse bkf94I, clear
clorenz exppc, hsize(size) hgroup(zone) type(gen) dif(c1)
end

cap program drop ex_clorenz_db_06
program ex_clorenz_db_06
sysuse bkf94I, clear
discard
db clorenz
.clorenz_dlg.main.vl_var.setvalue exppc
.clorenz_dlg.main.vn_hhs.setvalue size
.clorenz_dlg.main.vn_hhg.setvalue zone
.clorenz_dlg.main.chk_var1.seton
.clorenz_dlg.main.cb_type.setvalue gen
.clorenz_dlg.main.chk_var2.seton
.clorenz_dlg.main.cb_dif.setvalue c1
end


/* EXAMPLES OF DICLORENZ */

cap program drop ex_diclorenz_01
program ex_diclorenz_01
sysuse bkf98I, clear
save data98, replace
sysuse bkf94I, clear
diclorenz exppc exppcz, hsize1(size) file2(data98) hsize2(size)
end

cap program drop ex_diclorenz_db_01
program ex_diclorenz_db_01
sysuse bkf98I, clear
save data98, replace
sysuse bkf94I, clear
discard
db diclorenz
.diclorenz_dlg.isLoading1.setfalse
.diclorenz_dlg.isLoading2.setfalse
.diclorenz_dlg.main.fi_d2.setvalue 2
.diclorenz_dlg.main.file_d2.setvalue data98
GetLevels_DB data98 , mia(en_y_d2  en_hhs_d2 en_rank_d2) ndb(diclorenz)
.diclorenz_dlg.main.vn_y_d1.setvalue exppc
.diclorenz_dlg.main.en_y_d2.setvalue exppcz
.diclorenz_dlg.main.vn_hhs_d1.setvalue size
.diclorenz_dlg.main.en_hhs_d2.setvalue size
.diclorenz_dlg.isLoading1.settrue
.diclorenz_dlg.isLoading2.settrue
end

cap program drop ex_diclorenz_02
program ex_diclorenz_02
sysuse bkf98I, clear
save data98, replace
sysuse bkf94I, clear
diclorenz exppc exppcz, hsize1(size) file2(data98) hsize2(size) type(gen)
end

cap program drop ex_diclorenz_db_02
program ex_diclorenz_db_02
sysuse bkf98I, clear
save data98, replace
sysuse bkf94I, clear
discard
db diclorenz
.diclorenz_dlg.isLoading1.setfalse
.diclorenz_dlg.isLoading2.setfalse
.diclorenz_dlg.main.fi_d2.setvalue 2
.diclorenz_dlg.main.file_d2.setvalue data98
GetLevels_DB data98 , mia(en_y_d2  en_hhs_d2 en_rank_d2) ndb(diclorenz)
.diclorenz_dlg.main.vn_y_d1.setvalue exppc
.diclorenz_dlg.main.en_y_d2.setvalue exppcz
.diclorenz_dlg.main.vn_hhs_d1.setvalue size
.diclorenz_dlg.main.en_hhs_d2.setvalue size
.diclorenz_dlg.main.cb_nor.setvalue gen
.diclorenz_dlg.isLoading1.settrue
.diclorenz_dlg.isLoading2.settrue
end

cap program drop ex_diclorenz_03
program ex_diclorenz_03
sysuse can6, clear
diclorenz X N, conf(lb)
end

cap program drop ex_diclorenz_db_03
program ex_diclorenz_db_03
sysuse can6, clear
discard
db diclorenz
.diclorenz_dlg.main.vn_y_d1.setvalue X
.diclorenz_dlg.main.vn_y_d2.setvalue N
.diclorenz_dlg.confop.cb_ci.setvalue lb
end


/* EXAMPLES OF IMDI */

cap program drop ex_imdi_01
program ex_imdi_01
sysuse imdi_data, clear
imdi nsc_hab nsc_etu nsc_san, hsize(size)
end

cap program drop ex_imdi_db_01
program ex_imdi_db_01
sysuse imdi_data, clear
discard
db imdi
.imdi_dlg.main.cb_dims.setvalue 3
.imdi_dlg.main.vn_dim1.setvalue nsc_hab
.imdi_dlg.main.vn_dim2.setvalue nsc_etu
.imdi_dlg.main.vn_dim3.setvalue nsc_san
.imdi_dlg.main.vn_hhs.setvalue size
end

cap program drop ex_imdi_02
program ex_imdi_02
sysuse imdi_data, clear
imdi nsc_hab nsc_etu nsc_san, hsize(size) hgroup(area) lam1(0.5) lam2(0.5) lam3(0.5)
end

cap program drop ex_imdi_db_02
program ex_imdi_db_02
sysuse imdi_data, clear
discard
db imdi
.imdi_dlg.main.cb_dims.setvalue 3
.imdi_dlg.main.vn_dim1.setvalue nsc_hab
.imdi_dlg.main.vn_dim2.setvalue nsc_etu
.imdi_dlg.main.vn_dim3.setvalue nsc_san
.imdi_dlg.main.vn_hhs.setvalue size
.imdi_dlg.main.vn_hhg.setvalue area
.imdi_dlg.main.en_l1.setvalue 0.5
.imdi_dlg.main.en_l2.setvalue 0.5
.imdi_dlg.main.en_l3.setvalue 0.5
end

cap program drop ex_imdi_03
program ex_imdi_03
sysuse imdi_data, clear
imdi nsc_hab nsc_etu nsc_san, hsize(size) hgroup(area) lambda(0)
end

cap program drop ex_imdi_db_03
program ex_imdi_db_03
sysuse imdi_data, clear
discard
db imdi
.imdi_dlg.main.cb_dims.setvalue 3
.imdi_dlg.main.vn_dim1.setvalue nsc_hab
.imdi_dlg.main.vn_dim2.setvalue nsc_etu
.imdi_dlg.main.vn_dim3.setvalue nsc_san
.imdi_dlg.main.vn_hhs.setvalue size
.imdi_dlg.main.vn_hhg.setvalue area
.imdi_dlg.main.en_l1.setvalue 0
.imdi_dlg.main.en_l2.setvalue 0
.imdi_dlg.main.en_l3.setvalue 0
end


/* EXAMPLES OF EFGTC */

cap program drop ex_efgtc_01
program ex_efgtc_01
sysuse Nigeria_2004I, clear
efgtc source1-source6, tot(income) hsize(hhsize) alpha(0) pline(10000) prc(1)
end

cap program drop ex_efgtc_db_01
program ex_efgtc_db_01
sysuse Nigeria_2004I, clear
discard
db efgtc
.efgtc_dlg.main.vl_var.setvalue source1-source6
.efgtc_dlg.main.vl_totinc.setvalue income
.efgtc_dlg.main.vn_hs.setvalue hhsize
.efgtc_dlg.main.ed_al.setvalue 0
.efgtc_dlg.main.ed_pl.setvalue 10000
.efgtc_dlg.main.ed_prc.setvalue 1
end


/* EXAMPLES OF EFGTG */

cap program drop ex_efgtg_01
program ex_efgtg_01
sysuse Nigeria_2004I, clear
efgtg income, pline(10000) alpha(1) hgroup(education)
end

cap program drop ex_efgtg_db_01
program ex_efgtg_db_01
sysuse Nigeria_2004I, clear
discard
db efgtg
.efgtg_dlg.main.vn_y.setvalue income
.efgtg_dlg.main.ed_pl.setvalue 10000
.efgtg_dlg.main.ed_al.setvalue 1
.efgtg_dlg.main.vn_gr.setvalue education
end


/* EXAMPLES OF EFGTGR */

cap program drop ex_efgtgr_01
program ex_efgtgr_01
sysuse Nigeria_2004I, clear
efgtgr income, hgroup(sector) hsize(hhsize) alpha(1) pline(10000)
end

cap program drop ex_efgtgr_db_01
program ex_efgtgr_db_01
sysuse Nigeria_2004I, clear
discard
db efgtgr
.efgtgr_dlg.main.vn_y.setvalue income
.efgtgr_dlg.main.vn_gr.setvalue sector
.efgtgr_dlg.main.vn_hs.setvalue hhsize
.efgtgr_dlg.main.ed_al.setvalue 1
.efgtgr_dlg.main.ed_pl.setvalue 10000
end


/* EXAMPLES OF EFGTGRO */

cap program drop ex_efgtgro_01
program ex_efgtgro_01
sysuse Nigeria_2004I, clear
efgtgro income, hgroup(sector) hsize(hhsize) alpha(0) pline(10000) appr(all) est(elas)
end

cap program drop ex_efgtgro_db_01
program ex_efgtgro_db_01
sysuse Nigeria_2004I, clear
discard
db efgtgro
.efgtgro_dlg.main.vn_y.setvalue income
.efgtgro_dlg.main.vn_gr.setvalue sector
.efgtgro_dlg.main.vn_hs.setvalue hhsize
.efgtgro_dlg.main.ed_al.setvalue 0
.efgtgro_dlg.main.ed_pl.setvalue 10000
.efgtgro_dlg.main.cb_appr.setvalue all
.efgtgro_dlg.main.cb_est.setvalue elas
end


/* EXAMPLES OF EFGTINE */

cap program drop ex_efgtine_01
program ex_efgtine_01
sysuse Nigeria_2004I, clear
efgtine income, hsize(hhsize) alpha(1) pline(10000) appr(all) est(elas)
end

cap program drop ex_efgtine_db_01
program ex_efgtine_db_01
sysuse Nigeria_2004I, clear
discard
db efgtine
.efgtine_dlg.main.vn_y.setvalue income
.efgtine_dlg.main.vn_hs.setvalue hhsize
.efgtine_dlg.main.ed_al.setvalue 1
.efgtine_dlg.main.ed_pl.setvalue 10000
.efgtine_dlg.main.cb_appr.setvalue all
.efgtine_dlg.main.cb_est.setvalue elas
end


/* EXAMPLES OF EFGTINEQ */

cap program drop ex_efgtineq_01
program ex_efgtineq_01
sysuse Nigeria_2004I, clear
efgtineq income, hgroup(sector) hsize(hhsize) alpha(1) pline(10000)
end

cap program drop ex_efgtineq_db_01
program ex_efgtineq_db_01
sysuse Nigeria_2004I, clear
discard
db efgtineq
.efgtineq_dlg.main.vn_y.setvalue income
.efgtineq_dlg.main.vn_gr.setvalue sector
.efgtineq_dlg.main.vn_hs.setvalue hhsize
.efgtineq_dlg.main.ed_al.setvalue 1
.efgtineq_dlg.main.ed_pl.setvalue 10000
end


/* EXAMPLES OF CFGT */

cap program drop ex_cfgt_01
program ex_cfgt_01
sysuse bkf94I, clear
cfgt exppc expeq, hsize(size) min(0) max(100000)
end

cap program drop ex_cfgt_db_01
program ex_cfgt_db_01
sysuse bkf94I, clear
discard
db cfgt
.cfgt_dlg.main.vl_var.setvalue "exppc expeq"
.cfgt_dlg.main.vn_hhs.setvalue size
.cfgt_dlg.main.ed_min.setvalue 0
.cfgt_dlg.main.ed_max.setvalue 100000
end

cap program drop ex_cfgt_02
program ex_cfgt_02
sysuse bkf94I, clear
cfgt exppc, hsize(size) hgroup(zone) alpha(1) min(0) max(100000) partition(all)
end

cap program drop ex_cfgt_db_02
program ex_cfgt_db_02
sysuse bkf94I, clear
discard
db cfgt
.cfgt_dlg.main.vl_var.setvalue exppc
.cfgt_dlg.main.vn_hhs.setvalue size
.cfgt_dlg.main.vn_hhg.setvalue zone
.cfgt_dlg.main.ed_al.setvalue 1
.cfgt_dlg.main.ed_min.setvalue 0
.cfgt_dlg.main.ed_max.setvalue 100000
.cfgt_dlg.main.ed_part.setvalue all
end

cap program drop ex_cfgt_03
program ex_cfgt_03
sysuse bkf94I, clear
cfgt exppc, hsize(size) hgroup(zone) min(0) max(100000) dci(yes)
end

cap program drop ex_cfgt_db_03
program ex_cfgt_db_03
sysuse bkf94I, clear
discard
db cfgt
.cfgt_dlg.main.vl_var.setvalue exppc
.cfgt_dlg.main.vn_hhs.setvalue size
.cfgt_dlg.main.vn_hhg.setvalue zone
.cfgt_dlg.main.ed_min.setvalue 0
.cfgt_dlg.main.ed_max.setvalue 100000
.cfgt_dlg.main.cb_gt.setvalue yes
end

cap program drop ex_cfgt_04
program ex_cfgt_04
sysuse bkf94I, clear
cfgt exppc, hsize(size) hgroup(zone) min(0) max(100000) dif(c1)
end

cap program drop ex_cfgt_db_04
program ex_cfgt_db_04
sysuse bkf94I, clear
discard
db cfgt
.cfgt_dlg.main.vl_var.setvalue exppc
.cfgt_dlg.main.vn_hhs.setvalue size
.cfgt_dlg.main.vn_hhg.setvalue zone
.cfgt_dlg.main.ed_min.setvalue 0
.cfgt_dlg.main.ed_max.setvalue 100000
.cfgt_dlg.main.chk_var2.seton
.cfgt_dlg.main.cb_dif.setvalue c1
end


/* EXAMPLES OF CPOVERTY */

cap program drop ex_cpoverty_01
program ex_cpoverty_01
sysuse bkf94I, clear
cpoverty exppc, hsize(size) hgroup(zone) pline(41099)
end

cap program drop ex_cpoverty_db_01
program ex_cpoverty_db_01
sysuse bkf94I, clear
discard
db cpoverty
.cpoverty_dlg.main.vl_var.setvalue exppc
.cpoverty_dlg.main.vn_hhs.setvalue size
.cpoverty_dlg.main.vn_hhg.setvalue zone
.cpoverty_dlg.main.ed_pline.setvalue 41099
end

cap program drop ex_cpoverty_02
program ex_cpoverty_02
sysuse bkf94I, clear
cpoverty exppc, hsize(size) hgroup(zone) pline(41099) curve(cpg) partition(all)
end

cap program drop ex_cpoverty_db_02
program ex_cpoverty_db_02
sysuse bkf94I, clear
discard
db cpoverty
.cpoverty_dlg.main.vl_var.setvalue exppc
.cpoverty_dlg.main.vn_hhs.setvalue size
.cpoverty_dlg.main.vn_hhg.setvalue zone
.cpoverty_dlg.main.ed_pline.setvalue 41099
.cpoverty_dlg.main.chk_var1.seton
.cpoverty_dlg.main.cb_type.setvalue cpg
.cpoverty_dlg.main.ed_part.setvalue all
end

cap program drop ex_cpoverty_03
program ex_cpoverty_03
sysuse bkf94I, clear
cpoverty exppc expeq, hsize(size) pline(41099) curve(cpg) dif(c1)
end

cap program drop ex_cpoverty_db_03
program ex_cpoverty_db_03
sysuse bkf94I, clear
discard
db cpoverty
.cpoverty_dlg.main.vl_var.setvalue "exppc expeq"
.cpoverty_dlg.main.vn_hhs.setvalue size
.cpoverty_dlg.main.ed_pline.setvalue 41099
.cpoverty_dlg.main.chk_var1.seton
.cpoverty_dlg.main.cb_type.setvalue cpg
.cpoverty_dlg.main.chk_var2.seton
.cpoverty_dlg.main.cb_dif.setvalue c1
end


/* EXAMPLES OF DICFGT */

cap program drop ex_dicfgt_01
program ex_dicfgt_01
sysuse bkf98I, clear
dicfgt exppc exppc, hsize1(size) cond1(sex==1) hsize2(size) cond2(sex==2) alpha(0) min(0) max(100000)
end

cap program drop ex_dicfgt_db_01
program ex_dicfgt_db_01
sysuse bkf98I, clear
discard
db dicfgt
.dicfgt_dlg.main.vn_y_d1.setvalue exppc
.dicfgt_dlg.main.vn_y_d2.setvalue exppc
.dicfgt_dlg.main.vn_hhs_d1.setvalue size
.dicfgt_dlg.main.chk_cd1.seton
.dicfgt_dlg.main.ed_d1c1.setvalue sex==1
.dicfgt_dlg.main.vn_hhs_d2.setvalue size
.dicfgt_dlg.main.chk_cd2.seton
.dicfgt_dlg.main.ed_d2c1.setvalue sex==2
.dicfgt_dlg.main.ed_al.setvalue 0
.dicfgt_dlg.main.ed_min.setvalue 0
.dicfgt_dlg.main.ed_max.setvalue 100000
end

cap program drop ex_dicfgt_02
program ex_dicfgt_02
sysuse bkf98I, clear
save data98, replace
sysuse bkf94I, clear
dicfgt exppc exppcz, hsize1(size) file2(data98) hsize2(size) alpha(1) min(0) max(100000) partition(200)
end

cap program drop ex_dicfgt_db_02
program ex_dicfgt_db_02
sysuse bkf98I, clear
save data98, replace
sysuse bkf94I, clear
discard
db dicfgt
.dicfgt_dlg.isLoading1.setfalse
.dicfgt_dlg.isLoading2.setfalse
.dicfgt_dlg.main.fi_d2.setvalue 2
.dicfgt_dlg.main.file_d2.setvalue data98
GetLevels_DB data98 , mia(en_y_d2  en_hhs_d2) ndb(dicfgt)
.dicfgt_dlg.main.vn_y_d1.setvalue exppc
.dicfgt_dlg.main.en_y_d2.setvalue exppcz
.dicfgt_dlg.main.vn_hhs_d1.setvalue size
.dicfgt_dlg.main.en_hhs_d2.setvalue size
.dicfgt_dlg.main.ed_al.setvalue 1
.dicfgt_dlg.main.ed_min.setvalue 0
.dicfgt_dlg.main.ed_max.setvalue 100000
.dicfgt_dlg.main.ed_part.setvalue 200
.dicfgt_dlg.isLoading1.settrue
.dicfgt_dlg.isLoading2.settrue
end


/* EXAMPLES OF IMDPOV */

cap program drop ex_imdpov_01
program ex_imdpov_01
sysuse targeting, clear
imdpov tot98eq haz, index(8) pl1(1790) pl2(8) dcut(0.5)
end

cap program drop ex_imdpov_db_01
program ex_imdpov_db_01
sysuse targeting, clear
discard
db imdpov
.imdpov_dlg.main.cb_dims.setvalue 2
.imdpov_dlg.main.vn_dim1.setvalue tot98eq
.imdpov_dlg.main.vn_dim2.setvalue haz
.imdpov_dlg.main.cb_index.setvalue 8
.imdpov_dlg.main.en_pl1.setvalue 1790
.imdpov_dlg.main.en_pl2.setvalue 8
.imdpov_dlg.main.ed_dcut.setvalue 0.5
end


/* EXAMPLES OF IMODA */

cap program drop ex_imoda_01
program ex_imoda_01
sysuse imdi_data, clear
imoda nsc_hab nsc_etu nsc_san, hsize(size) pl1(1) pl2(1) pl3(1) sn1(Housing) sn2(Education) sn3(Health)
end

cap program drop ex_imoda_db_01
program ex_imoda_db_01
sysuse imdi_data, clear
discard
db imoda
.imoda_dlg.main.vn_dim1.setvalue nsc_hab
.imoda_dlg.main.vn_dim2.setvalue nsc_etu
.imoda_dlg.main.vn_dim3.setvalue nsc_san
.imoda_dlg.main.vn_hhs.setvalue size
.imoda_dlg.main.en_pl1.setvalue 1
.imoda_dlg.main.en_pl2.setvalue 1
.imoda_dlg.main.en_pl3.setvalue 1
.imoda_dlg.main.en_sn1.setvalue Housing
.imoda_dlg.main.en_sn2.setvalue Education
.imoda_dlg.main.en_sn3.setvalue Health
end


/* EXAMPLES OF CPROG */

cap program drop ex_cprog_01
program ex_cprog_01
sysuse can6, clear
cprog T, rank(X)
end

cap program drop ex_cprog_db_01
program ex_cprog_db_01
sysuse can6, clear
discard
db cprog
.cprog_dlg.main.vl_com.setvalue T
.cprog_dlg.main.vn_rank.setvalue X
end

cap program drop ex_cprog_02
program ex_cprog_02
sysuse can6, clear
cprog T, rank(X) dci(yes)
end

cap program drop ex_cprog_db_02
program ex_cprog_db_02
sysuse can6, clear
discard
db cprog
.cprog_dlg.main.vl_com.setvalue T
.cprog_dlg.main.vn_rank.setvalue X
.cprog_dlg.main.cb_gt.setvalue yes
end

cap program drop ex_cprog_03
program ex_cprog_03
sysuse can6, clear
cprog B1 B2 B3, rank(X) type(b)
end

cap program drop ex_cprog_db_03
program ex_cprog_db_03
sysuse can6, clear
discard
db cprog
.cprog_dlg.main.vl_com.setvalue "B1 B2 B3"
.cprog_dlg.main.vn_rank.setvalue X
.cprog_dlg.main.cb_type.setvalue b
end

cap program drop ex_cprog_04
program ex_cprog_04
sysuse can6, clear
cprog B1 B2 B3, rank(X) type(b) appr(ir) partition(all)
end

cap program drop ex_cprog_db_04
program ex_cprog_db_04
sysuse can6, clear
discard
db cprog
.cprog_dlg.main.vl_com.setvalue "B1 B2 B3"
.cprog_dlg.main.vn_rank.setvalue X
.cprog_dlg.main.cb_type.setvalue b
.cprog_dlg.main.cb_appr.setvalue ir
.cprog_dlg.main.ed_part.setvalue all
end

cap program drop ex_cprog_05
program ex_cprog_05
sysuse can6, clear
cprog T, rank(X) dgra(0) lres(1) partition(10)
end

cap program drop ex_cprog_db_05
program ex_cprog_db_05
sysuse can6, clear
discard
db cprog
.cprog_dlg.main.vl_com.setvalue T
.cprog_dlg.main.vn_rank.setvalue X
.cprog_dlg.res.chk_op3.setoff
.cprog_dlg.res.chk_op1.seton
.cprog_dlg.main.ed_part.setvalue 10
end


/* EXAMPLES OF CPROGTB */

cap program drop ex_cprogtb_01
program ex_cprogtb_01
sysuse can6, clear
cprogtb B1 T, rank(X)
end

cap program drop ex_cprogtb_db_01
program ex_cprogtb_db_01
sysuse can6, clear
discard
db cprogtb
.cprogtb_dlg.main.vn_comb.setvalue B1
.cprogtb_dlg.main.vn_comt.setvalue T
.cprogtb_dlg.main.vn_rank.setvalue X
end

cap program drop ex_cprogtb_02
program ex_cprogtb_02
sysuse can6, clear
cprogtb B1 T, rank(X) dci(yes)
end

cap program drop ex_cprogtb_db_02
program ex_cprogtb_db_02
sysuse can6, clear
discard
db cprogtb
.cprogtb_dlg.main.vn_comb.setvalue B1
.cprogtb_dlg.main.vn_comt.setvalue T
.cprogtb_dlg.main.vn_rank.setvalue X
.cprogtb_dlg.main.cb_gt.setvalue yes
end

cap program drop ex_cprogtb_03
program ex_cprogtb_03
sysuse can6, clear
cprogtb B1 T, rank(X) appr(ir)
end

cap program drop ex_cprogtb_db_03
program ex_cprogtb_db_03
sysuse can6, clear
discard
db cprogtb
.cprogtb_dlg.main.vn_comb.setvalue B1
.cprogtb_dlg.main.vn_comt.setvalue T
.cprogtb_dlg.main.vn_rank.setvalue X
.cprogtb_dlg.main.cb_appr.setvalue ir
end


/* EXAMPLES OF HIDJA */

cap program drop ex_hidja_01
program ex_hidja_01
sysuse can6, clear
hidja X N, seed(1234)
end

cap program drop ex_hidja_db_01
program ex_hidja_db_01
sysuse can6, clear
discard
db hidja
.hidja_dlg.main.vn_x.setvalue X
.hidja_dlg.main.vn_n.setvalue N
.hidja_dlg.main.ck_se.seton
.hidja_dlg.main.ed_seed.setvalue 1234
end

cap program drop ex_hidja_02
program ex_hidja_02
sysuse can6, clear
hidja X N, rho(3) seed(1234)
end

cap program drop ex_hidja_db_02
program ex_hidja_db_02
sysuse can6, clear
discard
db hidja
.hidja_dlg.main.vn_x.setvalue X
.hidja_dlg.main.vn_n.setvalue N
.hidja_dlg.main.ed_rho.setvalue 3
.hidja_dlg.main.ck_se.seton
.hidja_dlg.main.ed_seed.setvalue 1234
end

cap program drop ex_hidja_03
program ex_hidja_03
sysuse can6, clear
hidja X N, bandwidth(0.1) se(none)
end

cap program drop ex_hidja_db_03
program ex_hidja_db_03
sysuse can6, clear
discard
db hidja
.hidja_dlg.main.vn_x.setvalue X
.hidja_dlg.main.vn_n.setvalue N
.hidja_dlg.main.ed_bw.setvalue 0.1
.hidja_dlg.main.ck_se.setoff
end


/* EXAMPLES OF IPROG */

cap program drop ex_iprog_01
program ex_iprog_01
sysuse can6, clear
iprog T, ginc(X)
end

cap program drop ex_iprog_db_01
program ex_iprog_db_01
sysuse can6, clear
discard
db iprog
.iprog_dlg.main.vl_com.setvalue T
.iprog_dlg.main.vn_rank.setvalue X
end

cap program drop ex_iprog_02
program ex_iprog_02
sysuse can6, clear
iprog B1 B2 B3, ginc(X) type(b)
end

cap program drop ex_iprog_db_02
program ex_iprog_db_02
sysuse can6, clear
discard
db iprog
.iprog_dlg.main.vl_com.setvalue "B1 B2 B3"
.iprog_dlg.main.vn_rank.setvalue X
.iprog_dlg.main.cb_type.setvalue b
end

cap program drop ex_iprog_03
program ex_iprog_03
sysuse can6, clear
iprog B1 B2 B3, ginc(X) type(b) index(rs)
end

cap program drop ex_iprog_db_03
program ex_iprog_db_03
sysuse can6, clear
discard
db iprog
.iprog_dlg.main.vl_com.setvalue "B1 B2 B3"
.iprog_dlg.main.vn_rank.setvalue X
.iprog_dlg.main.cb_type.setvalue b
.iprog_dlg.main.cb_ind.setvalue rs
end


/* EXAMPLES OF CPROPOORD */

cap program drop ex_cpropoord_01
program ex_cpropoord_01
sysuse bkf94I, clear
save file_1994, replace
sysuse bkf98I, clear
save file_1998, replace
cpropoord exppc exppc, file1(file_1994) hsize1(size) file2(file_1998) hsize2(size) crv(1) max(0.9)
end

cap program drop ex_cpropoord_db_01
program ex_cpropoord_db_01
sysuse bkf94I, clear
save file_1994, replace
sysuse bkf98I, clear
save file_1998, replace
discard
db cpropoord
.cpropoord_dlg.isLoading1.setfalse
.cpropoord_dlg.isLoading2.setfalse
.cpropoord_dlg.main.fi_d1.setvalue 2
.cpropoord_dlg.main.fi_d2.setvalue 2
.cpropoord_dlg.main.file_d1.setvalue file_1994
GetLevels_DB file_1994 , mia(en_y_d1  en_hhs_d1) ndb(cpropoord)
.cpropoord_dlg.main.file_d2.setvalue file_1998
GetLevels_DB file_1998 , mia(en_y_d2  en_hhs_d2) ndb(cpropoord)
.cpropoord_dlg.main.en_y_d1.setvalue exppc
.cpropoord_dlg.main.en_y_d2.setvalue exppc
.cpropoord_dlg.main.en_hhs_d1.setvalue size
.cpropoord_dlg.main.en_hhs_d2.setvalue size
.cpropoord_dlg.main.cb_crv.setvalue 1
.cpropoord_dlg.main.ed_max.setvalue 0.9
.cpropoord_dlg.isLoading1.settrue
.cpropoord_dlg.isLoading2.settrue
end

cap program drop ex_cpropoord_02
program ex_cpropoord_02
sysuse bkf94I, clear
save file_1994, replace
sysuse bkf98I, clear
save file_1998, replace
cpropoord exppc exppc, file1(file_1994) hsize1(size) file2(file_1998) hsize2(size) crv(3)
end

cap program drop ex_cpropoord_db_02
program ex_cpropoord_db_02
sysuse bkf94I, clear
save file_1994, replace
sysuse bkf98I, clear
save file_1998, replace
discard
db cpropoord
.cpropoord_dlg.isLoading1.setfalse
.cpropoord_dlg.isLoading2.setfalse
.cpropoord_dlg.main.fi_d1.setvalue 2
.cpropoord_dlg.main.fi_d2.setvalue 2
.cpropoord_dlg.main.file_d1.setvalue file_1994
GetLevels_DB file_1994 , mia(en_y_d1  en_hhs_d1) ndb(cpropoord)
.cpropoord_dlg.main.file_d2.setvalue file_1998
GetLevels_DB file_1998 , mia(en_y_d2  en_hhs_d2) ndb(cpropoord)
.cpropoord_dlg.main.en_y_d1.setvalue exppc
.cpropoord_dlg.main.en_y_d2.setvalue exppc
.cpropoord_dlg.main.en_hhs_d1.setvalue size
.cpropoord_dlg.main.en_hhs_d2.setvalue size
.cpropoord_dlg.main.cb_crv.setvalue 3
.cpropoord_dlg.isLoading1.settrue
.cpropoord_dlg.isLoading2.settrue
end

cap program drop ex_cpropoord_03
program ex_cpropoord_03
sysuse bkf94I, clear
save file_1994, replace
sysuse bkf98I, clear
save file_1998, replace
cpropoord exppc exppc, file1(file_1994) hsize1(size) file2(file_1998) hsize2(size) crv(6) conf(lb)
end

cap program drop ex_cpropoord_db_03
program ex_cpropoord_db_03
sysuse bkf94I, clear
save file_1994, replace
sysuse bkf98I, clear
save file_1998, replace
discard
db cpropoord
.cpropoord_dlg.isLoading1.setfalse
.cpropoord_dlg.isLoading2.setfalse
.cpropoord_dlg.main.fi_d1.setvalue 2
.cpropoord_dlg.main.fi_d2.setvalue 2
.cpropoord_dlg.main.file_d1.setvalue file_1994
GetLevels_DB file_1994 , mia(en_y_d1  en_hhs_d1) ndb(cpropoord)
.cpropoord_dlg.main.file_d2.setvalue file_1998
GetLevels_DB file_1998 , mia(en_y_d2  en_hhs_d2) ndb(cpropoord)
.cpropoord_dlg.main.en_y_d1.setvalue exppc
.cpropoord_dlg.main.en_y_d2.setvalue exppc
.cpropoord_dlg.main.en_hhs_d1.setvalue size
.cpropoord_dlg.main.en_hhs_d2.setvalue size
.cpropoord_dlg.main.cb_crv.setvalue 6
.cpropoord_dlg.confop.cb_ci.setvalue lb
.cpropoord_dlg.isLoading1.settrue
.cpropoord_dlg.isLoading2.settrue
end

cap program drop ex_cpropoord_04
program ex_cpropoord_04
sysuse bkf98I, clear
cpropoord exppc exppcz, hsize1(size) hsize2(size) crv(2) nona(initial)
end

cap program drop ex_cpropoord_db_04
program ex_cpropoord_db_04
sysuse bkf98I, clear
discard
db cpropoord
.cpropoord_dlg.main.vn_y_d1.setvalue exppc
.cpropoord_dlg.main.vn_y_d2.setvalue exppcz
.cpropoord_dlg.main.vn_hhs_d1.setvalue size
.cpropoord_dlg.main.vn_hhs_d2.setvalue size
.cpropoord_dlg.main.cb_crv.setvalue 2
.cpropoord_dlg.main.cb_ref.setvalue initial
end


/* EXAMPLES OF CPROPOORP */

cap program drop ex_cpropoorp_01
program ex_cpropoorp_01
sysuse bkf94I, clear
save file_1994, replace
sysuse bkf98I, clear
save file_1998, replace
cpropoorp exppc exppc, file1(file_1994) hsize1(size) file2(file_1998) hsize2(size) max(60000)
end

cap program drop ex_cpropoorp_db_01
program ex_cpropoorp_db_01
sysuse bkf94I, clear
save file_1994, replace
sysuse bkf98I, clear
save file_1998, replace
discard
db cpropoorp
.cpropoorp_dlg.isLoading1.setfalse
.cpropoorp_dlg.isLoading2.setfalse
.cpropoorp_dlg.main.fi_d1.setvalue 2
.cpropoorp_dlg.main.fi_d2.setvalue 2
.cpropoorp_dlg.main.file_d1.setvalue file_1994
GetLevels_DB file_1994 , mia(en_y_d1  en_hhs_d1) ndb(cpropoorp)
.cpropoorp_dlg.main.file_d2.setvalue file_1998
GetLevels_DB file_1998 , mia(en_y_d2  en_hhs_d2) ndb(cpropoorp)
.cpropoorp_dlg.main.en_y_d1.setvalue exppc
.cpropoorp_dlg.main.en_y_d2.setvalue exppc
.cpropoorp_dlg.main.en_hhs_d1.setvalue size
.cpropoorp_dlg.main.en_hhs_d2.setvalue size
.cpropoorp_dlg.main.ed_max.setvalue 60000
.cpropoorp_dlg.isLoading1.settrue
.cpropoorp_dlg.isLoading2.settrue
end

cap program drop ex_cpropoorp_02
program ex_cpropoorp_02
sysuse bkf94I, clear
save file_1994, replace
sysuse bkf98I, clear
save file_1998, replace
cpropoorp exppc exppc, file1(file_1994) hsize1(size) file2(file_1998) hsize2(size) max(60000) app(rel)
end

cap program drop ex_cpropoorp_db_02
program ex_cpropoorp_db_02
sysuse bkf94I, clear
save file_1994, replace
sysuse bkf98I, clear
save file_1998, replace
discard
db cpropoorp
.cpropoorp_dlg.isLoading1.setfalse
.cpropoorp_dlg.isLoading2.setfalse
.cpropoorp_dlg.main.fi_d1.setvalue 2
.cpropoorp_dlg.main.fi_d2.setvalue 2
.cpropoorp_dlg.main.file_d1.setvalue file_1994
GetLevels_DB file_1994 , mia(en_y_d1  en_hhs_d1) ndb(cpropoorp)
.cpropoorp_dlg.main.file_d2.setvalue file_1998
GetLevels_DB file_1998 , mia(en_y_d2  en_hhs_d2) ndb(cpropoorp)
.cpropoorp_dlg.main.en_y_d1.setvalue exppc
.cpropoorp_dlg.main.en_y_d2.setvalue exppc
.cpropoorp_dlg.main.en_hhs_d1.setvalue size
.cpropoorp_dlg.main.en_hhs_d2.setvalue size
.cpropoorp_dlg.main.ed_max.setvalue 60000
.cpropoorp_dlg.main.cb_papp.setvalue rel
.cpropoorp_dlg.isLoading1.settrue
.cpropoorp_dlg.isLoading2.settrue
end

cap program drop ex_cpropoorp_03
program ex_cpropoorp_03
sysuse bkf94I, clear
save file_1994, replace
sysuse bkf98I, clear
save file_1998, replace
cpropoorp exppc exppc, file1(file_1994) hsize1(size) file2(file_1998) hsize2(size) max(60000) app(rel) order(2) conf(ub)
end

cap program drop ex_cpropoorp_db_03
program ex_cpropoorp_db_03
sysuse bkf94I, clear
save file_1994, replace
sysuse bkf98I, clear
save file_1998, replace
discard
db cpropoorp
.cpropoorp_dlg.isLoading1.setfalse
.cpropoorp_dlg.isLoading2.setfalse
.cpropoorp_dlg.main.fi_d1.setvalue 2
.cpropoorp_dlg.main.fi_d2.setvalue 2
.cpropoorp_dlg.main.file_d1.setvalue file_1994
GetLevels_DB file_1994 , mia(en_y_d1  en_hhs_d1) ndb(cpropoorp)
.cpropoorp_dlg.main.file_d2.setvalue file_1998
GetLevels_DB file_1998 , mia(en_y_d2  en_hhs_d2) ndb(cpropoorp)
.cpropoorp_dlg.main.en_y_d1.setvalue exppc
.cpropoorp_dlg.main.en_y_d2.setvalue exppc
.cpropoorp_dlg.main.en_hhs_d1.setvalue size
.cpropoorp_dlg.main.en_hhs_d2.setvalue size
.cpropoorp_dlg.main.ed_max.setvalue 60000
.cpropoorp_dlg.main.cb_papp.setvalue rel
.cpropoorp_dlg.main.ed_order.setvalue 2
.cpropoorp_dlg.confop.cb_ci.setvalue ub
.cpropoorp_dlg.isLoading1.settrue
.cpropoorp_dlg.isLoading2.settrue
end

cap program drop ex_cpropoorp_04
program ex_cpropoorp_04
sysuse bkf94I, clear
cpropoorp exppc exppc, hsize1(size) hsize2(size) cond1(zone==1) cond2(zone==2) max(60000)
end

cap program drop ex_cpropoorp_db_04
program ex_cpropoorp_db_04
sysuse bkf94I, clear
discard
db cpropoorp
.cpropoorp_dlg.main.vn_y_d1.setvalue exppc
.cpropoorp_dlg.main.vn_y_d2.setvalue exppc
.cpropoorp_dlg.main.vn_hhs_d1.setvalue size
.cpropoorp_dlg.main.vn_hhs_d2.setvalue size
.cpropoorp_dlg.main.chk_cd1.seton
.cpropoorp_dlg.main.ed_d1c1.setvalue zone==1
.cpropoorp_dlg.main.chk_cd2.seton
.cpropoorp_dlg.main.ed_d2c1.setvalue zone==2
.cpropoorp_dlg.main.ed_max.setvalue 60000
end


/* EXAMPLES OF GICUR */

cap program drop ex_gicur_01
program ex_gicur_01
sysuse bkf94I, clear
save file_1994, replace
sysuse bkf98I, clear
save file_1998, replace
gicur exppc exppc, file1(file_1994) hsize1(size) file2(file_1998) hsize2(size)
end

cap program drop ex_gicur_db_01
program ex_gicur_db_01
sysuse bkf94I, clear
save file_1994, replace
sysuse bkf98I, clear
save file_1998, replace
discard
db gicur
.gicur_dlg.isLoading1.setfalse
.gicur_dlg.isLoading2.setfalse
.gicur_dlg.main.fi_d1.setvalue 2
.gicur_dlg.main.fi_d2.setvalue 2
.gicur_dlg.main.file_d1.setvalue file_1994
GetLevels_DB file_1994 , mia(en_y_d1  en_hhs_d1) ndb(gicur)
.gicur_dlg.main.file_d2.setvalue file_1998
GetLevels_DB file_1998 , mia(en_y_d2  en_hhs_d2) ndb(gicur)
.gicur_dlg.main.en_y_d1.setvalue exppc
.gicur_dlg.main.en_y_d2.setvalue exppc
.gicur_dlg.main.en_hhs_d1.setvalue size
.gicur_dlg.main.en_hhs_d2.setvalue size
.gicur_dlg.isLoading1.settrue
.gicur_dlg.isLoading2.settrue
end

cap program drop ex_gicur_02
program ex_gicur_02
sysuse bkf94I, clear
save file_1994, replace
sysuse bkf98I, clear
save file_1998, replace
gicur exppc exppc, file1(file_1994) hsize1(size) file2(file_1998) hsize2(size) min(0.05) max(0.95) conf(lb)
end

cap program drop ex_gicur_db_02
program ex_gicur_db_02
sysuse bkf94I, clear
save file_1994, replace
sysuse bkf98I, clear
save file_1998, replace
discard
db gicur
.gicur_dlg.isLoading1.setfalse
.gicur_dlg.isLoading2.setfalse
.gicur_dlg.main.fi_d1.setvalue 2
.gicur_dlg.main.fi_d2.setvalue 2
.gicur_dlg.main.file_d1.setvalue file_1994
GetLevels_DB file_1994 , mia(en_y_d1  en_hhs_d1) ndb(gicur)
.gicur_dlg.main.file_d2.setvalue file_1998
GetLevels_DB file_1998 , mia(en_y_d2  en_hhs_d2) ndb(gicur)
.gicur_dlg.main.en_y_d1.setvalue exppc
.gicur_dlg.main.en_y_d2.setvalue exppc
.gicur_dlg.main.en_hhs_d1.setvalue size
.gicur_dlg.main.en_hhs_d2.setvalue size
.gicur_dlg.main.ed_min.setvalue 0.05
.gicur_dlg.main.ed_max.setvalue 0.95
.gicur_dlg.confop.cb_ci.setvalue lb
.gicur_dlg.isLoading1.settrue
.gicur_dlg.isLoading2.settrue
end


/* EXAMPLES OF IPROPOOR */

cap program drop ex_ipropoor_01
program ex_ipropoor_01
sysuse bkf94I, clear
save file_1994, replace
sysuse bkf98I, clear
save file_1998, replace
ipropoor exppc exppcz, file1(file_1994) hsize1(size) file2(file_1998) hsize2(size) pline(41099)
end

cap program drop ex_ipropoor_db_01
program ex_ipropoor_db_01
sysuse bkf94I, clear
save file_1994, replace
sysuse bkf98I, clear
save file_1998, replace
discard
db ipropoor
.ipropoor_dlg.isLoading1.setfalse
.ipropoor_dlg.isLoading2.setfalse
.ipropoor_dlg.main.fi_d1.setvalue 2
.ipropoor_dlg.main.fi_d2.setvalue 2
.ipropoor_dlg.main.file_d1.setvalue file_1994
GetLevels_DB file_1994 , mia(en_y_d1  en_hhs_d1) ndb(ipropoor)
.ipropoor_dlg.main.file_d2.setvalue file_1998
GetLevels_DB file_1998 , mia(en_y_d2  en_hhs_d2) ndb(ipropoor)
.ipropoor_dlg.main.en_y_d1.setvalue exppc
.ipropoor_dlg.main.en_y_d2.setvalue exppcz
.ipropoor_dlg.main.en_hhs_d1.setvalue size
.ipropoor_dlg.main.en_hhs_d2.setvalue size
.ipropoor_dlg.main.ed_pl.setvalue 41099
.ipropoor_dlg.isLoading1.settrue
.ipropoor_dlg.isLoading2.settrue
end

cap program drop ex_ipropoor_02
program ex_ipropoor_02
sysuse bkf94I, clear
save file_1994, replace
sysuse bkf98I, clear
save file_1998, replace
ipropoor exppc exppcz, file1(file_1994) hsize1(size) file2(file_1998) hsize2(size) pline(41099) alpha(1)
end

cap program drop ex_ipropoor_db_02
program ex_ipropoor_db_02
sysuse bkf94I, clear
save file_1994, replace
sysuse bkf98I, clear
save file_1998, replace
discard
db ipropoor
.ipropoor_dlg.isLoading1.setfalse
.ipropoor_dlg.isLoading2.setfalse
.ipropoor_dlg.main.fi_d1.setvalue 2
.ipropoor_dlg.main.fi_d2.setvalue 2
.ipropoor_dlg.main.file_d1.setvalue file_1994
GetLevels_DB file_1994 , mia(en_y_d1  en_hhs_d1) ndb(ipropoor)
.ipropoor_dlg.main.file_d2.setvalue file_1998
GetLevels_DB file_1998 , mia(en_y_d2  en_hhs_d2) ndb(ipropoor)
.ipropoor_dlg.main.en_y_d1.setvalue exppc
.ipropoor_dlg.main.en_y_d2.setvalue exppcz
.ipropoor_dlg.main.en_hhs_d1.setvalue size
.ipropoor_dlg.main.en_hhs_d2.setvalue size
.ipropoor_dlg.main.ed_pl.setvalue 41099
.ipropoor_dlg.main.ed_al.setvalue 1
.ipropoor_dlg.isLoading1.settrue
.ipropoor_dlg.isLoading2.settrue
end


/* EXAMPLES OF ITARGETC */

cap program drop ex_itargetc_01
program ex_itargetc_01
sysuse Nigeria_2004I, clear
itargetc income, alpha(0) pline(12000) hsize(hhsize) clist(source1 source2 source3) cnor(yes)
end

cap program drop ex_itargetc_db_01
program ex_itargetc_db_01
sysuse Nigeria_2004I, clear
discard
db itargetc
.itargetc_dlg.main.vl_var.setvalue income
.itargetc_dlg.main.ed_al.setvalue 0
.itargetc_dlg.main.rad_bu3.seton
.itargetc_dlg.main.ed_pline.setvalue 12000
.itargetc_dlg.main.vn_hhs.setvalue hhsize
.itargetc_dlg.main.vn_clist.setvalue "source1 source2 source3"
.itargetc_dlg.main.cb_cnor.setvalue yes
end

cap program drop ex_itargetc_02
program ex_itargetc_02
sysuse Nigeria_2004I, clear
itargetc income, alpha(0) hsize(hhsize) clist(source1 source2 source3) min(0) max(30000) cnor(yes) dci(yes) level(95)
end

cap program drop ex_itargetc_db_02
program ex_itargetc_db_02
sysuse Nigeria_2004I, clear
discard
db itargetc
.itargetc_dlg.main.vl_var.setvalue income
.itargetc_dlg.main.ed_al.setvalue 0
.itargetc_dlg.main.vn_hhs.setvalue hhsize
.itargetc_dlg.main.vn_clist.setvalue "source1 source2 source3"
.itargetc_dlg.main.rad_bu4.seton
.itargetc_dlg.main.ed_min.setvalue 0
.itargetc_dlg.main.ed_max.setvalue 30000
.itargetc_dlg.main.cb_cnor.setvalue yes
.itargetc_dlg.res.cb_gt.setvalue yes
.itargetc_dlg.res.sp_level.setvalue 95
end


/* EXAMPLES OF ITARGETG */

cap program drop ex_itargetg_01
program ex_itargetg_01
sysuse Nigeria_2004I, clear
itargetg income, alpha(0) pline(12000) hsize(hhsize) hgroup(sector) constam(1) cnor(yes)
end

cap program drop ex_itargetg_db_01
program ex_itargetg_db_01
sysuse Nigeria_2004I, clear
discard
db itargetg
.itargetg_dlg.main.vn_y.setvalue income
.itargetg_dlg.main.ed_al.setvalue 0
.itargetg_dlg.main.rad_bu3.seton
.itargetg_dlg.main.ed_pline.setvalue 12000
.itargetg_dlg.main.vn_hs.setvalue hhsize
.itargetg_dlg.main.vn_gr.setvalue sector
.itargetg_dlg.main.ed_cm.setvalue 1
.itargetg_dlg.main.cb_cnor.setvalue yes
end

cap program drop ex_itargetg_02
program ex_itargetg_02
sysuse Nigeria_2004I, clear
itargetg income, hsize(hhsize) hgroup(sector) alpha(0) type(prop) min(0) max(30000)
end

cap program drop ex_itargetg_db_02
program ex_itargetg_db_02
sysuse Nigeria_2004I, clear
discard
db itargetg
.itargetg_dlg.main.vn_y.setvalue income
.itargetg_dlg.main.vn_hs.setvalue hhsize
.itargetg_dlg.main.vn_gr.setvalue sector
.itargetg_dlg.main.ed_al.setvalue 0
.itargetg_dlg.main.cb_ttype.setvalue prop
.itargetg_dlg.main.rad_bu4.seton
.itargetg_dlg.main.ed_min.setvalue 0
.itargetg_dlg.main.ed_max.setvalue 30000
end


/* EXAMPLES OF ITARGETG2D */

cap program drop ex_itargetg2d_01
program ex_itargetg2d_01
sysuse targeting, clear
itargetg2d tot98eq haz, alpha(0) pline1(1790) pline2(8) hgroup(urban92) constam(1) slevel(5) so(10)
end

cap program drop ex_itargetg2d_db_01
program ex_itargetg2d_db_01
sysuse targeting, clear
discard
db itargetg2d
.itargetg2d_dlg.main.vl_var.setvalue tot98eq
.itargetg2d_dlg.main.v2_var.setvalue haz
.itargetg2d_dlg.main.ed_al.setvalue 0
.itargetg2d_dlg.main.ed_pline1.setvalue 1790
.itargetg2d_dlg.main.ed_pline2.setvalue 8
.itargetg2d_dlg.main.vn_hg.setvalue urban92
.itargetg2d_dlg.main.ed_cm.setvalue 1
.itargetg2d_dlg.main.sp_level.setvalue 5
.itargetg2d_dlg.main.spo_level.setvalue 10
end


/* EXAMPLES OF OGTPR */

cap program drop ex_ogtpr_01
program ex_ogtpr_01
sysuse bkf98I, clear
ogtpr exppc, hgroup(gse) hsize(size) alpha(0) pline(80000) trans(4000) ered(1)
end

cap program drop ex_ogtpr_db_01
program ex_ogtpr_db_01
sysuse bkf98I, clear
discard
db ogtpr
.ogtpr_dlg.main.vn_y.setvalue exppc
.ogtpr_dlg.main.vn_gr.setvalue gse
.ogtpr_dlg.main.vn_hs.setvalue size
.ogtpr_dlg.main.ed_al.setvalue 0
.ogtpr_dlg.main.ed_pl.setvalue 80000
.ogtpr_dlg.main.ed_tr.setvalue 4000
.ogtpr_dlg.resop.chk_dif.seton
end

cap program drop ex_ogtpr_02
program ex_ogtpr_02
sysuse bkf98I, clear
ogtpr exppc, hgroup(gse) hsize(size) alpha(0) pline(80000) trans(4000) part(1000) ered(1)
end

cap program drop ex_ogtpr_db_02
program ex_ogtpr_db_02
sysuse bkf98I, clear
discard
db ogtpr
.ogtpr_dlg.main.vn_y.setvalue exppc
.ogtpr_dlg.main.vn_gr.setvalue gse
.ogtpr_dlg.main.vn_hs.setvalue size
.ogtpr_dlg.main.ed_al.setvalue 0
.ogtpr_dlg.main.ed_pl.setvalue 80000
.ogtpr_dlg.main.ed_tr.setvalue 4000
.ogtpr_dlg.main.cb_pti.setvalue fixed
.ogtpr_dlg.main.ed_par.setvalue 1000
.ogtpr_dlg.resop.chk_dif.seton
end


/* EXAMPLES OF UNGROUP */

cap program drop ex_ungroup_01
program ex_ungroup_01
clear
set obs 10
gen p = _n/10
matrix L = (0.024152, 0.060375, 0.104297, 0.155698, 0.214394, 0.282915, 0.363893, 0.464582, 0.603820, 1)
gen lp = L[1,_n]
ungroup p lp, fname(mydata.dta) lorenz(1)
end

cap program drop ex_ungroup_db_01
program ex_ungroup_db_01
clear
set obs 10
gen p = _n/10
matrix L = (0.024152, 0.060375, 0.104297, 0.155698, 0.214394, 0.282915, 0.363893, 0.464582, 0.603820, 1)
gen lp = L[1,_n]
discard
db ungroup
.ungroup_dlg.main.vn_p.setvalue p
.ungroup_dlg.main.vn_lp.setvalue lp
.ungroup_dlg.main.fname.setvalue mydata.dta
.ungroup_dlg.main.chk_lor.seton
end

cap program drop ex_ungroup_02
program ex_ungroup_02
clear
set obs 10
gen p = _n/10
matrix L = (0.024152, 0.060375, 0.104297, 0.155698, 0.214394, 0.282915, 0.363893, 0.464582, 0.603820, 1)
gen lp = L[1,_n]
gen share = 100*(lp - cond(_n == 1, 0, lp[_n-1]))
ungroup p share, share mean(41000) dist(gqlc) fname(mydata2.dta)
end

cap program drop ex_ungroup_db_02
program ex_ungroup_db_02
clear
set obs 10
gen p = _n/10
matrix L = (0.024152, 0.060375, 0.104297, 0.155698, 0.214394, 0.282915, 0.363893, 0.464582, 0.603820, 1)
gen lp = L[1,_n]
gen share = 100*(lp - cond(_n == 1, 0, lp[_n-1]))
discard
db ungroup
.ungroup_dlg.main.vn_p.setvalue p
.ungroup_dlg.main.vn_lp.setvalue share
.ungroup_dlg.main.chk_share.seton
.ungroup_dlg.main.ed_mean.setvalue 41000
.ungroup_dlg.main.cb_dist.setvalue gqlc
.ungroup_dlg.main.fname.setvalue mydata2.dta
end

