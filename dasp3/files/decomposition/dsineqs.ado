
/*************************************************************************/
/* The dsineqs Stata module                                              */
/* Conceived and programmed by Dr. Araar Abdelkrim  (2006-2012)          */
/* Universite Laval, Quebec, Canada                                      */
/* email : aabd@ecn.ulaval.ca                                            */
/* Phone : 1 418 656 7507                                                */
/*************************************************************************/


#delim ;
cap program drop dsineqs2_gini;
program define dsineqs2_gini, rclass;
syntax varlist(min=1 max=1) [, FWeight(varname)];
version 8.0;
tokenize `varlist';
qui {;
preserve;
local rho=2;
tempvar fw;
qui gen `fw'=`fweight';
_dasp_gsort `1';
cap drop if `1' >=.; 
cap drop if `fw'>=.;
gen _dg_vr = sum(`fw')^`rho'; gen _dg_p = _dg_vr  - _dg_vr[_n-1];
replace _dg_p = _dg_vr[1] in 1; replace _dg_p = _dg_p / _dg_vr[_N];
gen  _dg_xi = sum(_dg_p*`1');  local xi = _dg_xi[_N];
qui sum `1' [aw=`fw']; local mu = `r(mean)';
local ineq = 1 - `xi'/`mu';
restore; 
};
return scalar ineq = `ineq';
return scalar mu   = `mu'  ;
end;


#delim ;
cap program drop dsineqs2_atk;
program define dsineqs2_atk, rclass;
syntax varlist(min=1 max=1) [, FWeight(varname) epsilon(real 0.5)];
version 9.2;
tokenize `varlist';
preserve;
tempvar fw;
qui gen `fw'=`fweight';
qui sum `1' [aw=`fw']; local mu = `r(mean)';

tempvar vec_a vec_b vec_c;
gen   `vec_b' = `fw';      qui sum  `vec_b', meanonly; local  ws2 = `r(mean)';          
gen   `vec_c' = `fw'*`1';  qui sum  `vec_c', meanonly; local  ws3 = `r(mean)';  

if ( `epsilon' != 1.0 ) {;
gen      `vec_a' = `fw'*`1'^(1-`epsilon');    qui sum  `vec_a', meanonly; local  ws1 = `r(mean)'; 
local ineq =  1 - (`ws1')^(1/(1-`epsilon'))*(`ws2')^(1+(1/(`epsilon'-1)))/(`ws3');          
};

