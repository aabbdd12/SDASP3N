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
MAX(real 1) TYpe(string) LEVEL(real 95) CONF(string) NP(int 101) AT(string)];
local atarg "";
if ("`at'" != "") local atarg `", st_matrix("`at'")"';
/* DASP 3.10: the whole curve in one pass of Mata (_dasp_kern), with the standard errors of svy: ratio */
_dasp_kern;
preserve;
tokenize `namelist';
qui _dasp_df;
local fr=`r(N_units)'-`r(N_strata)';
local lvl=(100-`level')/100;
if ("`conf'"=="ts") local lvl=`lvl'/2;
local tt=invttail(`fr',`lvl');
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
mata: _dk_svlor("`1'", "`hs1'", "`fw1'", "`rank1'", "`2'", "`hs2'", "`fw2'", "`rank2'", `min', `max', "`type'", `tt', "_res", `np'`atarg');
restore;
end;

capture program drop cilorenz2;
program define cilorenz2, rclass;
version 9.2;
syntax  varlist(min=1 max=1) [, hs(varname) rank(varname) min(real 0) max(real 1) type(string) np(int 101) at(string)];
local atarg "";
if ("`at'" != "") local atarg `", st_matrix("`at'")"';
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
mata: _dk_svlor("`1'", "`hs'", "`fw'", "`rank'", "", "", "", "", `min', `max', "`type'", 0, "_res", `np'`atarg');
mata: _dk_keep("_res", (_dk_kept("_res")[., (1, 2)], _dk_kept("_res")[., 3] :^ 2));
restore;
end;

capture program drop diclorenz;
program define diclorenz, rclass;
version 9.2;
/* the estimates of the user (e()) are put aside, and given back at the end: a curve does not clear them; with xval(), the curve writes its own */
tempname _ue;
_estimates hold `_ue', restore nullok;
global dasp_hold "`_ue'";
syntax  namelist(min=2 max=2) [, ETHIC(string) 
FILE1(string) FILE2(string)
RANK1(string) RANK2(string) 
HSize1(string) HSize2(string)  
COND1(string) COND2(string) 
type(string) LEVEL(real 95)  CONF(string) LRES(int 0) SRES(string) 
 MIN(real 0) MAX(real 1) DGRA(int 1) DHOL(int 1) SGRA(string) EGRA(string) PARTition(string) DEC(string) XVAL(string) *];
_dasp_ethic "`ethic'" `0';
/* The two distributions are copied in two frames, dropped at the end of the command (an error too). */
tempname _dasp_f1 _dasp_f2;
tempfile _dasp_m1 _dasp_m2;
_dasp_files `_dasp_f1' `_dasp_f2' `"`_dasp_m1'"' `"`_dasp_m2'"' `"`file1'"' `"`file2'"' "`: word 1 of `namelist'' `hsize1' `rank1'" "`: word 2 of `namelist'' `hsize2' `rank2'";



if ("`type'"=="")  local type="nor";
if ("`conf'"=="")  local conf="ts";
_dasp_cvchk, type(`type') types(nor gen abs) conf(`conf') dci(yes) level(`level') partition(`partition') min(`min') max(`max') low(0) upp(1);
local part = r(part);
if (`part' == 0) {;
di as err "partition() must be a number with the confidence intervals";
exit 198;
};
local np = `part' + 1;
local xv = ("`xval'" != "");
if (`xv' & (`lres' == 1 | `"`sres'`sgra'`egra'"' != "")) {;
di as err "xval() gives a table: lres(), sres(), sgra() and egra() are for the curves";
exit 198;
};
local atopt "";
if (`xv') {;
capture numlist "`xval'", sort range(>=0 <=1);
if (_rc) {;
di as err "xval() must be one or more values of p, between 0 and 1";
exit 198;
};
local xval "`r(numlist)'";
local min : word 1 of `xval';
if (`"`max'"'=="") local max : word `: word count `xval'' of `xval';
};
if (`xv') {;
local np : word count `xval';
tempname AT;
matrix `AT' = (`=subinstr("`xval'", " ", "\", .)');
local atopt "at(`AT')";
};
  _get_gropts , graphopts(`options') getallowed(conf_area_opts conf_line_opts dif_line_opts hor_line_opts);
        local options `"`s(graphopts)'"';
        local conf_area_opts `"`s(conf_area_opts)'"';
        local conf_line_opts `"`s(conf_line_opts)'"';
        local dif_line_opts `"`s(dif_line_opts)'"';
        local hor_line_opts `"`s(hor_line_opts)'"';
qui count;
if (r(N) < `np') qui set obs `np';
	
global indica=3;
tokenize `namelist';

                                    local tit="Lorenz";
if ("`rank1'"~="" & "`rank2'" ~="") local tit="concentration";
if ("`rank1'"=="" & "`rank2'" ~="") local tit="Lorenz and concentration";
if ("`rank1'"~="" & "`rank2'" =="") local tit="concentration and Lorenz";

preserve;
if ( (`"`file1'"'=="" & `"`file2'"'=="") | (`"`file1'"'==`"`file2'"')  ) {;
if (`"`file1'"'~="") _dasp_use `"`file1'"';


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
exit 2000;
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
exit 2000;
};
};


_dasp_wvar;
if ( "`r(settings)'"==", clear") qui svyset _n, vce(linearized);

cilorenz2d `1' `2' ,  hs1(_ths1) hs2(_ths2) rank1(`rank1') rank2(`rank2')   min(`min') max(`max') type(`type')  level(`level') conf(`conf') np(`np') `atopt';

mata: _dk_tosv("_res", "_res");
rename _res1 _corx;
rename _res2 _dif;
rename _res3 _std;
rename _res4 _lb;
rename _res5 _ub;
};


// second stage

if !( (`"`file1'"'=="" & `"`file2'"'=="") | (`"`file1'"'==`"`file2'"')  ) {;

if ("`file1'" !="") _dasp_use `"`file1'"';
tempvar cd1;
cap drop _ths1;
qui gen _ths1=1;

if ( "`hsize1'"!="") qui replace _ths1=`hsize1';
global counter=0;
if ( "`cond1'"!="") {;
gen `cd1'=`cond1';
qui replace _ths1=_ths1*`cd1';
qui sum `cd1';
if (`r(sum)'==0) {;
dis as error "With the condition(s) of distribution_1, the number of observations is 0.";
exit 2000;
};
};

_dasp_wvar;
if ( "`r(settings)'"==", clear") qui svyset _n, vce(linearized);

cilorenz2 `1' ,  hs(_ths1 ) rank(`rank1') min(`min') max(`max') type(`type') np(`np') `atopt';

mata: _dk_keep("_res_a", _dk_kept("_res"));
qui _dasp_df; local _dfa = r(N_units) - r(N_strata);
mata: _dk_dropk("_res");


if ("`file2'" !="") _dasp_use `"`file2'"';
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
exit 2000;
};
};
_dasp_wvar;
if ( "`r(settings)'"==", clear") qui svyset _n, vce(linearized);
cilorenz2 `2' ,  hs(_ths2 ) rank(`rank2')  min(`min') max(`max') type(`type') np(`np') `atopt';
mata: _dk_keep("_res_b", _dk_kept("_res"));
qui _dasp_df; local _dfb = r(N_units) - r(N_strata);
mata: _dk_dropk("_res");

mata: _dk_tosv("_res_a", "_res_a");
mata: _dk_tosv("_res_b", "_res_b");
rename _res_a1 _corx;
qui gen double _dif= _res_b2-_res_a2;
qui gen double _std= (_res_a3+_res_b3)^0.5;

local lvl=(100-`level')/100;
if ("`conf'"=="ts") local lvl=`lvl'/2;
local tt=-invttail(`_dfa' + `_dfb', `lvl');
qui gen double _lb=_dif+`tt'*_std;
qui gen double _ub=_dif-`tt'*_std;
};

qui keep in 1/`np';
if (`xv') {;
* xval(): the difference at the values asked, in a table, with its standard error (no graph);
local w1 = cond("`type'"=="gen", "G", cond("`type'"=="abs", "A", "")) + cond("`rank1'"~="", "C", "L");
local w2 = cond("`type'"=="gen", "G", cond("`type'"=="abs", "A", "")) + cond("`rank2'"~="", "C", "L");
local what "`w2'_2(p) - `w1'_1(p)";
local ttl "Difference between `=cond("`type'"=="gen", "generalised ", cond("`type'"=="abs", "absolute ", ""))'`tit' curves";
mata: _dk_keep("_xvd", st_data((1, `np'), ("_corx", "_dif", "_std", "_lb", "_ub")));
_dasp_xvtab _xvd, cmd(diclorenz) names(`"Difference"') values(`xval') xname(p) what(`what') title(`ttl') level(`level') conf(`conf') dec(`dec');
return add;
exit;
};
local mylist "_corx _dif _std `=cond("`conf'"=="ub", "", "_lb")' `=cond("`conf'"=="lb", "", "_ub")'";
label variable _corx "Percentiles (p)"; label variable _dif "Estimated difference"; label variable _std "Standard error";
label variable _lb "Lower bound (`level'%)"; label variable _ub "Upper bound (`level'%)";
if (`lres' == 1) _dasp_cvlist _dif, x(_corx) ste(_std) `=cond("`conf'"=="ub", "", "low(_lb)")' `=cond("`conf'"=="lb", "", "upp(_ub)")' level(`level') dec(`dec');
tempvar _nl; qui gen double `_nl' = 0; label variable `_nl' "No difference";
if (`dgra' != 0 | `"`sgra'`egra'"' != "") {;
_dasp_curve _dif, dif x(_corx) low(_lb) upp(_ub) conf(`conf') level(`level') title("Difference between `=cond("`type'"=="gen", "generalised ", cond("`type'"=="abs", "absolute ", ""))'`tit' curves")  ytitle("Difference") xtitle("Percentiles (p)")
min(`min') max(`max') `=cond(`dhol' == 1, "ref(`_nl')", "")' frame sgra(`"`sgra'"') egra(`"`egra'"')
aopts(`conf_area_opts') bopts(`conf_line_opts') lopts(`dif_line_opts') ropts(`hor_line_opts') opts(`options');
};
cap matrix drop _xx;
if (`"`sres'"' != "") {;
keep `mylist';
label data "diclorenz: the points of the difference of the curves";
qui save `"`sres'"', replace;
};
restore;

end;



