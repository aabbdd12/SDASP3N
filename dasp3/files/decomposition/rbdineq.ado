/* A FINALISER */
/*************************************************************************/
/* The rbdineq Stata module                                              */
/* Conceived and programmed by Dr. Araar Abdelkrim   (2006-2012)          */
/* Universite Laval, Quebec, Canada                                      */
/* email : aabd@ecn.ulaval.ca                                            */
/* Phone : 1 418 656 7507                                                */
/*************************************************************************/


#delim ;
cap program drop rbdineq2_gini;
program define rbdineq2_gini, rclass;
syntax varlist(min=1 max=1) [, FWeight(varname) RANK(varname)];
version 8.0;
tokenize `varlist';
qui {;
preserve;
local rho=2;
tempvar fw;
qui gen `fw'=`fweight';
if ("`rank'"=="")  _dasp_gsort `1';
if ("`rank'"~="")  _dasp_ties `1', rank(`rank') fw(`fw');
if ("`rank'"~="")  _dasp_gsort `rank';
cap drop if `1' >=.; 
cap drop if `fw'>=.;
count;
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
cap program drop rbdineq2_atk;
program define rbdineq2_atk, rclass;
syntax varlist(min=1 max=1) [, FWeight(varname) epsilon(real 0.5)];
version 9.2;
tokenize `varlist';
preserve;
tempvar fw;
qui gen `fw'=`fweight';
sum `1' [aw=`fw']; local mu = `r(mean)';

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
cap program drop rbdineq2_cvar;
program define rbdineq2_cvar, rclass;
syntax varlist(min=1 max=1) [, FWeight(varname)];
version 8.0;
tokenize `varlist';
qui {;
preserve;
tempvar fw;
qui gen `fw'=`fweight';
sum `1' [aw=`fw']; local mu = `r(mean)';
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
cap program drop rbdineq2_scvar;
program define rbdineq2_scvar, rclass;
syntax varlist(min=2 max=2) [, FWeight(varname)];
version 8.0;
tokenize `varlist';
qui {;
preserve;
tempvar fw;
qui gen `fw'=`fweight';
sum `1' [aw=`fw']; local mu1 = `r(mean)';
sum `2' [aw=`fw']; local mu2 = `r(mean)';
tempvar vec_a vec_b;
gen   `vec_a' = `fw'*(`1'-`mu1')*(`2'-`mu2');    qui sum  `vec_a', meanonly; local  ws1 = `r(mean)';         
gen   `vec_b' = `fw'*`1';      qui sum  `vec_b', meanonly; local  ws2 = `r(mean)';  
qui sum `fw', meanonly; local ineq  =  (`ws1'*r(mean)/`ws2'^2);
restore; 
};
return scalar ineq = `ineq';
return scalar mu   = `mu1'  ;
end;


#delim ;
cap program drop rbdineq2_ge;
program define rbdineq2_ge, rclass;
syntax varlist(min=1 max=1) [, FWeight(varname) theta(real 0.5)];
version 8.0;
tokenize `varlist';
qui {;
preserve;
tempvar fw;
qui gen `fw'=`fweight';
sum `1' [aw=`fw']; local mu = `r(mean)';

tempvar vec_a vec_b vec_c;
   
gen   `vec_b' = `fw';      qui sum  `vec_b', meanonly; local  ws2 = `r(mean)';          
gen   `vec_c' = `fw'*`1';  qui sum  `vec_c', meanonly; local  ws3 = `r(mean)';  

