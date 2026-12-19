/*************************************************************************/
/* DASP  : Distributive Analysis Stata Package  (version 2.3)            */
/*************************************************************************/
/* Conceived and programmed by Dr. Araar Abdelkrim  (2006-2012)          */
/* Universite Laval, Quebec, Canada                                      */
/* email : aabd@ecn.ulaval.ca                                            */
/* Phone : 1 418 656 7507                                                */
/*************************************************************************/
/* module  : clorenzs2d                                                  */
/*************************************************************************/

#delim ;
set more off;
capture program drop cilorenz2d;
program define cilorenz2d, rclass;
version 9.2;
syntax namelist [,  HS1(string) HS2(string) RANK1(string) RANK2(string) MIN(real 0)
MAX(real 1) TYpe(string) LEVEL(real 95) CONF(string)];
/* DASP 3.10: the whole curve in one pass of Mata (_dasp_kern), with the standard errors of svy: ratio */
_dasp_kern;
preserve;
tokenize `namelist';
qui _dasp_df;
local fr=`r(N_units)'-`r(N_strata)';
local lvl=(100-`level')/100;
if ("`conf'"=="ts") local lvl=`lvl'/2;
local tt=invttail(`fr',`lvl');
dis "ESTIMATION IN PROGRESS";
cap drop if `1'  >=.;
cap drop if `2'  >=.;
cap drop if `hs1' >=.;
cap drop if `hs2' >=.;
qui svyset;
local hweight "`r(wvar)'";
tempvar fw1 fw2;
qui gen double `fw1'=`hs1';
qui gen double `fw2'=`hs2';
if (`"`hweight'"'~="") {;
qui replace `fw1'=`fw1'*`hweight';
qui replace `fw2'=`fw2'*`hweight';
};
mata: _dk_svlor("`1'", "`hs1'", "`fw1'", "`rank1'", "`2'", "`hs2'", "`fw2'", "`rank2'", `min', `max', "`type'", `tt', "_res");
restore;
end;

capture program drop cilorenz2;
program define cilorenz2, rclass;
version 9.2;
syntax  varlist(min=1 max=1) [, hs(varname) rank(varname) min(real 0) max(real 1) type(string)];
/* DASP 3.10: the whole curve in one pass of Mata (_dasp_kern), with the standard errors of svy: ratio */
_dasp_kern;
tokenize `varlist';
preserve;
cap drop if `1'  >=.;
cap drop if `hs' >=.;
qui svyset;
local hweight "`r(wvar)'";
tempvar fw;
qui gen double `fw'=`hs';
if (`"`hweight'"'~="") qui replace `fw'=`fw'*`hweight';
/* the share, the ordinate and its variance */
mata: _dk_svlor("`1'", "`hs'", "`fw'", "`rank'", "", "", "", "", `min', `max', "`type'", 0, "_res");
mata: st_matrix("_res", (st_matrix("_res")[., (1, 2)], st_matrix("_res")[., 3] :^ 2));
restore;
end;

capture program drop diclorenz;
program define diclorenz, rclass;
version 9.2;
syntax  namelist(min=2 max=2) [, 
FILE1(string) FILE2(string)
RANK1(string) RANK2(string) 
HSize1(string) HSize2(string)  
COND1(string) COND2(string) 
type(string) LEVEL(real 95)  CONF(string) LRES(int 0) SRES(string) 
 MIN(real 0) MAX(real 1) DGRA(int 1) DHOL(int 1) SGRA(string) EGRA(string) *];
/* One file only: the other distribution is the data in memory, kept in a temporary file before any use of the
   file given (DASP 3.10; before, with file1() alone, the data in memory were replaced by file1 and the command
   compared file1 with itself). */
tempfile _dasp_mem;
if ((`"`file1'"'=="") + (`"`file2'"'=="") == 1) {;
 cap qui save `_dasp_mem';
 if _rc {; di as err "One distribution is the data in memory, but they cannot be kept (no data in memory?)."; exit 459; };
 if (`"`file1'"'=="") local file1 `"`_dasp_mem'"';
 if (`"`file2'"'=="") local file2 `"`_dasp_mem'"';
};



if ("`type'"=="")  local type="nor";
if ("`conf'"=="")  local conf="ts";
  _get_gropts , graphopts(`options') getallowed(conf_area_opts conf_line_opts dif_line_opts hor_line_opts);
        local options `"`s(graphopts)'"';
        local conf_area_opts `"`s(conf_area_opts)'"';
        local conf_line_opts `"`s(conf_line_opts)'"';
        local dif_line_opts `"`s(dif_line_opts)'"';
        local hor_line_opts `"`s(hor_line_opts)'"';
qui count;
if (`r(N)'<101) set obs 101;
	
global indica=3;
tokenize `namelist';

                                    local tit="Lorenz";
if ("`rank1'"~="" & "`rank2'" ~="") local tit="Concentration";
if ("`rank1'"=="" & "`rank2'" ~="") local tit="Lorenz and concentration";
if ("`rank1'"~="" & "`rank2'" =="") local tit="Concentration and Lorenz";

preserve;
if ( (`"`file1'"'=="" & `"`file2'"'=="") | (`"`file1'"'==`"`file2'"')  ) {;
if (`"`file1'"'~="") use `"`file1'"', replace;


tempvar cd1;
cap drop _ths1;
qui gen _ths1=1;
if ( "`hsize1'"!="") qui replace _ths1=`hsize1';
if ( "`cond1'"!="") {;
gen `cd1'=`cond1';
qui replace _ths1=_ths1*`cd1';
qui sum `cd1';
if (`r(sum)'==0) {;
dis as error "With the condition(s) of distribution_1, the number of observations is 0.";
exit;
};
};

tempvar cd2;
cap drop _ths2;
qui gen _ths2=1;
if ( "`hsize2'"!="") qui replace _ths2=`hsize2';
if ( "`cond2'"!="") {;
gen `cd2'=`cond2';
qui replace _ths2=_ths2*`cd2';
qui sum `cd2';
if (`r(sum)'==0) {;
dis as error "With the condition(s) of distribution_2, the number of observations is 0.";
exit;
};
};


_dasp_wvar;
if ( "`r(settings)'"==", clear") qui svyset _n, vce(linearized);

cilorenz2d `1' `2' ,  hs1(_ths1) hs2(_ths2) rank1(`rank1') rank2(`rank2')   min(`min') max(`max') type(`type')  level(`level') conf(`conf');

svmat double _res;
cap matrix drop _res;
rename _res1 _corx;
rename _res2 _dif;
rename _res3 _std;
rename _res4 _lb;
rename _res5 _ub;
};


// second stage

if !( (`"`file1'"'=="" & `"`file2'"'=="") | (`"`file1'"'==`"`file2'"')  ) {;

if ("`file1'" !="") use `"`file1'"', replace;
tempvar cd1;
cap drop _ths1;
qui gen _ths1=1;

if ( "`hsize1'"!="") qui replace _ths1=`hsize1';
dis "ESTIMATION IN PROGRESS";
global counter=0;
if ( "`cond1'"!="") {;
gen `cd1'=`cond1';
qui replace _ths1=_ths1*`cd1';
qui sum `cd1';
if (`r(sum)'==0) {;
dis as error "With the condition(s) of distribution_1, the number of observations is 0.";
exit;
};
};

_dasp_wvar;
if ( "`r(settings)'"==", clear") qui svyset _n, vce(linearized);

cilorenz2 `1' ,  hs(_ths1 ) rank(`rank1') min(`min') max(`max') type(`type');

matrix _res_a=_res;
matrix drop _res;


if ("`file2'" !="") use `"`file2'"', replace;
global counter=50;
tempvar cd2;
cap drop _ths2;
qui gen _ths2=1;
if ( "`hsize2'"!="") qui replace _ths2=`hsize2';
if ( "`cond2'"!="") {;
gen `cd2'=`cond2';
qui replace _ths2=_ths2*`cd2';
qui sum `cd2';
if (`r(sum)'==0) {;
dis as error " With the condition(s) of distribution_2 the number of observations is 0.";
exit;
};
};
_dasp_wvar;
if ( "`r(settings)'"==", clear") qui svyset _n, vce(linearized);
cilorenz2 `2' ,  hs(_ths2 ) rank(`rank2')  min(`min') max(`max') type(`type');
matrix _res_b=_res;
matrix   drop _res;

svmat double _res_a;
matrix drop _res_a;
svmat double _res_b;
matrix drop _res_b;
rename _res_a1 _corx;
qui gen _dif = _res_b2-_res_a2;
qui gen _std = (_res_a3+_res_b3)^0.5;

local lvl=(100-`level')/100;
if ("`conf'"=="ts") local lvl=`lvl'/2;
local tt=invnorm(`lvl');
qui gen _lb=_dif+`tt'*_std;
qui gen _ub=_dif-`tt'*_std;
};

dis "END: WAIT FOR THE GRAPH...";

local m5 = (`max'-`min')/5;
gen _nl=0;
qui keep in 1/101;

                   local mylist = "_corx _dif _std _lb _ub";
if("`conf'"=="lb") local mylist = "_corx _dif _std _lb";
if("`conf'"=="ub") local mylist = "_corx _dif _std _ub"; 

if( `lres' == 1) {;
set more off;
list `mylist';
};

local drhline = "";
if (`dhol'==1) local drhline ="(line   _nl _corx,  clcolor(gs9) lpattern(solid) `hor_line_opts')";
quietly {;
if (`dgra'!=0) {;


if("`conf'"=="ts") {;
twoway 
(rarea _lb _ub _corx, sort 
blwidth(none)
fcolor(blue) 
fintensity(12) 
legend(order(1 "Confidence interval"))
`conf_area_opts'
) 
(line _dif _corx, sort 
lcolor(black) 
lpattern(solid) 
legend(order(1 "Confidence interval (`level' %)" 2 "Estimated difference"))
title("Difference Between `tit' Curves")
xtitle("Percentile")
plotregion(margin(zero))
xscale(range(`min' `max'))
xlabel(`min'(`m5')`max', labsize(small))
ylabel(, labsize(small))
plotregion(margin(zero))
graphregion(fcolor(white))
legend(size(small))
 xlabel(, nogrid)
 ylabel(, nogrid)
 graphregion(margin(medium))
`dif_line_opts'
`options'
)
`drhline'
; 
};

if("`conf'"=="lb") {;

twoway 
(
line  _dif _corx,
title("Difference between `tit' Curves")
xtitle("Percentile")
xscale(range(`min' `max'))
xlabel(`min'(`m5')`max')
plotregion(margin(zero))
legend(
label(1 "Difference")
label(2 "Lower bound of `level'% confidence interval")
label(3 "Null horizontal line")
)
lcolor(black) 
lpattern(solid) 

plotregion(margin(zero))
graphregion(fcolor(white))
legend(size(small))
 xlabel(, nogrid)
 ylabel(, nogrid)
 graphregion(margin(medium))

`options'
`dif_line_opts'
)
( line  _lb _corx, 
lcolor(black) 
lpattern(dash) 
`conf_line_opts')
`drhline'
;
};

if("`conf'"=="ub") {;

twoway
(
line  _dif _corx,
title("Difference between `tit' Curves")
xtitle("Percentile")
xscale(range(`min' `max'))
xlabel(`min'(`m5')`max')
plotregion(margin(zero))
legend(
label(1 "Difference")
label(2 "Upper bound of `level'% confidence interval")
label(3 "Null horizontal line")
)
lcolor(black) 
lpattern(solid) 

plotregion(margin(zero))
graphregion(fcolor(white))
legend(size(small))
 xlabel(, nogrid)
 ylabel(, nogrid)
 graphregion(margin(medium))

`options'
`dif_line_opts'
)
(line  _ub _corx, 
lcolor(black) 
lpattern(dash) 
`conf_line_opts')
`drhline'
;
};


};
cap matrix drop _xx;
if( "`sres'" ~= "") {;
keep  `mylist';
save `"`sres'"', replace;
};

if( "`sgra'" ~= "") {;
graph save `"`sgra'"', replace;
};

if( "`egra'" ~= "") {;
graph export `"`egra'"', replace;
};

};



restore;

end;



