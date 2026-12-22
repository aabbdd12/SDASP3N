/*************************************************************************/
/* DASP  : Distributive Analysis Stata Package  (version 2.3)            */
/*************************************************************************/
/* Conceived and programmed by Dr. Araar Abdelkrim  (2006-2012)          */
/* Universite Laval, Quebec, Canada                                      */
/* email : aabd@ecn.ulaval.ca                                            */
/* Phone : 1 418 656 7507                                                */
/*************************************************************************/
/* module  : cfgts2d                                                     */
/*************************************************************************/

#delim ;
set more off;
capture program drop cifgt2d;
program define cifgt2d, rclass;
version 9.2;
syntax namelist [,  HSize1(string) HSize2(string) AL(real 0) MIN(string)
MAX(string) TYpe(string) LEVEL(real 95) CONF(string) NP(int 101) AT(string)];
local atarg "";
if ("`at'" != "") local atarg `", st_matrix("`at'")"';
/* DASP 3.10: the whole curve in one pass of Mata (_dasp_kern), with the standard errors of svy: ratio */
_dasp_kern;
tokenize `namelist';
qui _dasp_df;
local fr=`r(N_units)'-`r(N_strata)';
local lvl=(100-`level')/100;
if ("`conf'"=="ts") local lvl=`lvl'/2;
local tt=invttail(`fr',`lvl');
local nor = ("`type'"=="nor");
mata: _dk_svfgt("`1'", "`hsize1'", "`2'", "`hsize2'", `min', `max', `al', `nor', `tt', "_res", `np'`atarg');
end;



capture program drop cifgt2;
program define cifgt2, rclass;
version 9.2;
syntax varlist [,  HSize(string)  AL(real 0) MIN(string)
MAX(string) TYpe(string) NP(int 101) AT(string)];
local atarg "";
if ("`at'" != "") local atarg `", st_matrix("`at'")"';
/* DASP 3.10: the whole curve in one pass of Mata (_dasp_kern), with the standard errors of svy: ratio */
_dasp_kern;
tokenize `varlist';
local nor = ("`type'"=="nor");
/* the line, the estimate and its variance */
mata: _dk_svfgt("`1'", "`hsize'", "", "", `min', `max', `al', `nor', 0, "_res", `np'`atarg');
mata: _dk_keep("_res", (_dk_kept("_res")[., (1, 2)], _dk_kept("_res")[., 3] :^ 2));
end;

capture program drop dicfgt;
program define dicfgt, rclass;
version 9.2;
/* the estimates of the user (e()) are put aside, and given back at the end: a curve does not clear them; with xval(), the curve writes its own */
tempname _ue;
_estimates hold `_ue', restore nullok;
global dasp_hold "`_ue'";
syntax  namelist(min=2 max=2) [, 
FILE1(string) FILE2(string) 
HSize1(string) HSize2(string) ALpha(real 0) 
 COND1(string) COND2(string) 
type(string) LEVEL(real 95)  CONF(string) LRES(int 0) SRES(string) 
 MIN(string) MAX(string) DGRA(int 1) DHOL(int 1) SGRA(string) EGRA(string) PARTition(string) DEC(string) XVAL(string) *];
/* The two distributions are copied in two frames, dropped at the end of the command (an error too). */
tempname _dasp_f1 _dasp_f2;
tempfile _dasp_m1 _dasp_m2;
_dasp_files `_dasp_f1' `_dasp_f2' `"`_dasp_m1'"' `"`_dasp_m2'"' `"`file1'"' `"`file2'"' "`: word 1 of `namelist'' `hsize1'" "`: word 2 of `namelist'' `hsize2'";



if ("`type'"=="")  local type="nor";
if ("`conf'"=="")  local conf="ts";
if (`"`min'"'=="") local min=0;
if (`"`max'"'=="" & `"`xval'"'=="") {;
/* without max(): the highest of the 95th percentiles of the two distributions, a round number */
_dasp_qmax `namelist', file1(`"`file1'"') file2(`"`file2'"') hsize1(`hsize1') hsize2(`hsize2') cond1(`"`cond1'"') cond2(`"`cond2'"');
local max = r(max);
};
if (`alpha' < 0) {;
di as err "alpha() must be 0 or more";
exit 198;
};
_dasp_cvchk, type(`type') types(nor not) conf(`conf') dci(yes) level(`level') partition(`partition') min(`min') max(`max');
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
capture numlist "`xval'", sort`=cond("`type'" == "nor", " range(>0)", "")';
if (_rc) {;
di as err "xval() must be one or more poverty lines`=cond("`type'" == "nor", ", above 0", "")'";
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
dis as error " With condition(s) of distribution_1, the number of observations is 0.";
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
dis as error " With condition(s) of distribution_2, the number of observations is 0.";
exit 2000;
};
};


_dasp_wvar;
if ( "`r(settings)'"==", clear") qui svyset _n, vce(linearized);

cifgt2d `1' `2' ,  hsize1(_ths1) hsize2(_ths2) min(`min') max(`max')
al(`alpha') type(`type')  level(`level') conf(`conf') np(`np') `atopt';

mata: _dk_tosv("_res", "_res");
rename _res1 _pline;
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
dis as error " With condition(s) of distribution_1, the number of observations is 0.";
exit 2000;
};
};

_dasp_wvar;
if ( "`r(settings)'"==", clear") qui svyset _n, vce(linearized);

cifgt2 `1' ,  hsize(_ths1 ) min(`min') max(`max') al(`alpha') type(`type') np(`np') `atopt';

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
dis as error " With condition(s) of distribution_2 the number of observations is 0.";
exit 2000;
};
};
_dasp_wvar;
if ( "`r(settings)'"==", clear") qui svyset _n, vce(linearized);
cifgt2 `2' ,  hsize(_ths2 )  min(`min') max(`max') al(`alpha') type(`type') np(`np') `atopt';
mata: _dk_keep("_res_b", _dk_kept("_res"));
qui _dasp_df; local _dfb = r(N_units) - r(N_strata);
mata: _dk_dropk("_res");

mata: _dk_tosv("_res_a", "_res_a");
mata: _dk_tosv("_res_b", "_res_b");
rename _res_a1 _pline;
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
local what "`=cond("`type'" == "nor" | `alpha' == 0, "FGT", "Not normalised FGT")'_2(z) - FGT_1(z), `=uchar(945)' = `alpha'";
local ttl "Difference between FGT curves";
mata: _dk_keep("_xvd", st_data((1, `np'), ("_pline", "_dif", "_std", "_lb", "_ub")));
_dasp_xvtab _xvd, cmd(dicfgt) names(`"Difference"') values(`xval') xname(z) what(`what') title(`ttl') level(`level') conf(`conf') dec(`dec');
return add;
exit;
};
local mylist "_pline _dif _std `=cond("`conf'"=="ub", "", "_lb")' `=cond("`conf'"=="lb", "", "_ub")'";
label variable _pline "Poverty line (z)"; label variable _dif "Estimated difference"; label variable _std "Standard error";
label variable _lb "Lower bound (`level'%)"; label variable _ub "Upper bound (`level'%)";
if (`lres' == 1) _dasp_cvlist _dif, x(_pline) ste(_std) `=cond("`conf'"=="ub", "", "low(_lb)")' `=cond("`conf'"=="lb", "", "upp(_ub)")' level(`level') dec(`dec');
tempvar _nl; qui gen double `_nl' = 0; label variable `_nl' "No difference";
if (`dgra' != 0 | `"`sgra'`egra'"' != "") {;
_dasp_curve _dif, dif x(_pline) low(_lb) upp(_ub) conf(`conf') level(`level') title("Difference between FGT curves") subtitle("(α = `alpha')") ytitle("Difference") xtitle("Poverty line (z)")
min(`min') max(`max') `=cond(`dhol' == 1, "ref(`_nl')", "")'  sgra(`"`sgra'"') egra(`"`egra'"')
aopts(`conf_area_opts') bopts(`conf_line_opts') lopts(`dif_line_opts') ropts(`hor_line_opts') opts(`options');
};
cap matrix drop _xx;
if (`"`sres'"' != "") {;
keep `mylist';
label data "dicfgt: the points of the difference of the curves";
qui save `"`sres'"', replace;
};
restore;

end;