if ( `epsilon' == 1.0)  {;
gen   `vec_a' = `fw'*log(`1'); 
qui sum  `vec_a', meanonly; local  ws1 = `r(mean)';       
local ineq =  1- exp(`ws1'/`ws2')*(`ws2'/`ws3');
};



return scalar ineq = `ineq';
return scalar mu   = `mu'  ;
restore; 

end;


#delim ;
cap program drop dsineqs2_cvar;
program define dsineqs2_cvar, rclass;
syntax varlist(min=1 max=1) [, FWeight(varname)];
version 8.0;
tokenize `varlist';
qui {;
preserve;
tempvar fw;
qui gen `fw'=`fweight';
qui sum `1' [aw=`fw']; local mu = `r(mean)';
tempvar vec_a vec_b vec_c;
gen   `vec_a' = `fw'*`1'^2;    qui sum  `vec_a', meanonly; local  ws1 = `r(mean)'; 
gen   `vec_b' = `fw';          qui sum  `vec_b', meanonly; local  ws2 = `r(mean)';          
gen   `vec_c' = `fw'*`1';      qui sum  `vec_c', meanonly; local  ws3 = `r(mean)';  
local ineq  =  (`ws1'*`ws2'/`ws3'^2-1)^0.5;
restore; 
};
return scalar ineq = `ineq';
return scalar mu   = `mu'  ;
end;


#delim ;
cap program drop dsineqs2_ge;
program define dsineqs2_ge, rclass;
syntax varlist(min=1 max=1) [, FWeight(varname) theta(real 0.5)];
version 8.0;
tokenize `varlist';
qui {;
preserve;
tempvar fw;
qui gen `fw'=`fweight';
qui sum `1' [aw=`fw']; local mu = `r(mean)';

tempvar vec_a vec_b vec_c;
   
gen   `vec_b' = `fw';      qui sum  `vec_b', meanonly; local  ws2 = `r(mean)';          
gen   `vec_c' = `fw'*`1';  qui sum  `vec_c', meanonly; local  ws3 = `r(mean)';  

if ( `theta' !=  0 & `theta' != 1 ) {;
gen   `vec_a' = `fw'*`1'^`theta';   
qui sum  `vec_a', meanonly; local  ws1 = `r(mean)';  
local ineq= ( 1/(`theta'*(`theta'-1) ) )*((`ws1'/`ws2')/((`ws3'/`ws2')^`theta') - 1);
};


if ( `theta' ==  0) {;
tempvar vec_a vec_b vec_c;
gen      `vec_a' = `fw'*log(`1');    
qui sum  `vec_a', meanonly; local  ws1 = `r(mean)';  
local ineq=log(`ws3'/`ws2')-`ws1'/`ws2'; 
};


if ( `theta' ==  1) {;
qui gen   `vec_a' = cond(`1'==0, 0, `fw'*`1'*log(`1'));    
qui sum  `vec_a', meanonly; local  ws1 = `r(mean)';              
local ineq=(`ws1'/`ws3')-log(`ws3'/`ws2');
};

restore; 
};
return scalar ineq = `ineq';
return scalar mu   = `mu'  ;
end;




capture program drop dsineqs;
program define dsineqs, eclass;
version 9.2;
/* the estimates of the user (e()) are put aside: given back at the end, unless the command leaves its own; the tables drawn are kept for e() */
local _full0 `"`0'"';
tempname _ue;
_estimates hold `_ue', restore nullok;
global dasp_hold "`_ue'";
_dasp_tab keep;
syntax varlist(min=1)[, HSize(varname)   
INDEX(string)
EPSilon(real 0.5)
THETA(real 0.5)
scale(string)
DEC(int 6) 
METHOD(string) DGRA(int 0) SGRA(string) EGRA(string) GVAL(string) *
];/* options of earlier versions that did nothing: refused */
foreach _o in hgroup {;
	if regexm(lower(`" `options' "'), "[ ]`_o'([(]|[ ])") {;
		di as error "option `_o'() not allowed";
		exit 198;
	};
};

_dasp_gask, dgra(`dgra') sgra(`sgra') egra(`egra') types(1 2 3 4) `options';
local _gask = r(ask); local _gtype = r(type);
if (!inlist("`gval'", "", "legend", "graph")) {;
di as err "gval() must be legend or graph: where the values are written";
exit 198;
};
/* the observations with a missing value are left out, with a warning; the command then runs on the others */
qui _dasp_left `varlist' `hsize' `hgroup', count;
if (r(N) > 0) {;
preserve;
_dasp_left `varlist' `hsize' `hgroup';
dsineqs `0';
capture _estimates drop `_ue';
exit;
};
if ("`hgroup'"!="") _dasp_hgnum `hgroup';

timer clear 1;
timer on 1;
preserve;
if ("`conf'"=="")            local conf="ts";
if ("`method'"=="")          local method="mean";
if ("`index'"=="")           local index="gini";
if ("`method'"=="") local method="mean";
if (!inlist("`index'", "gini", "atk", "cvar", "ge")) {;
di as err "index(`index') is not an index of dsineqs: write gini, atk, cvar or ge";
exit 198;
};
if (!inlist("`method'", "mean", "zero")) {;
di as err "method(`method') is not a method: write mean or zero, what replaces a source that is left out";
exit 198;
};

if ("`scale'"=="")           local scale="normal";


local ll=0;

 tokenize `varlist';
_nargs    `varlist';


qui svyset ;
if ( "`r(settings)'"==", clear") qui svyset _n, vce(linearized);

local hweight=""; 
_dasp_wvar; 
local hweight=`"`e(wvar)'"';
cap ereturn clear; 

tempvar hw; qui gen `hw'=1; if ("`hweight'"~="") qui replace `hw'=`hweight';

tempvar fw;
qui gen `fw'=1;
qui replace `fw'=`fw'*`hw';
tempvar hs;
qui gen `hs'=1;
if ("`hsize'"~="")   qui replace `hs'=`hsize';
qui replace `fw'=`fw'*`hs'; 



if (inlist("`index'", "atk", "ge") & "`scale'" != "log") {;
local _cmp "";
forvalues j=1/$indica {; local _cmp `_cmp' ``j''; };
_dasp_shleft `_cmp', fw(`fw') q(`=cond("`index'"=="atk", 1-`epsilon', `theta')') `=cond("`method'"=="zero", "zero", "")';
};
qui count;
if (r(N) < 2*$indica+2) qui set obs `=2*$indica+2';
shapar $indica;
tempvar tinco   ;
gen    `tinco'=0 ;
forvalues j=1/$indica {;
qui replace `tinco' = `tinco'+``j'';
};

qui sum `tinco' [aw=`fw']; 
local  lmu_inc = `r(mean)';
if "`scale'" == "log"  qui replace       `tinco' = exp(`tinco');

if ("`index'"=="gini") qui dsineqs2_gini `tinco', fweight(`fw');
if ("`index'"=="cvar") qui dsineqs2_cvar `tinco', fweight(`fw');
if ("`index'"=="ge")   qui dsineqs2_ge   `tinco', fweight(`fw') theta(`theta');
if ("`index'"=="atk")  qui dsineqs2_atk  `tinco', fweight(`fw') epsilon(`epsilon');

local     tineq = `r(ineq)'; 
local     mu_inc = `r(mu)';


cap drop _shav;
qui gen  _shav=0;

tempvar Variable INCS  ABSC  RELC;
qui gen `Variable'="";
qui gen `INCS'=0;
qui gen `ABSC'=0;
qui gen `RELC'=0;




_dasp_kern;
local _par = cond("`index'"=="ge", `theta', cond("`index'"=="atk", `epsilon', 0));
local _cmp "";
forvalues j=1/$indica {; local _cmp `_cmp' ``j''; };
mata: _dk_shvineq("`_cmp'", "`fw'", "`index'", `_par', ("`method'"=="mean"), `lmu_inc', ("`scale'"=="log"));


forvalues l=1/$indica {;
cap drop level_`l' ; qui gen level_`l'=0;
forvalues j=1/$indica {;
cap drop `temp';
tempvar temp;  qui gen `temp' = 0;
qui replace `temp'   =  (_o`j'==`j')*(_sg==`l') | (_o`j'!=`j')*(_sg==`l'-1) ;
qui replace `temp'   =  `temp'*_shav*_shapwe`j';
qui sum `temp' in 1/$shasize;
qui replace level_`l' =  `r(sum)' in `j' ; 
};
};


forvalues k=1/$indica {;
local k1= (`k'-1)*2+1;
local k2= (`k'-1)*2+2;
qui replace `Variable' = "`k': ``k''"    in `k1';
tempvar  wcomk;

qui sum ``k'' [aw=`fw']; 


qui replace `INCS'         = `r(mean)'/`mu_inc'  in `k1';
if "`scale'" == "log"  qui replace `INCS'         = .  in `k1';
tempvar shav; qui gen `shav'=0;
qui replace `shav'         =  _shav*_shapwe`k';
qui sum `shav';
qui replace `ABSC'         = `r(sum)'               in `k1';
qui replace `RELC'         = `r(sum)'/(`tineq')    in `k1';
};







local ka=`k1'+2;
local kb=`k1'+3;
qui replace `Variable'     = "Total" in `ka';
qui replace `INCS'         = 1      in `ka';
qui replace `INCS'         = 0      in `kb';


qui replace `ABSC'         = `tineq'  in `ka';

qui replace `RELC'         = 1.0    in `ka';
qui replace `RELC'         = 0.0    in `kb';








timer off 1;
qui timer list 1;
local ptime = `r(t1)';
/****TO DISPLAY RESULTS *****/
set more off;
local ll = 20;
        tempname table;
        _dasp_tab new, col(4) group(`hgroup') level(`level');
        _dasp_tab width |`ll'|16 16 16 |;
        _dasp_tab strcolor . . yellow .  ;
        _dasp_tab numcolor yellow yellow . yellow ;
        _dasp_tab numfmt %16.0g  %16.`dec'f  %16.`dec'f %16.`dec'f ;
           local _in = cond("`index'"=="gini", "Gini index", cond("`index'"=="atk", "Atkinson index", cond("`index'"=="ge", "Entropy index", "Coefficient of variation")));
           di _n as text "{col 4} Decomposition of the inequality index by income components (using the Shapley value).";
           di as text  "{col 5}Execution  time :    "  %10.2f `ptime' " second(s)";
           di  as text "{col 5}`_in'" _col(21) ":    "  %10.6f `tineq'       ;
       if ("`hsize'"!="")   di as text     "{col 5}Household size  :  `hsize'";
       if ("`hweight'"!="") di as text     "{col 5}Sampling weight :  `hweight'";
        _dasp_tab sep, top;
        _dasp_tab titles "Sources  "  "Income   "     "  Absolute  " "  Relative  " ;
        _dasp_tab titles "         "  " Share   "     "Contribution" "Contribution" ;
        _dasp_tab sep, mid;
        local nalt = "ddd";
        forvalues i=1/`k2'{;
             if (`i'/2!=round(`i'/2)) _dasp_tab numcolor  white yellow yellow   yellow ;
             if !(`i'/2!=round(`i'/2)) _dasp_tab numcolor white green    green   green  ;
             if ((`i'/2!=round(`i'/2))) _dasp_tab row `Variable'[`i'] `INCS'[`i']  `ABSC'[`i'] `RELC'[`i']; 
                    };
                     
  _dasp_tab sep, mid;
_dasp_tab numcolor white yellow yellow   yellow  ;
_dasp_tab row  "Total" `INCS'[`ka']  `ABSC'[`ka'] `RELC'[`ka'];
if ("`ste'"=="yes"){;
_dasp_tab numcolor white green   green green  ;
_dasp_tab row " "  `INCS'[`kb']  `ABSC'[`kb'] `RELC'[`kb'];
};
	_dasp_tab sep,bot;


if ("`ste'"~="yes") {;
cap drop Source; qui gen Source="";
forvalues k=1/$indica {;
qui replace Source = "`k': ``k''"    in `k';
};

di _n as text "{col 5}Marginal contributions";
_dasp_tab vars level_1-level_$indica, names(Source) first("Sources") rows($indica) fmt(%18.6f);

}; 
if (`_gask') _dasp_gpart, type(`_gtype') gval(`gval') n($indica) step(2) rel(`RELC') names(`Variable') `=cond("`scale'"=="log", "", "share(`INCS')")' sname("Share of the income") iname("`_in'") value("`=strtrim(string(`tineq', "%6.3f"))'") sgra(`sgra') egra(`egra') gopts(`options');
tempname _R; matrix `_R' = J($indica, 3, 0);
forvalues k=1/$indica {;
 local k1 = (`k'-1)*2+1;
 matrix `_R'[`k',1] = `INCS'[`k1']; matrix `_R'[`k',2] = `ABSC'[`k1']; matrix `_R'[`k',3] = `RELC'[`k1'];
};
matrix colnames `_R' = Share Absolute Relative; cap matrix rownames `_R' = `varlist';
ereturn clear; ereturn scalar total = `tineq'; ereturn matrix sources = `_R';

/* the estimates of the tables, in e() */
_dasp_epost dsineqs, tables title(`"The decomposition of inequality indices by sources of income, with the Shapley approach"') cmdline(`"dsineqs `_full0'"');
end;  

