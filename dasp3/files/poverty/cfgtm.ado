/*************************************************************************/
/* DASP  : Distributive Analysis Stata Package  (version 2.3)            */
/*************************************************************************/
/* Conceived and programmed by Dr. Araar Abdelkrim  (2006-2012)          */
/* Universite Laval, Quebec, Canada                                       */
/* email : aabd@ecn.ulaval.ca                                            */
/* Phone : 1 418 656 7507                                                */
/*************************************************************************/
/* module  : cfgtsm                                                      */
/*************************************************************************/

#delim ;


capture program drop fgtsm2;
program define fgtsm2, rclass;
version 9.2;
args hs yyy al type min max conf level;
/* DASP 3.10: the whole curve in one pass of Mata (_dasp_kern), with the standard errors of svy: ratio */
_dasp_kern;
preserve;
cap drop if `yyy'>=.;
qui _dasp_df;
local fr=`r(N_units)'-`r(N_strata)';
local lvl=(100-`level')/100;
if ("`conf'"=="ts") local lvl=`lvl'/2;
local tt=invttail(`fr',`lvl');
local nor = ("`type'"=="nor");
mata: _dk_svfgt("`yyy'", "`hs'", "", "", `min', `max', `al', `nor', `tt', "_xx");
matrix _xx = _xx[1..., 2..5];
restore;
end;


capture program drop cfgtm;
program define cfgtm, rclass;
version 9.2;
syntax varlist [,  
HSize(varname) HGroup(varname)   
type(string) 
ALpha(real 0)  
LRES(int 0) SRES(string) 
MIN(real 0) MAX(real 10000)
CONF(string) LEVEL(real 95)
DGRA(int 1)  DIF(string)
SGRA(string) EGRA(string) DCI(string) *];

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
gen `fw'=`hs';
if (`"`hweight'"'~="") qui replace `fw'=`fw'*`hweight';


dis "ESTIMATION IN PROGRESS";

qui count;
if (r(N)<101) qui set obs 101;


if ("`conf'"=="ts") local ytitle = "CI_FGT(z, {&alpha} = `alpha')";
if ("`conf'"=="lb") local ytitle = "LB_FGT(z, {&alpha} = `alpha')";
if ("`conf'"=="ub") local ytitle = "UB_FGT(z, {&alpha} = `alpha')";				   
				   

				   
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
tempvar hs;
gen `hs'=1;
if ("`hsize'"   ~="")      replace `hs'=`hsize';
if ("`hgroup'"  ~="")      replace `hs'=`hs'*(`hgroup'==`ngroup');
fgtsm2 `hs' ``k'' `alpha' `type' `min' `max' `conf' `level';
};


if ("`hgroup'"!="") {;
local kk = gn1[`k'];
local label`k'   = "Group: `kk'";
local labelv  : label (`hgroup') `kk';
if (length("`labelv'")>2) local label`k'="`labelv'";
dis "Computation for the group -> `label`k''"; 
tempvar  hst; 
qui gen `hst'=`hs'*(`hgroup'==`kk');
fgtsm2 `hst' `1' `alpha' `type' `min' `max' `conf' `level';
};

svmat double _xx;
if ("`conf'"=="ts") {;
 rename _xx3 _coryl`k';
 rename _xx4 _coryu`k';
};

if ("`conf'"=="lb"){;
rename _xx3 _cory`k';
};

if ("`conf'"=="ub"){;
 rename _xx4 _cory`k';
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

                      local titcur = "FGT";
                      local typeb =  "Lower";
if ("`conf'"=="ub")   local typeb =  "Upper";

if (`dgra'!=0) {;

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
title("`titcur' Curve(s)")
subtitle("Confidence interval(`level'%)")
ytitle(`ytitle')
xtitle(Poverty line (z)) 
xscale(range(`min' `max'))
xlabel(`min'(`m5')`max', labsize(small))
ylabel(, labsize(small))
plotregion(margin(zero))
graphregion(margin(medlarge))
legend(size(medsmall))
`options'
;
};

if ("`conf'"~="ts") {;
line `_cory'  _corx, 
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
title("`titcur' Curve(s)")
subtitle("`typeb' bound(`level'%)")
ytitle(`ytitle')
xtitle(Poverty line (z)) 
ylabel(, labsize(small))
plotregion(margin(zero))
legend(size(medsmall))
 xlabel(, nogrid)
 ylabel(, nogrid)
 ylabel(, labsize(small))
plotregion(margin(zero))
legend(size(medsmall))
graphregion(fcolor(white) margin(medlarge))
`options'
;
};

if("`conf'"=="ub") {;
twoway 
(
line  `_cory' _corx, 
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
title("`titcur' Curve(s)")
subtitle("`typeb' bound(`level'%)")
ytitle(`ytitle')
xscale(range(`min' `max'))
xlabel(`min'(`m5')`max')
plotregion(margin(zero))
graphregion(margin(medlarge))
legend(size(medsmall))
ytitle(`ytitle')
xtitle(Poverty line (z)) 
ylabel(, labsize(small))
plotregion(margin(zero))
legend(size(medsmall))
 xlabel(, nogrid)
 ylabel(, nogrid)
 ylabel(, labsize(small))
plotregion(margin(zero))
legend(size(medsmall))
graphregion(fcolor(white) margin(medlarge))
`dif_line_opts'
`options'
)
;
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







