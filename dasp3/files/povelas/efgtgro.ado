/*************************************************************************/
/* DASP  : Distributive Analysis Stata Package  (version 2.3)            */
/*************************************************************************/
/* Conceived and programmed by Dr. Araar Abdelkrim  (2006-2012)          */
/* Universite Laval, Quebec, Canada                                       */
/* email : aabd@ecn.ulaval.ca                                            */
/* Phone : 1 418 656 7507                                                */
/*************************************************************************/
/* module  : efgtgro                                                      */
/*************************************************************************/



#delim ;
/*************************************************************************/
/* DASP  : Distributive Analysis Stata Package  (version 2.0  )          */
/*************************************************************************/
/* Conceived and programmed by Dr. Araar Abdelkrim   (2006-2012)          */
/* Universit Laval, Quebec, Canada                                      */
/* email : aabd@ecn.ulaval.ca                                            */
/* Phone : 1 418 656 7507                                                */
/*************************************************************************/
/* module  : cdensity10000                                                */
/*************************************************************************/

#delim ;

capture program drop efgtgro2;
program define efgtgro2, rclass;
version 9.2;
syntax varlist [,  FWeight(string) HSize(string) HGroup(varname)
 GNumber(int -1) glabel(string) AL(real 0) PL(string)  appr(string) EST(string) PERC(real 1)];
