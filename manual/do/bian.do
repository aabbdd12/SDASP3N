* DASP 3.10, user manual, section 14.1: bian
* Benefit incidence analysis
*
* Run the lines in their order, one block after the other.
* The data come with DASP. If sysuse does not find them, type once: add_data_examples


*------------------------------------------------------------------------------
* The unit cost and the benefit
*------------------------------------------------------------------------------
clear
input hh income size eligible users area expend
1 1200 7 3 2 1 14000
2 2500 4 2 2 1 14000
3 1800 5 5 3 1 14000
4  900 6 3 2 2 12000
5 3100 4 2 1 2 12000
end
bian income, approach(2) frq1(users) sz1(eligible) in1(area) din1(expend) ///
      bgen(1) dtab1(0) dtab2(0) dtab3(0)
list hh users area expend _UB_Sec_1 _B_Sec_1, noobs


*------------------------------------------------------------------------------
* Peru, 1994: the frequencies
*------------------------------------------------------------------------------
sysuse perede94I, clear
bian exppc, mainlab(Public education) frq1(frq_prim) sz1(el_prim) lbs1(Primary) ///
      frq2(frq_sec) sz2(el_sec) lbs2(Secondary)


*------------------------------------------------------------------------------
* Peru, 1994: the public expenditures
*------------------------------------------------------------------------------
gen double x = size*weight*3800
qui sum x
display "Primary: " %15.0fc 0.03*0.352*r(sum) "    Secondary: " %15.0fc 0.03*0.212*r(sum)
sum pri_pub_exp sec_pub_exp, format

bian exppc, mainlab(Public education) approach(2) frq1(frq_prim) sz1(el_prim) ///
      din1(pri_pub_exp) lbs1(Primary) frq2(frq_sec) sz2(el_sec) din2(sec_pub_exp) ///
      lbs2(Secondary) dtab1(0)


*------------------------------------------------------------------------------
* The quintiles of the persons, and the standard errors
*------------------------------------------------------------------------------
bian exppc, mainlab(Public education) approach(2) frq1(frq_prim) sz1(el_prim) ///
      din1(pri_pub_exp) lbs1(Primary) frq2(frq_sec) sz2(el_sec) din2(sec_pub_exp) ///
      lbs2(Secondary) hsize(size) dste(1) dtab2(0) dtab3(0)

bian exppc, mainlab(Public education) approach(2) frq1(frq_prim) sz1(el_prim) ///
      din1(pri_pub_exp) lbs1(Primary) frq2(frq_sec) sz2(el_sec) din2(sec_pub_exp) ///
      lbs2(Secondary) hsize(size) dste(1) dtab1(0) dtab2(0)


*------------------------------------------------------------------------------
* The figures
*------------------------------------------------------------------------------
bian exppc, mainlab(Public education) approach(2) frq1(frq_prim) sz1(el_prim) ///
      din1(pri_pub_exp) lbs1(Primary) frq2(frq_sec) sz2(el_sec) din2(sec_pub_exp) ///
      lbs2(Secondary) hsize(size) dtab1(0) dtab2(0) dtab3(0) dgra(1 2 3 4) dci(yes)


*------------------------------------------------------------------------------
* The concentration curve of the benefits
*------------------------------------------------------------------------------
bian exppc, approach(2) frq1(frq_prim) sz1(el_prim) din1(pri_pub_exp) ///
      frq2(frq_sec) sz2(el_sec) din2(sec_pub_exp) bgen(1) dtab1(0) dtab2(0) dtab3(0)
gen benefit = _B_All/size
clorenz exppc benefit, hsize(size) rank(exppc)