if ( `theta' !=  0 & `theta' != 1 ) {;
qui gen   `vec_a' = `fw'*`1'^`theta';   
qui sum  `vec_a', meanonly; local  ws1 = `r(mean)';  
local ineq= ( 1/(`theta'*(`theta'-1) ) )*((`ws1'/`ws2')/((`ws3'/`ws2')^`theta') - 1);
};


if ( `theta' ==  0) {;
tempvar vec_a vec_b vec_c;
qui gen      `vec_a' = `fw'*log(`1');    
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




capture program drop rbdineq;
program define rbdineq, eclass;
version 15;
/* the estimates of the user (e()) are put aside: given back at the end, unless the command leaves its own; the tables drawn are kept for e() */
local _full0 `"`0'"';
tempname _ue;
_estimates hold `_ue', restore nullok;
global dasp_hold "`_ue'";
_dasp_tab keep;
syntax varlist(min=1 numeric fv)[, ETHIC(string) HSize(varname)   
indcon(string) 
indcat(string)
INDEX(string)
EPSilon(real 0.5)
THETA(real 0.5)
DEC(int 6) 
APPR(string)
METHOD(string)
MODEL(string)
NOCONSTANT REFCAT(string)
DREGRES(int 0) DGRA(int 0) SGRA(string) EGRA(string) GVAL(string) *
];/* options of earlier versions that did nothing: refused */
foreach _o in hgroup {;
	if regexm(lower(`" `options' "'), "[ ]`_o'([(]|[ ])") {;
		di as error "option `_o'() not allowed";
		exit 198;
	};
};

/* the income, then the variables that explain it, written as in regress: i.zone for categories, ib3.zone with the category 3 as the reference. indcat() and indcon() are the former way to write them */
gettoken _dep _xv : varlist;
_fv_check_depvar `_dep';
if ("`indcat'" != "") {; unab indcat : `indcat'; foreach v of local indcat {; local _xv `_xv' i.`v'; }; };
if ("`indcon'" != "") {; fvunab indcon : `indcon'; local _xv `_xv' `indcon'; };
local _xv `_xv';
if ("`_xv'" == "") {;
di as err "write the variables that explain the income after it, as in regress: rbdineq income i.zone hhsize";
exit 102;
};
fvrevar `_xv', list; local _xl `r(varlist)';
_dasp_gask, dgra(`dgra') sgra(`sgra') egra(`egra') types(1 2 3 4) `options';
local _gask = r(ask); local _gtype = r(type);
if (!inlist("`gval'", "", "legend", "graph")) {;
di as err "gval() must be legend or graph: where the values are written";
exit 198;
};
/* the observations with a missing value are left out, with a warning; the command then runs on the others */
qui _dasp_left `_dep' `hsize' `_xl' `hgroup', count;
if (r(N) > 0) {;
preserve;
_dasp_left `_dep' `hsize' `_xl' `hgroup';
rbdineq `0';
capture _estimates drop `_ue';
exit;
};
_dasp_ethic "`ethic'" `0';
if ("`hgroup'"!="") _dasp_hgnum `hgroup';

timer clear 1;
timer on 1;
preserve;
if ("`conf'"=="")          local conf="ts";
if ("`method'"=="")        local method="mean";
if ("`appr'"=="")          local appr="shapley";
if ("`index'"=="")         local index="gini";
if ("`model'"=="")         local model="linear";
if (inlist("`appr'", "sha")) local appr "shapley";
if (inlist("`appr'", "ana", "analytical")) local appr "analytic";
if (!inlist("`appr'", "shapley", "analytic")) {;
di as err "appr(`appr') is not an approach: write shapley or analytic";
exit 198;
};
if (!inlist("`model'", "linear", "semilog")) {;
di as err "model(`model') is not a model: write linear or semilog";
exit 198;
};
if ("`appr'" == "shapley" & !inlist("`index'", "gini", "atk", "cvar", "ge")) {;
di as err "index(`index') is not an index of the Shapley approach: write gini, atk, cvar or ge";
exit 198;
};
if (!inlist("`method'", "mean", "zero")) {;
di as err "method(`method') is not a method: write mean or zero, what replaces a source that is left out";
exit 198;
};
if ("`appr'" == "analytic" & !inlist("`index'", "gini", "scvar")) {;
di as err "index(`index') is not an index of the analytical approach: write gini or scvar";
exit 198;
};
if ("`appr'" == "analytic" & "`model'" != "linear") {;
di as err "the analytical approach needs model(linear)";
exit 198;
};

