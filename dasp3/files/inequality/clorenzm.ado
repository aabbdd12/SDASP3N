/*************************************************************************/
/* DASP  : Distributive Analysis Stata Package  (version 2.3)            */
/*************************************************************************/
/* Conceived and programmed by Dr. Araar Abdelkrim  (2006-2012)          */
/* Universite Laval, Quebec, Canada                                      */
/* email : aabd@ecn.ulaval.ca                                            */
/* Phone : 1 418 656 7507                                                */
/*************************************************************************/
/* module  : clorenzsm                                                    */
/*************************************************************************/

#delim ;

capture program drop clorenzsm2;
program define clorenzsm2, rclass;
version 9.2;
syntax varlist(min=1)[,  RANK(varname) FW(string) HS(string) HGroup(varname) NG(int 1)   type(string)  MIN(real 0) MAX(real 1) CONF(string) LEVEL(real 95) ];
/* DASP 3.10: the whole curve in one pass of Mata (_dasp_kern), with the standard errors of svy: ratio */
_dasp_kern;
preserve;
tokenize `varlist';
tempvar yyy;
gen double `yyy'=`1';
if ("`hgroup'" ~="") qui keep if (`hgroup'==`ng');
cap drop if `yyy'>=.;
cap drop if `hs' >=.;
qui _dasp_df;
local fr=`r(N_units)'-`r(N_strata)';
local lvl=(100-`level')/100;
if ("`conf'"=="ts") local lvl=`lvl'/2;
local tt=invttail(`fr',`lvl');
mata: _dk_svlor("`yyy'", "`hs'", "`fw'", "`rank'", "", "", "", "", `min', `max', "`type'", `tt', "_xx");
restore;
end;

capture program drop clorenzm;
program define clorenzm, rclass;
version 9.2;
syntax varlist [,  
RANK(varname) HSize(varname) HGroup(varname)   
 type(string) DIF(string)  
LRES(int 0) SRES(string) 
MIN(real 0) MAX(real 1)
CONF(string) LEVEL(real 95)
DGRA(int 1) 
SGRA(string) EGRA(string) DCI(string)  *];

set more off;
if ("`type'"=="")  local type="nor";
if ("`conf'"=="")  local conf="ts";

  _get_gropts , graphopts(`options') ;
        local options `"`s(graphopts)'"';

if ("`hgroup'"!="") {;
preserve;
capture {;
local lvgroup:value label `hgroup';
if ("`lvgroup'"!="") {;
uselabel `lvgroup' , replace;
qui count;
forvalues i=1/`r(N)' {;
local tem=value[`i'];
local grlab`tem' = label[`i'];
};
};
};
restore;
preserve;
qui tabulate `hgroup', matrow(gn);
svmat long gn;
global indica=r(r);
tokenize `varlist';
};

if ("`hgroup'"=="") {;
tokenize `varlist';
_nargs    `varlist';
preserve;
};


if (`min' < 0) {;
 di as err "min should be >=0"; exit;
};
if (`max' > 1) {;
 di as err "max should be <=1"; exit;
};

if (`max' <= `min') {;
 di as err "max should be greater than min"; exit;
};



qui svyset ;
if ( "`r(settings)'"==", clear") qui svyset _n, vce(linearized);

tempvar hs;
gen `hs'=1;
if ("`hsize'"    ~="")      qui replace `hs'=`hsize';


if ("`min'"  =="")          local min =0;
if ("`max'"  =="")          local max =1;
if ("`type'"  =="")         local type ="yes";
qui count;
if (r(N)<101) qui set obs 101;

local hweight=""; 
_dasp_wvar; 
local hweight=`"`e(wvar)'"';
cap ereturn clear; 

tempvar fw;
qui gen double `fw'=`hs';
if (`"`hweight'"'~="") qui replace `fw'=`fw'*`hweight';


dis "ESTIMATION IN PROGRESS";

local color1 blue;
local color2 red;
local color3 green;
local color4 yellow;
local color5 orange;
local color6 pink;


forvalues k = 1/$indica {;
                    local _cory  = "`_cory'" + " _cory`k'";
if ("`conf'"=="ts") local mcmd = "`mcmd'" + "(rarea  _coryl`k'  _coryu`k' _corx, fcolor(`color`k''%14 lcolor(none) ) lcolor(white%0)  graphregion(fcolor(white) margin(medlarge)) ) ";


if ("`hgroup'"=="") {;
local label`k'   = "``k''";
dis "Computation for variable -> ``k''"; 
clorenzsm2  ``k'', fw(`fw') hs(`hs')  type(`type') min(`min')  
max(`max') conf(`conf') level(`level') rank(`rank');
};


if ("`hgroup'"!="") {;
local kk = gn1[`k'];
local label`k'   = "Group: `kk'";
local labelv  : label (`hgroup') `kk';
if (length("`labelv'")>2) local label`k'="`labelv'";
dis "Computation for the group -> `label`k''"; 
clorenzsm2  `1', fw(`fw') hs(`hs') hgroup(`hgroup') ng(`kk') type(`type') min(`min') 
max(`max') conf(`conf') level(`level') rank(`rank');
};

svmat double _xx;
if ("`conf'"=="ts") {;
 rename _xx4 _coryl`k';
 rename _xx5 _coryu`k';
};

if ("`conf'"=="lb"){;
rename _xx4 _cory`k';
};

if ("`conf'"=="ub"){;
 rename _xx5 _cory`k';
};

cap drop _xx*;


};

dis "END: WAIT FOR THE GRAPH...";

qui keep in 1/101;
gen _nl=0;
local pas = (`max'-`min')/100;
local m5 = (`max'-`min')/5;
local step=(`max'-`min')/100;
gen _corx = `min'+(_n-1)*`step';



if( `lres' == 1) {;
set more off;
list _corx _cory*;
};


/*                      local titcur = "Lorenz";
if ("`rank'"~="")     local titcur = "Concentration";
if ("`type'"=="gen")  local titcur = "Generalized `titcur'";
*/
local cl=1;
if ("`rank'"!=""){;
forvalues k = 1/$indica {;
 local cl = `cl'*("``k''"!="`rank'");
};
};

local tit1="Lorenz"; 
local tit2="L"; 
local tit3="";
local tit4="";
if ("`rank'"!="" & `cl'!=2) {;
local tit1="Concentration";
local tit2="C";
if (`cl'==0 & "`hgroup'"=="" )  local tit1="Lorenz and Concentration";
};
if ("`type'"=="gen") {;
local tit3="Generalised ";
local tit4="G";
};
if ("`type'"=="abs") {;
local tit4="A";
local tit3="Absolute ";
};
if ("`dif'"=="c1") {;
local tit0="Difference Between ";
};
local tit_s="";
if ($indica>1) local tit_s="s";
local ftitle = "`tit0'`tit3'"+"`tit1' Curve`tit_s'";


local ytitle = "`tit4'`tit2'(p)";
if (`cl'==0 & "`hgroup'"=="") local ytitle = "`tit4'L(p) & `tit4'C(p)";
if (("`dif'"=="ds") & ("`type'"~="gen") & ("`type'"~="abs")  & ("`group'"=="") ) {;
local ftitle = "Deficit share curve`tit_s'";
local ytitle = "p - `tit4'`tit2'(p)";
if (`cl'==0 & "`hgroup'"=="" )  local ytitle = "p - `tit4'L(p) & p - `tit4'C(p) ";
};

                      local typeb = "Lower";
if ("`conf'"=="ub")   local typeb = "Upper";

if (`dgra'!=0) {;

if ("`type'"=="" | "`type'"=="nor" ) {;
if ("`conf'"=="ts"){;
twoway (line  _corx  _corx, lpattern(solid)) `mcmd' , 
legend(
label(1 "45° Line")
label(2 `label1')
label(3 `label2')
label(4 `label3')
label(5 `label4')
label(6 `label5')
label(7 `label6')
label(8 `label7')
label(9 `label8')
label(10 `label9')
label(11 `label10')
label(12 `label11')
label(13 `label12')
)
title(`ftitle')
xtitle("Percentiles")
subtitle("Confidence interval(`level'%)")
xtitle("Percentile (p)") 
ytitle(`ytitle') 
xscale(range(`min' `max'))
xlabel(`min'(`m5')`max', labsize(small))
ylabel(, labsize(small))
plotregion(margin(zero)  ilcolor(black) ilwidth(vthin) ilpattern(solid) ilalign(outside))
graphregion(margin(medlarge))
legend(size(medsmall))
 xlabel(, nogrid)
 ylabel(, nogrid)

`options'
;
};

if ("`conf'"~="ts") {;
twoway (line  _corx  _corx, lpattern(solid)  graphregion(fcolor(white) margin(medlarge)))  (line `_cory'  _corx)   , 
legend(
label(1 "45° Line")
label(2 `label1')
label(3 `label2')
label(4 `label3')
label(5 `label4')
label(6 `label5')
label(7 `label6')
label(8 `label7')
label(9 `label8')
label(10 `label9')
label(11 `label10')
label(12 `label11')
label(13 `label12')
)
title(`ftitle')
xtitle("Percentiles")
subtitle("`typeb' bound(`level'%)")
xtitle("Percentile (p)") 
ytitle(`ytitle') 
xscale(range(`min' `max'))
xlabel(`min'(`m5')`max', labsize(small))
ylabel(, labsize(small))
plotregion(margin(zero)  ilcolor(black) ilwidth(vthin) ilpattern(solid) ilalign(outside))
graphregion(margin(medlarge))
legend(size(medsmall))
 xlabel(, nogrid)
 ylabel(, nogrid)
`options'
;
};

};

if ("`type'"=="gen" | "`type'"=="abs" ) {;
if ("`conf'"=="ts"){;
twoway `mcmd' , 
legend(
label(1 `label1')
label(2 `label2')
label(3 `label3')
label(4 `label4')
label(5 `label5')
label(6 `label6')
label(7 `label7')
label(8 `label8')
label(9 `label9')
label(10 `label10')
label(11 `label11')
label(12 `label12')
)
title(`ftitle')
xtitle("Percentiles")
subtitle("Confidence interval(`level'%)")
xtitle("Percentile (p)") 
ytitle(`ytitle') 
xscale(range(`min' `max'))
xlabel(`min'(`m5')`max', labsize(small))
ylabel(, labsize(small))
plotregion(margin(zero)  ilcolor(black) ilwidth(vthin) ilpattern(solid) ilalign(outside))
graphregion(margin(medlarge))
legend(size(medsmall))
 xlabel(, nogrid)
 ylabel(, nogrid)
`options'
;
};

if ("`conf'"~="ts") {;
twoway (line `_cory'  _corx,  graphregion(fcolor(white) margin(medlarge)))  , 
legend(
label(1 `label1')
label(2 `label2')
label(3 `label3')
label(4 `label4')
label(5 `label5')
label(6 `label6')
label(7 `label7')
label(8 `label8')
label(9 `label9')
label(10 `label10')
label(11 `label11')
label(12 `label12')
)
title(`ftitle')
subtitle("`typeb' bound(`level'%)")
xtitle(Percentiles (p)) 
ytitle(`ytitle') 
xscale(range(`min' `max'))
xlabel(`min'(`m5')`max', labsize(small))
ylabel(, labsize(small))
plotregion(margin(zero)  ilcolor(black) ilwidth(vthin) ilpattern(solid) ilalign(outside))
graphregion(margin(medlarge))
legend(size(medsmall))
 xlabel(, nogrid)
 ylabel(, nogrid)
`options'
;
};

};

};

cap matrix drop _xx;
if( "`sres'" ~= "") {;
keep _corx _cory*;
save `"`sres'"', replace;
};

if( "`sgra'" ~= "") {;
graph save `"`sgra'"', replace;
};

if( "`egra'" ~= "") {;
graph export `"`egra'"', replace;
};





end;





