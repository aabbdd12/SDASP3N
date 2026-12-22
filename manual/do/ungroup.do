* DASP 3.10, user manual, section 15.1: ungroup
* From a table to a sample
*
* Run the lines in their order, one block after the other.
* The data come with DASP. If sysuse does not find them, type once: add_data_examples
* This file saves data in the working folder.


*------------------------------------------------------------------------------
* A table of the deciles
*------------------------------------------------------------------------------
clear
input p lp
0.1 0.024152
0.2 0.060375
0.3 0.104297
0.4 0.155698
0.5 0.214394
0.6 0.282915
0.7 0.363893
0.8 0.464582
0.9 0.603820
1.0 1.000000
end
save mytable, replace
ungroup p lp, fname(mysample)

use mysample, clear
ineq _y, index(gini)


*------------------------------------------------------------------------------
* The shares of the classes and the mean income
*------------------------------------------------------------------------------
clear
input p share
0.1 2.4152
0.2 3.6223
0.3 4.3922
0.4 5.1401
0.5 5.8696
0.6 6.8521
0.7 8.0978
0.8 10.0689
0.9 13.9238
1.0 39.6180
end
ungroup p share, share mean(1000) fname(mysample) dtab(0)
use mysample, clear
sum _y
ipov _y, pline(500)


*------------------------------------------------------------------------------
* More observations at the two ends
*------------------------------------------------------------------------------
use mytable, clear
ungroup p lp, pbot(10) bnobs(1000) ptop(10) tnobs(1000) nobs(2800) fname(mysample) dtab(0)
use mysample, clear
svyset [pw=_w]
ineq _y, index(gini)


*------------------------------------------------------------------------------
* Burkina Faso, 1994: what the table keeps, and what it loses
*------------------------------------------------------------------------------
sysuse bkf94I, clear
qui sum exppc [aw=size*weight]
display "Mean expenditure: " %9.0f r(mean)
clorenz exppc, hsize(size) partition(10) lres(1) dgra(0) sres(deciles)

use deciles, clear
drop if _corx == 0
rename (_corx _cory1) (p lp)
ungroup p lp, nobs(10000) mean(72783) fname(sample94) dtab(0)

ungroup p lp, nobs(10000) mean(72783) dist(gqlc) fname(sample94q) dtab(0)
sysuse bkf94I, clear
gen double w = size*weight
gen double y = exppc
gen src = 1
append using sample94
replace src = 2 if src == .
append using sample94q
replace src = 3 if src == .
replace y = _y if src > 1
qui sum w if src == 1
replace w = w/r(sum) if src == 1
replace w = 1/10000 if src > 1
label define src 1 "True data" 2 "Sample, lnorm" 3 "Sample, gqlc"
label values src src
svyset [pw=w]
cdensity y, hgroup(src) min(0) max(150000) xtitle("Expenditure per person")