if ("`refcat'" == "") local refcat "base";
if (!inlist("`refcat'", "base", "mean")) {;
di as err "refcat(`refcat') is not possible: write base, to compare the categories with the one of reference, or mean, to compare them all with the mean of the variable";
exit 198;
};
if ("`refcat'" == "mean" & "`method'" == "zero") {;
di as err "refcat(mean) needs method(mean)";
exit 198;
};
if ("`refcat'" == "mean" & "`noconstant'" != "") {;
di as err "refcat(mean) needs the constant: without it, the regression itself depends on the category of reference";
exit 198;
};
local ll=0;




#delimit ;
tempvar dep;
qui gen double `dep' = `_dep';
local mylist `_xv';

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



if ("`model'"=="semilog") {;
tempvar mark;
qui gen `mark'=1;
qui replace `mark' = 0 if `dep'<= 0;
qui count if `mark'==0;
if `r(N)'>0 {;
dis "Warning-> `r(N)'  OBS are omitted:" ; 
dis " - Dependent variable should not be =< 0 with a semilog specification."; 
};
qui drop if `mark'==0; qui count; if `r(N)'==0 exit;
qui gen double _log_dep = log(`dep');
if `dregres' == 1     regress _log_dep `mylist' [aw=`fw'], `noconstant';
if `dregres' == 0 qui regress _log_dep `mylist' [aw=`fw'], `noconstant';
};

if ("`model'"=="linear") {;
if `dregres' == 1     regress `_dep' `mylist' [aw=`fw'], `noconstant'; 
if `dregres' == 0 qui regress `_dep' `mylist' [aw=`fw'], `noconstant';
};

qui predict double _p_xb , xb;
qui predict double _p_resi , residual;
/* the components of the income: the constant, the categories, the continuous variables, and the residual of the semilog model. With refcat(mean), one component for each categorical variable */
qui gen double _p_cons = 0;
local predval ""; local _c 0;
if "`noconstant'" == "" {;
qui replace _p_cons = _b[_cons];
local predval "_p_cons"; local _c 1; local _n1 "Constant";
};
local _cv ""; local _keys "";
local _terms : colnames e(b); local _terms : subinstr local _terms "_cons" "", word;
foreach _tm of local _terms {;
/* the term, piece by piece: its level, its variable. _key: the same for all the levels of a term; _nam: its name in the table */
local _key ""; local _nam ""; local _sho ""; local _base 0; local _pure = !strpos("`_tm'", "#"); local _lev ""; local _var "";
local _rest : subinstr local _tm "#" " ", all;
foreach _pc of local _rest {;
local _le ""; local _op ""; local _va "`_pc'";
if (ustrregexm("`_pc'", "^([0-9]*)([a-z]*)\.(.+)$")) {; local _le = ustrregexs(1); local _op = ustrregexs(2); local _va = ustrregexs(3); };
if (strpos("`_op'", "b") | strpos("`_op'", "o")) local _base 1;
if ("`_le'" != "") {;
local _l : label (`_va') `_le';
local _key `_key'#i.`_va'; local _lev `_le'; local _var `_va'; local _z `"`_va': `_l'"';
};
else {; local _key `_key'#c.`_va'; local _z "`_va'"; };
local _nam = cond(`"`_nam'"' == "", `"`_z'"', `"`_nam' # `_z'"'); local _sho = cond("`_sho'" == "", "`_va'", "`_sho'#`_va'");
};
tempvar _tv; fvrevar `_tm'; local _tv `r(varlist)'; local _bt = _b[`_tm'];
if ("`refcat'" == "base") {;
if (!`_base') {;
local _c = `_c'+1; local _n`_c' `"`_nam'"'; local _rn`_c' "`_tm'";
qui gen double _p_c`_c' = `_bt'*`_tv';
local predval `predval' _p_c`_c';
};
};
else {;
local _w : list posof "`_key'" in _keys;
if (`_w' == 0) {;
local _keys `_keys' `_key'; local _c = `_c'+1; local _cof`: word count `_keys'' `_c';
local _n`_c' "`_sho'"; local _rn`_c' "`_sho'"; qui gen double _p_c`_c' = 0; local predval `predval' _p_c`_c';
if (`_pure' & "`_lev'" != "") {; local _cv `_cv' `_c'; local _v`_c' "`_var'"; };
local _w : word count `_keys';
};
local _w `_cof`_w'';
if (!`_base') qui replace _p_c`_w' = _p_c`_w' + `_bt'*`_tv';
if (`_pure' & "`_lev'" != "") local _k`_w' `_k`_w'' `_lev';
};
};
if ("`model'"=="semilog") {; local predval `predval' _p_resi; local _c = `_c'+1; local _n`_c' "Residual"; };
qui tokenize `predval';
_nargs   `predval';
/* a categorical variable is measured from its mean, and the mean goes to the constant: so the category of reference does not count. _p_c#_i: category i, with the gap between its coefficient and the mean */
local _det = !("`noconstant'" != "" & "`model'" == "linear" & inlist("`index'", "atk", "ge"));
foreach j of local _cv {;
qui sum _p_c`j' [aw=`fw'], meanonly; local _m = r(mean);
if ("`noconstant'" == "") {; qui replace _p_c`j' = _p_c`j' - `_m'; qui replace _p_cons = _p_cons + `_m'; local _m 0; };
if (wordcount("`_k`j''") < 3) local _k`j' "";
foreach i of local _k`j' {; qui gen double _p_c`j'_`i' = (_p_c`j' - `_m')*(`_v`j'' == `i'); };
};
if ("`model'"=="linear" & inlist("`index'", "atk", "ge")) {;
local _cmp "";
forvalues j=1/$indica {;
if ("`_k`j''" != "" & "`noconstant'" == "") foreach i of local _k`j' {; local _cmp `_cmp' _p_c`j'_`i'; };
else local _cmp `_cmp' ``j'';
};
qui count if `fw' < .; local _n0 = r(N);
_dasp_shleft `_cmp', fw(`fw') q(`=cond("`index'"=="atk", 1-`epsilon', `theta')') also(`dep') `=cond("`method'"=="zero", "zero", "")';
qui count if `fw' < .;
if (r(N) < `_n0') {;
foreach j of local _cv {;
qui sum _p_c`j' [aw=`fw'], meanonly; local _m = r(mean);
if ("`noconstant'" == "") {; qui replace _p_c`j' = _p_c`j' - `_m'; qui replace _p_cons = _p_cons + `_m'; local _m 0; };
foreach i of local _k`j' {; qui replace _p_c`j'_`i' = (_p_c`j' - `_m')*(`_v`j'' == `i'); };
};
};
};
/* the width of the names */
local _nmax 12; local _cat 0;
forvalues j=1/$indica {;
local _nmax = max(`_nmax', strlen(`"`_n`j''"'));
if ("`_k`j''" != "" & `_det') {;
local _cat 1;
foreach i of local _k`j' {; local _l : label (`_v`j'') `i'; local _nmax = max(`_nmax', strlen(`"`_l'"') + 5); };
};
};
qui count;
if (r(N) < 2*$indica+4) qui set obs `=2*$indica+4';

tempvar txb  tinco ;
qui gen double `txb'=0 ;
forvalues j=1/$indica {;
qui replace `txb' = `txb'+``j'';
};
 
                          qui gen double `tinco' = `txb'; 
if ("`model'"=="semilog") qui replace `tinco'=exp(`txb');
qui sum  `txb' [aw=`fw']; local mu_xb = `r(mean)';

if ("`index'"=="gini")   qui rbdineq2_gini `tinco', fweight(`fw');
if ("`index'"=="cvar")   qui rbdineq2_cvar `tinco', fweight(`fw');
if ("`index'"=="ge")     qui rbdineq2_ge   `tinco', fweight(`fw') theta(`theta');
if ("`index'"=="atk")    qui rbdineq2_atk  `tinco', fweight(`fw') epsilon(`epsilon');
if ("`index'"=="scvar")  qui rbdineq2_scvar  `tinco' `tinco', fweight(`fw');

local     tineqp = `r(ineq)'; 


if ("`index'"=="gini") qui rbdineq2_gini `dep', fweight(`fw');
if ("`index'"=="cvar") qui rbdineq2_cvar `dep', fweight(`fw');
if ("`index'"=="ge")   qui rbdineq2_ge   `dep', fweight(`fw') theta(`theta');
if ("`index'"=="atk")  qui rbdineq2_atk  `dep', fweight(`fw') epsilon(`epsilon');
if ("`index'"=="scvar")  qui rbdineq2_scvar  `dep' `dep', fweight(`fw') ;


local     tineq = `r(ineq)'; 
local     mu_inc = `r(mu)';




tempvar Variable INCS  ABSC  RELC;
qui gen `Variable'="";
qui gen `INCS'=0;
qui gen `ABSC'=0;
qui gen `RELC'=0;

if ("`appr'"=="shapley") {;
shapar $indica;
cap drop _shav;
qui gen  _shav=0;
_dasp_kern;
local _par = cond("`index'"=="ge", `theta', cond("`index'"=="atk", `epsilon', 0));
local _cmp "";
forvalues j=1/$indica {; local _cmp `_cmp' ``j''; };
mata: _dk_shvineq("`_cmp'", "`fw'", "`index'", `_par', ("`method'"=="mean"), `mu_xb', ("`model'"=="semilog"));


forvalues l=1/$indica {;
cap drop level_`l' ; 
qui gen level_`l'=0;
forvalues j=1/$indica {;
cap drop `temp';
tempvar temp;  
qui gen `temp' = 0;
qui replace `temp'   =  (_o`j'==`j')*(_sg==`l') | (_o`j'!=`j')*(_sg==`l'-1) ;
qui replace `temp'   =  `temp'*_shav*_shapwe`j';
qui sum `temp' in 1/$shasize;
qui replace level_`l' =  cond(abs(r(sum)) < 1e-12, 0, r(sum)) in `j' ; 
};
};

forvalues k=1/$indica {;
tempvar shav; qui gen `shav'=0;
qui replace `shav'         =  _shav*_shapwe`k';
qui sum `shav';
local est_abs`k'         = `r(sum)';
};
/* the second level: the categories of each variable */
foreach j of local _cv {;
if ("`_k`j''" != "" & `_det') {;
local _oth ""; local _cts "";
forvalues k=1/$indica {; if (`k' != `j') local _oth `_oth' ``k''; };
foreach i of local _k`j' {; local _cts `_cts' _p_c`j'_`i'; };
if ("`_oth'" == "") {; cap drop _p_none; qui gen double _p_none = 0; local _oth "_p_none"; };
if (wordcount("`_oth'") - ("`noconstant'" == "" & "`method'" == "mean") + wordcount("`_cts'") > 14) {;
local _many `"`_many' "`_n`j'': `=wordcount("`_cts'")' categories, too many to divide its contribution between them""'; local _k`j' "";
};
else {;
tempname _R`j';
mata: _dk_shvcat("`_oth'", "`_cts'", "`fw'", "`index'", `_par', ("`method'"=="mean"), `mu_xb', ("`model'"=="semilog"), "`_R`j''");
};
};
};

};

if ("`appr'" == "analytic") {;

if ("`index'"=="gini" & "`refcat'"=="base") {;
qui sum  _p_xb [aw=`fw']; local mu_xb = `r(mean)';
qui rbdineq2_gini _p_xb, fweight(`fw') ; local ineq_xb=`r(ineq)';
qui gen _p_xbnc = _p_xb-_p_cons;
qui sum  _p_xbnc [aw=`fw']; local mu_xbnc = `r(mean)';


forvalues k=1/$indica {;
qui sum ``k'' [aw=`fw'];  local incs  = `r(mean)'/`mu_xbnc';
 qui rbdineq2_gini ``k'', fweight(`fw') rank(_p_xb);
local est_abs`k'         = `incs'*`r(ineq)';
if ("`noconstant'" =="" & `k'==1) local est_abs`k' = - _p_cons[1]/`mu_xbnc'*`ineq_xb';
};
};


/* refcat(mean), the Gini index: Rao's formula. The part of a component is its share of the income times its concentration index; a constant has a concentration index of 0 */
if ("`index'"=="gini" & "`refcat'"=="mean") {;
qui sum  _p_xb [aw=`fw']; local mu_xb = `r(mean)';
tempvar _s;
qui gen double `_s' = .;
forvalues k=1/$indica {;
local _all "``k''";
if ("`_k`k''" != "" & `_det') {; tempname _R`k'; matrix `_R`k'' = J(1, wordcount("`_k`k''"), 0); foreach i of local _k`k' {; local _all `_all' _p_c`k'_`i'; }; };
local _q 0;
foreach c of local _all {;
qui sum `c' if `fw' < .; qui replace `_s' = `c' - r(min) + 1;
qui rbdineq2_gini `_s', fweight(`fw') rank(_p_xb);
if (`_q' == 0) local est_abs`k' = r(mu)*r(ineq)/`mu_xb';
else matrix `_R`k''[1, `_q'] = r(mu)*r(ineq)/`mu_xb';
local _q = `_q'+1;
};
if ("`noconstant'" =="" & `k'==1) local est_abs`k' = 0;
};
};


if ("`index'"=="scvar") {;
qui sum  _p_xb [aw=`fw']; local mu_xb = `r(mean)';
qui rbdineq2_scvar _p_xb _p_xb, fweight(`fw'); local ineq_xb=`r(ineq)';
qui gen _p_xbnc = _p_xb-_p_cons;
qui sum  _p_xbnc  [aw=`fw']; local mu_xbnc = `r(mean)';

forvalues k=1/$indica {;
qui sum ``k'' [aw=`fw'];  local incs  = `r(mean)'/`mu_xbnc';
qui rbdineq2_scvar `dep' ``k'', fweight(`fw');
local est_abs`k'    = `r(ineq)';
if ("`_k`k''" != "" & `_det') {;
tempname _R`k'; matrix `_R`k'' = J(1, wordcount("`_k`k''"), 0); local _q 0;
foreach i of local _k`k' {; local _q = `_q'+1; qui rbdineq2_scvar `dep' _p_c`k'_`i', fweight(`fw'); matrix `_R`k''[1, `_q'] = r(ineq); };
};

if ("`noconstant'" =="" & `k'==1) local est_abs`k' = 0;
};
/* the squared coefficient of variation: the covariance of each component with the income, divided by the square of the mean; the constant adds nothing, and the residual is what remains */
local tineqp 0;
forvalues k=1/$indica {; local tineqp = `tineqp' + `est_abs`k''; };
};


};



forvalues k=1/$indica {;
local k1= (`k'-1)*2+1;
local k2= (`k'-1)*2+4;
qui replace `Variable' = `"`k': `_n`k''"'    in `k1';
tempvar  wcomk;
qui sum ``k'' [aw=`fw']; 
qui replace `INCS'         = cond(abs(r(mean)/`mu_inc') < 1e-9, 0, r(mean)/`mu_inc')    in `k1';
if (abs(`est_abs`k'') < 1e-12) local est_abs`k' 0;
if ("`model'"=="semilog") qui replace `INCS' = .   in `k1';
qui replace `ABSC'         = `est_abs`k''          in `k1';
qui replace `RELC'         = `est_abs`k''/(`tineq')    in `k1';
local tm = `k';
};

if ("`model'"=="semilog") local k1= ($indica-2)*2+1;
if ("`model'"=="semilog") local k2= ($indica-2)*2+4;

local k=`tm'+1;




if ("`model'"~="semilog") {;
local ka=`k1'+2;
local kb=`k1'+3;
qui replace `Variable'     = "`k': Residual" in `ka';
qui sum _p_resi [aw=`fw'];
qui replace `INCS' = cond(abs(r(mean)/`mu_inc') < 1e-9, 0, r(mean)/`mu_inc') in `ka';
qui replace `ABSC'         = `tineq'-`tineqp'  in `ka';
qui replace `RELC'         = (`tineq'-`tineqp')/`tineq'    in `ka';
qui replace `RELC'         = 0.0    in `kb';
if ("`model'"=="semilog") qui replace `INCS' = .   in `ka';
if ("`model'"=="semilog") qui replace `INCS' = .   in `kb';
};



local ka=`k1'+4;
local kb=`k1'+5;
qui replace `Variable'     = "Total"  in `ka';
qui replace `INCS' = 1 in `ka';
if ("`model'"=="semilog") qui replace `INCS' = .       in `ka';
if ("`model'"=="semilog") qui replace `INCS' = .       in `kb';
qui replace `ABSC'         = `tineq'  in `ka';
qui replace `RELC'         = 1.0      in `ka';
qui replace `RELC'         = 0.0      in `kb';




if "`index'" == "gini" local ind = "Gini index";
if "`index'" == "atk"  local ind = "Atkinson index";
if "`index'" == "ge"   local ind = "Generalized entropy index";
if "`index'" == "cvar" local ind = "Coefficient of variation index";
if "`index'" == "scvar" local ind = "Squared coefficient of variation index";
local shapt="";
if ("`appr'" == "shapley") local shapt= " (using the Shapley value)";
timer off 1;
qui timer list 1;
local ptime = `r(t1)';
/****TO DISPLAY RESULTS *****/
set more off;
local ll = max(20, `_nmax' + 6);
        tempname table;
        _dasp_tab new, col(4) group(`hgroup') level(`level');
        _dasp_tab width |`ll'|16 16 16 |;
        _dasp_tab strcolor . . yellow .  ;
        _dasp_tab numcolor yellow yellow . yellow ;
        _dasp_tab numfmt %16.0g  %16.`dec'f  %16.`dec'f %16.`dec'f ;
           di _n as text "{col 4} Regression-based inequality decomposition by predicted income components`shapt'.";
           di as text  "{col 5}Execution  time       :{col 30}" %-10.2f `ptime'  "second(s)";
		   di  as text "{col 5}Inequality index      :{col 30}`ind'  "    ;
           di  as text "{col 5}Estimated inequality  :{col 30}" %-10.6f  `tineq'      ;
       if ("`hsize'"!="")   di as text     "{col 5}Household size        :{col 30}`hsize'";
       if ("`hweight'"!="") di as text     "{col 5}Sampling weight       :{col 30}`hweight'";
        _dasp_tab sep, top;
        _dasp_tab titles "Sources  "  "Income   "     "  Absolute  " "  Relative  " ;
        _dasp_tab titles "         "  " Share   "     "Contribution" "Contribution" ;
        _dasp_tab sep, mid;
        local nalt = "ddd";
        forvalues i=1/`k2'{;
             if (`i'/2!=round(`i'/2)) _dasp_tab numcolor  white yellow yellow   yellow ;
             if !(`i'/2!=round(`i'/2)) _dasp_tab numcolor white green    green   green  ;
             if ((`i'/2!=round(`i'/2))) {;
local _c = (`i'+1)/2; local _z = regexr(`Variable'[`i'], "^ *[0-9]+: ", "");
if (`_cat') local _z : display %-`_nmax's `"`_z'"';
_dasp_tab row `"`_z'"' `INCS'[`i']  `ABSC'[`i'] `RELC'[`i'];
if (`_c' <= $indica & "`_k`_c''" != "" & `_det') {;
local _q 0;
foreach m of local _k`_c' {;
local _q = `_q'+1; local _l : label (`_v`_c'') `m';
qui sum _p_c`_c'_`m' [aw=`fw'], meanonly;
local _w = cond("`model'" == "semilog", ., r(mean)/`mu_inc');
local _z : display %-`_nmax's `"   - `_l'"';
local _a = el(`_R`_c'', 1, `_q'); local _b = `_a'/`tineq';
_dasp_tab row `"`_z'"' `_w' `_a' `_b';
};
};
};
                    };
                     
  _dasp_tab sep, mid;
_dasp_tab numcolor white yellow yellow   yellow  ;
local _z "Total"; if (`_cat') local _z : display %-`_nmax's "Total";
_dasp_tab row  "`_z'" `INCS'[`ka']  `ABSC'[`ka'] `RELC'[`ka'];
if ("`ste'"=="yes"){;
_dasp_tab numcolor white green   green green  ;
_dasp_tab row " "  `INCS'[`kb']  `ABSC'[`kb'] `RELC'[`kb'];
};
	_dasp_tab sep,bot;
foreach _z of local _many {; di as text "{col 5}`_z'"; };


if ("`ste'"~="yes") {;
cap drop Source; qui gen Source="";
forvalues k=1/$indica {;
qui replace Source = `"`k': `_n`k''"'    in `k';
};

if ("`appr'"=="shapley") {;

di _n as text "{col 5}Marginal contributions";
_dasp_tab vars level_1-level_$indica, names(Source) first("Sources") rows($indica) fmt(%18.6f);

}; 
};
local _np = $indica + ("`model'" != "semilog");
if (`_gask') _dasp_gpart, type(`_gtype') gval(`gval') n(`_np') step(2) rel(`RELC') names(`Variable') iname("`=cond("`index'"=="scvar", "Squared CV", cond("`index'"=="cvar", "CV", "`ind'"))'") value("`=strtrim(string(`tineq', "%6.3f"))'") sgra(`sgra') egra(`egra') gopts(`options');
tempname _R; matrix `_R' = J(`_np', 2, 0);
forvalues k=1/`_np' {;
 local k1 = (`k'-1)*2+1;
 matrix `_R'[`k',1] = `ABSC'[`k1']; matrix `_R'[`k',2] = `RELC'[`k1'];
};
matrix colnames `_R' = Absolute Relative;
local _rn "";
forvalues k=1/`_np' {; local _rn `_rn' `=cond(`k' > $indica | "``k''" == "_p_resi", "Residual", cond("``k''" == "_p_cons", "Constant", "`_rn`k''"))'; };
cap matrix rownames `_R' = `_rn';
tempname _Q; local _rn "";
foreach j of local _cv {;
if ("`_k`j''" != "" & `_det') {;
matrix `_R`j'' = (`_R`j'' \ `_R`j''/`tineq')';
matrix `_Q' = nullmat(`_Q') \ `_R`j'';
foreach i of local _k`j' {; local _rn `_rn' `_v`j'':`i'; };
};
};
ereturn clear; ereturn scalar total = `tineq'; ereturn matrix factors = `_R';
if ("`_rn'" != "") {;
matrix colnames `_Q' = Absolute Relative; matrix rownames `_Q' = `_rn';
ereturn matrix categories = `_Q';
};

/* the estimates of the tables, in e() */
_dasp_epost rbdineq, tables title(`"rbdineq"') cmdline(`"rbdineq `_full0'"');
end;  