/* DASP 3.10: in one call of Mata (_dk_elas in _dasp_kern); the numerical approach integrates the kernel density exactly */
tokenize `varlist';
_dasp_kern;
preserve;
tempvar hs hst sw;
qui gen double `hs' =`hsize';
qui gen double `hst'=`hsize';
if (`gnumber'!=-1)    qui replace `hs'  =`hs'*(`hgroup'==`gnumber');
qui svyset;
local hweight "`r(wvar)'";
qui gen double `sw' = 1;
if (`"`hweight'"'~="") qui replace `sw' = `hweight';
local semi = ("`est'" == "smelas");
tempname E;
mata: _dk_elas("`1'", "`hs'", "`hst'", "`sw'", `al', `pl', "`appr'", `semi', 0, `perc', `perc', 1, "`E'");
if "`appr'" == "analytic" return scalar est = el(`E',1,1);
if "`appr'" == "simulated" return scalar est = el(`E',1,2);
if "`appr'" == "lnmodel" return scalar est = el(`E',1,3);
if "`appr'" == "numeric" return scalar est = el(`E',1,4);
if "`appr'" == "all" return scalar est = el(`E',1,4);
if "`appr'" == "all" return scalar est1 = el(`E',1,1);
if "`appr'" == "all" return scalar est2 = el(`E',1,2);
if "`appr'" == "all" return scalar est3 = el(`E',1,3);
if "`appr'" == "all" return scalar est4 = el(`E',1,4);
restore;
end;






capture program drop gefgtgro2;
program define gefgtgro2, rclass;
version 9.2;
syntax varlist [,  FWeight(string) HSize(string) HGroup(varname)
 GNumber(int -1) glabel(string) AL(real 0) PL(string)  appr(string)  EST(string) MIN(real 0) MAX(real 100)];
/* DASP 3.10: in one call of Mata (_dk_elas in _dasp_kern); the numerical approach integrates the kernel density exactly */
tokenize `varlist';
_dasp_kern;
preserve;
tempvar hs hst sw;
qui gen double `hs' =`hsize';
qui gen double `hst'=`hsize';
if (`gnumber'!=-1)    qui replace `hs'  =`hs'*(`hgroup'==`gnumber');
qui svyset;
local hweight "`r(wvar)'";
qui gen double `sw' = 1;
if (`"`hweight'"'~="") qui replace `sw' = `hweight';
local semi = ("`est'" == "smelas");
mata: _dk_elas("`1'", "`hs'", "`hst'", "`sw'", `al', `pl', "`appr'", `semi', 0, `min', `max', 101, "_xx");
if "`appr'" == "analytic" matrix _xx = _xx[1..., 1];
if "`appr'" == "simulated" matrix _xx = _xx[1..., 2];
if "`appr'" == "lnmodel" matrix _xx = _xx[1..., 3];
if "`appr'" == "numeric" matrix _xx = _xx[1..., 4];
if "`appr'" == "all" matrix _xx = (_xx[1..., 1], _xx[1..., 2], _xx[1..., 3], _xx[1..., 4]);
restore;
end;






capture program drop efgtgro;
program define efgtgro, rclass;
version 9.2;
/* the estimates of the user (e()) are put aside: given back at the end, unless the command leaves its own; the tables drawn are kept for e() */
local _full0 `"`0'"';
tempname _ue;
_estimates hold `_ue', restore nullok;
global dasp_hold "`_ue'";
_dasp_tab keep;
syntax varlist [,   
HSize(string) 
HGroup(varname)
ALpha(real 0) 
PLine(string)  
appr(string) 
EST(string)
PERC(real 1)
DEC(int 6)
MIN(string) 
MAX(string)
LRES(int 0)  
SRES(string) 
DGRA(int 1) 
SGRA(string) 
EGRA(string) *
];
_dasp_chkel, pline(`pline') alpha(`alpha');
/* the observations with a missing value are left out, with a warning; the command then runs on the others */
qui _dasp_left `varlist' `hsize' `hgroup', count;
if (r(N) > 0) {;
preserve;
_dasp_left `varlist' `hsize' `hgroup';
efgtgro `0';
capture _estimates drop `_ue';
return add;
exit;
};
if ("`pline'" != "") {;
capture confirm number `pline';
if (_rc) {;
di as err "option pline() incorrectly specified: the poverty line is a number";
exit 198;
};
};

if ("`hgroup'"!="") _dasp_hgnum `hgroup';
_get_gropts , graphopts(`options') ; local options `"`s(graphopts)'"';


if ("`appr'" =="")          local appr ="analytic";
if ("`est'" =="")          local est ="elas";
if (!inlist("`appr'","analytic","simulated","lnmodel","numeric","all")) {;
di as err "option appr() incorrectly specified: analytic, simulated, lnmodel, numeric or all";
exit 198;
};
if (!inlist("`est'","elas","smelas")) {;
di as err "option est() incorrectly specified: elas or smelas";
exit 198;
};
if ("`appr'"=="lnmodel" & !inlist(`alpha',0,1)) {;
di as err "the log-normal model gives the elasticities for alpha(0) and alpha(1) only";
exit 198;
};
if ("`appr'"=="all" & "`max'"!="" & ("`hgroup'"!="" | `: word count `varlist''>1)) {;
di as err "appr(all) draws the curves of one variable for the whole population: choose one approach";
exit 198;
};
if ("`est'" =="elas")      local perc = 1;


local ll=0;

qui svyset ;
if ( "`r(settings)'"==", clear") qui svyset _n, vce(linearized);




/* ERRORS */



if ("`hgroup'"!="") {;

preserve;
capture {;
local lvgroup:value label `hgroup';
if ("`lvgroup'"!="") {;
uselabel `lvgroup' , clear;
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

if (`"`appr'"'=="all" & "`dgr'"	== "yes" ) {;
global indicas = 4;
global indica  = 1;

};

tempvar Variable Estimate Estimate1 Estimate2 Estimate3 Estimate4 PL;
qui gen `Variable'="";
qui gen double `Estimate'=0;
qui gen `Estimate1'=0;
qui gen `Estimate2'=0;
qui gen `Estimate3'=0;
qui gen `Estimate4'=0;
qui gen `PL'=0;

tempvar _ths _fw;

qui gen `_ths'=1;
if ( "`hsize'"!="") qui replace `_ths'=`hsize';
qui gen `_fw'=`_ths';
if (`"`hweight'"'~="") qui replace `_fw'=`_fw'*`hweight';


local dgr =	"no";

if ("`max'"	~= "" )	local	dgr	=	"yes";




if ("`dgr'"	== "no"	){;


local ll=length("`1': `grlab`1''");
local component = "Variable";

forvalues k = 1/$indica {;

                      local multi = 1;
if ("`est'" =="elas") local multi = 100;


if ("`hgroup'"=="")     {;
qui replace `Variable' = "``k''" in `k';
efgtgro2 ``k'' ,  hsize(`_ths') pl(`pline') al(`alpha') appr(`appr') est(`est') perc(`perc')  gnumber(-1) glabel("``k''") ;


qui replace `Estimate' = `r(est)'*`multi' in `k';


if "`appr'" == "all" {;
qui replace `Estimate1' = `r(est1)'*`multi' in `k';
qui replace `Estimate2' = `r(est2)'*`multi' in `k';
qui replace `Estimate3' = `r(est3)'*`multi' in `k';
qui replace `Estimate4' = `r(est4)'*`multi' in `k';
};

};

if ("`hgroup'"!="") {;
local kk = gn1[`k'];

if ( "`grlab`kk''" == "") local grlab`kk' = "Group_`kk'";
qui replace `Variable' = "`kk': `grlab`kk''" in `k';

efgtgro2 `1' ,   hsize(`_ths') pl(`pline') al(`alpha')  hgroup(`hgroup') gnumber(`kk') appr(`appr') est(`est') perc(`perc') glabel(`grlab`k'');
qui replace `Estimate' = `r(est)'*`multi' in `k';
if "`appr'" == "all" {;
qui replace `Estimate1' = `r(est1)'*`multi' in `k';
qui replace `Estimate2' = `r(est2)'*`multi' in `k';
qui replace `Estimate3' = `r(est3)'*`multi' in `k';
qui replace `Estimate4' = `r(est4)'*`multi' in `k';
};
local ll=max(`ll',length("`kk': `grlab`k''"));
local component = "Group";
};

};

local ll=`ll'+6;


if ("`hgroup'"!="") {;
efgtgro2 `1' ,   hsize(`_ths') pl(`pline') al(`alpha') appr(`appr') est(`est') perc(`perc') glabel("Population");
local kk =$indica + 1;
qui replace `Variable' = "Population" in `kk';
qui replace `Estimate' = `r(est)'*`multi' in `kk';
if "`appr'" == "all" {;
qui replace `Estimate1' = `r(est1)'*`multi' in `kk';
qui replace `Estimate2' = `r(est2)'*`multi' in `kk';
qui replace `Estimate3' = `r(est3)'*`multi' in `kk';
qui replace `Estimate4' = `r(est4)'*`multi' in `kk';
};
};

local 1kk = $indica;
if ("`hgroup'"!="") local  1kk=`kk'-1;

if "`appr'" ~= "all" {;
tempname table;
        _dasp_tab new, col(2) group(`hgroup') level(`level');
        _dasp_tab width  `ll'|16   ;
        _dasp_tab strcolor . . ;
        _dasp_tab numcolor yellow yellow  ;
        _dasp_tab numfmt %16.0g  %16.`dec'f  ;
                              if ("`est'"=="elas") di _n as result "{col 5}Elasticity of total poverty with respect to average income growth.";
if ("`est'"=="smelas") di _n as result "{col 5}Semi-elasticity: the change of the poverty index when the incomes grow by `perc'%.";
       if ("`hsize'"!="")   di as text     "{col 5}Household size  :  `hsize'";
       if ("`hweight'"!="") di as text     "{col 5}Sampling weight :  `hweight'";
       if ("`hgroup'"!="")  di as text     "{col 5}Group variable  :  `hgroup'";
       
        di  as text "{col 5}Parameter alpha : "  %5.2f `alpha'       ;
        di  as text "{col 5}Poverty line    : "  %12.2f `pline'       ;
      _dasp_tab sep, top;
        _dasp_tab titles "`component'  " "Estimate"   ;
        
        _dasp_tab sep, mid;
        local nalt = "ddd";
        forvalues i=1/`1kk'{;
                        _dasp_tab row `Variable'[`i'] `Estimate'[`i']  ; 
        };
 if ("`hgroup'"=="")  _dasp_tab sep,bot;
if ("`hgroup'"!="") {;
  _dasp_tab sep, mid;
  _dasp_tab numcolor white green    ;
  _dasp_tab row `Variable'[`kk'] `Estimate'[`kk']   ;
  _dasp_tab sep,bot;
};

};


if "`appr'" == "all" {;
tempname table;
        _dasp_tab new, col(5) group(`hgroup') level(`level');
        _dasp_tab width  `ll'|16|16|16|16   ;
        _dasp_tab strcolor . . . . .;
        _dasp_tab numcolor yellow yellow yellow yellow yellow   ;
        _dasp_tab numfmt %16.0g  %16.`dec'f %16.`dec'f  %16.`dec'f  %16.`dec'f   ;
                            if ("`est'"=="elas") di _n as result "{col 5}Elasticity of total poverty with respect to average income growth.";
if ("`est'"=="smelas") di _n as result "{col 5}Semi-elasticity: the change of the poverty index when the incomes grow by `perc'%.";
       if ("`hsize'"!="")   di as text     "{col 5}Household size  :  `hsize'";
       if ("`hweight'"!="") di as text     "{col 5}Sampling weight :  `hweight'";
       if ("`hgroup'"!="")  di as text     "{col 5}Group variable  :  `hgroup'";
       
        di  as text "{col 5}Parameter alpha : "  %5.2f `alpha'       ;
        di  as text "{col 5}Poverty line    : "  %12.2f `pline'       ;
      _dasp_tab sep, top;
        _dasp_tab titles "`component'  " "Estimate  "  "Estimate  "   "Estimate "  "Estimate  "   ;
		_dasp_tab titles "`component'  " "Analytical"  "Simulated "   "Log Model"  "Numerical " ;
        
        _dasp_tab sep, mid;
        local nalt = "ddd";
        forvalues i=1/`1kk'{;
                        _dasp_tab row `Variable'[`i'] `Estimate1'[`i']  `Estimate2'[`i'] `Estimate3'[`i'] `Estimate4'[`i'] ; 
        };
 if ("`hgroup'"=="")  _dasp_tab sep,bot;
if ("`hgroup'"!="") {;
  _dasp_tab sep, mid;
  _dasp_tab numcolor white green green green green    ;
  _dasp_tab row `Variable'[`kk'] `Estimate1'[`kk'] `Estimate2'[`kk'] `Estimate3'[`kk'] `Estimate4'[`kk']   ;
  _dasp_tab sep,bot;
};

};





if ("`hgroup'"!="" & "`est'"=="elas") {;
di as text "{col 5}Incomes grow by 1% in one group only:";
di as text "{col 5}the change of total poverty, in %, is the population share of the group x its estimate.";
};
if ("`hgroup'"!="" & "`est'"=="smelas") {;
di as text "{col 5}Row of a group: the change of the poverty index of this group.";
};
cap ereturn clear;
tempname ES;
local last = $indica + ("`hgroup'"!="");
if ("`appr'"!="all") {;
mkmat `Estimate' in 1/`last', matrix(`ES');
matrix colnames `ES' = `appr';
};
if ("`appr'"=="all") {;
mkmat `Estimate1' `Estimate2' `Estimate3' `Estimate4' in 1/`last', matrix(`ES');
matrix colnames `ES' = analytic simulated lnmodel numeric;
};
return matrix est = `ES';
};

if ("`dgr'"	== "yes"){;
dis "IN PROGRESS to draw curves";


local _cory  = "";
local label = "";
// quietly{;
local tit1="FGT"; 
local tit2="FGT"; 
local tit3="";
local tit4="";
local tits="";
if ($indica>1) local tits="s";



local ftitle = "The semi-elasticity of FGT index with respect to growth";
                   local ytitle = "Semi-elasticity";
if ("`est'"=="elas") {;
local ftitle = "The relative change of the FGT index with respect to growth";
local ytitle = "Relative change";
};



qui count;
qui sum `1';
if ("`min'"  =="")      local min = 0;
if ("`max'"  =="")      local max =`r(max)';
if ("`type'"  =="")     local type ="yes";
if (r(N)<101) qui cap set obs 101;

forvalues k = 1/$indica {;

local _cory  = "`_cory'" + " _cory`k'";
local f=`k';
if ("`hgroup'"=="") {;
local label`f'  =  "``k''";
gefgtgro2 ``k'' ,  hsize(`_ths') pl(`pline') al(`alpha') appr(`appr') est(`est')  gnumber(-1) glabel("``k''")  min(`min') max(`max');


};


if ("`hgroup'"!="") {;

local kk = gn1[`k'];
local k1 = gn1[1];
local label`f'  : label (`hgroup') `kk';
local labelg1   : label (`hgroup') `k1';
if ( "`label1'" == "")   local labelg1    = "Group: `k1'";
if ( "`label`f''" == "") local label`f'   = "Group: `kk'";
gefgtgro2 `1' ,   hsize(`_ths') pl(`pline') al(`alpha')  hgroup(`hgroup') gnumber(`kk') appr(`appr') est(`est')  glabel(`grlab`k'') min(`min') max(`max');

};
  svmat double _xx;

 rename _xx1 _cory`k';
 
 if ("`appr'" == "all" ) {;
 rename _xx2 _cory2;
 rename _xx3 _cory3;
 rename _xx4 _cory4;
 
 };

cap matrix drop _xx;
};

qui keep in 1/101;
gen _corx=0;
local pas = (`max'-`min')/100;
local m5 = (`max'-`min')/5;
forvalues j=1/101 {;
qui replace _corx=`min'+(`j'-1)*`pas' in `j';
};



//}; qui

if( `lres' == 1) {;
set more off;
list _corx _cory*;
};

if ( "`appr'" == "all" ) {;
local label1 = "Analytical";
local label2 = "Simulated";
local label3 = "Log-Normal";
local label4 = "Numerical";

 };
quietly {;

if (`dgra'!=0) {; 
line _cory*  _corx, 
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
title(`ftitle' ,  size(medlarge))
subtitle(Parameter ({&alpha} = `alpha'))
ytitle(`ytitle')
xtitle(Growth (in %)) 
xscale(range(`min' `max'))
xlabel(`min'(`m5')`max', labsize(small))
ylabel(, labsize(small))
graphregion(margin(medlarge))
legend(size(medsmall))
plotregion(margin(zero))
legend(size(small))
graphregion(fcolor(white)) 
 xlabel(, nogrid)
 ylabel(, nogrid)
graphregion(margin(medlarge))
`options'
;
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


};



};// end

/* the estimates of the tables, in e() */
_dasp_epost efgtgro, tables title(`"The effect of growth on poverty: four approaches"') cmdline(`"efgtgro `_full0'"');
end;
