
/*************************************************************************/
/* The dsineqg Stata module                                              */
/* Conceived and programmed by Dr. Araar Abdelkrim  (2006-2010)          */
/* Universite Laval, Quebec, Canada                                      */
/* email : aabd@ecn.ulaval.ca                                            */
/* Phone : 1 418 656 7507                                                */
/*************************************************************************/




#delim ;

capture program drop nargs;
program define nargs, rclass;
version 9.2;
syntax varlist(min=0);
quietly {;
tokenize `varlist';
local k = 1;
mac shift;
while "``k''" ~= "" {; 
local k = `k'+1 ;
};
};
global indica=`k';
end;



cap program drop dsineqg2_gini; 
program define dsineqg2_gini, rclass;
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
cap program drop dsineqg2_atk;
program define dsineqg2_atk, rclass;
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
cap program drop dsineqg2_cvar;
program define dsineqg2_cvar, rclass;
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
cap program drop dsineqg2_ge;
program define dsineqg2_ge, rclass;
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




capture program drop dsineqg;
program define dsineqg, eclass;
/* the estimates of the user (e()) are put aside: given back at the end, unless the command leaves its own; the tables drawn are kept for e() */
local _full0 `"`0'"';
tempname _ue;
_estimates hold `_ue', restore nullok;
global dasp_hold "`_ue'";
_dasp_tab keep;
syntax varlist (min=1 max=1) [, HGroup(varname) HSize(varname) 
INDEX(string) EPSilon(real 0.5) THETA(real 0.5)  DEC(int 6) DGRA(int 0) SGRA(string) EGRA(string) GVAL(string) *] ;
local _full0 `"`0'"';
if ("`hgroup'"=="") {;
di as err "option hgroup() is required: the variable of the groups";
exit 198;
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
dsineqg `_full0';
exit;
};
if ("`hgroup'"!="") _dasp_hgnum `hgroup';
version 9.2;
timer clear 1;
timer on 1;


if ("`index'"=="")           local index="gini";
if (!inlist("`index'", "gini", "atk", "cvar", "ge")) {;
di as err "index(`index') is not an index of dsineqg: write gini, atk, cvar or ge";
exit 198;
};
if ("`index'"=="atk" & `epsilon' < 0) {;
di as err "epsilon(`epsilon'): the aversion to inequality is 0 or more";
exit 198;
};
/* the incomes for which the index is not defined (the logarithm of 0...) are left out */
if (inlist("`index'", "atk", "ge")) {;
 local _q = cond("`index'"=="atk", 1-`epsilon', `theta');
 tempvar _und;
 qui gen byte `_und' = cond(`_q' <= 0, `varlist' <= 0, cond(`_q' == 1 & "`index'"=="ge" | `_q' != int(`_q'), `varlist' < 0, 0));
 qui count if `_und';
 if (r(N) > 0) {;
  local _n = r(N);
  qui count if `_und' & `varlist' == 0;
  di as text "{err:Warning} : `_n' observation" cond(`_n' > 1, "s", "") " left out: `varlist' is " cond(r(N)==`_n', "equal to 0", cond(r(N)==0, "negative", "0 or negative")) ", and the index is not defined for this value";
  preserve;
  qui drop if `_und';
  dsineqg `_full0';
  exit;
 };
};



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
tokenize  `varlist';
_nargs    `varlist';
preserve;
};






_dasp_wvar;
if ( "`r(settings)'"==", clear") qui svyset _n, vce(linearized);
local ll=length("`1': `grlab`1''");

local hweight="";
_dasp_wvar;
local hweight=`"`e(wvar)'"';
cap ereturn clear;
tempvar fw;
quietly{;
gen `fw'=1;
if ("`hsize'"  ~="")     replace `fw'=`fw'*`hsize';
if ("`hweight'"~="")     replace `fw'=`fw'*`hweight';
};


tempvar _muk;
qui gen `_muk'=0;

qui count;

qui sum `fw';
local suma = `r(sum)';



local ll=0;

 tokenize `varlist';



qui svyset ;
if ( "`r(settings)'"==", clear") qui svyset _n, vce(linearized);

local hweight=""; 
_dasp_wvar; 
local hweight=`"`e(wvar)'"';
cap ereturn clear; 

tempvar hw; 
qui gen `hw'=1; 
if ("`hweight'"~="") qui replace `hw'=`hweight';

tempvar fw;
qui gen `fw'=1;
qui replace `fw'=`fw'*`hw';
tempvar hs;
qui gen `hs'=1;
if ("`hsize'"~="")   qui replace `hs'=`hsize';
qui replace `fw'=`fw'*`hs'; 


tempvar mu muk mu_muk t1 tt1 t2 tt2;


gen `t1' = `fw'*`1';
gen `t2' = `fw';
tempvar _key;
gen `_key' = _n;
qui by `hgroup', sort : egen double `tt1'  = total(`t1');
qui by `hgroup', sort : egen double `tt2'  = total(`t2');
sort `_key', stable;

qui gen `muk' = `tt1'/`tt2';
qui sum `1' [aw=`fw'], meanonly;
gen `mu' = `r(mean)';
gen `mu_muk' = `1'*`mu'/`muk';



if ("`index'"=="gini") {;
qui dsineqg2_gini `1', fweight(`fw');
local c1 = `r(ineq)';
qui dsineqg2_gini `muk', fweight(`fw');
local c2 = `r(ineq)';
qui dsineqg2_gini `mu_muk', fweight(`fw');
local c3 = `r(ineq)';
};
if ("`index'"=="cvar") {;
qui dsineqg2_cvar `1', fweight(`fw');
local c1 = `r(ineq)';
qui dsineqg2_cvar `muk', fweight(`fw');
local c2 = `r(ineq)';
qui dsineqg2_cvar `mu_muk', fweight(`fw');
local c3 = `r(ineq)';
};

if ("`index'"=="atk") {;
 qui dsineqg2_atk `1', fweight(`fw') epsilon(`epsilon');

local c1 = `r(ineq)';
qui dsineqg2_atk `muk', fweight(`fw') epsilon(`epsilon');
local c2 = `r(ineq)';
qui dsineqg2_atk `mu_muk', fweight(`fw') epsilon(`epsilon');
local c3 = `r(ineq)';
 };
if ("`index'"=="ge")  {;
  qui dsineqg2_ge `1', fweight(`fw')  theta(`theta');
local c1 = `r(ineq)';
qui dsineqg2_ge `muk', fweight(`fw')  theta(`theta');
local c2 = `r(ineq)';
qui dsineqg2_ge `mu_muk', fweight(`fw') theta(`theta');
local c3 = `r(ineq)';
 };

local vindex = `c1';
local inter = 0.5*(`c1'-`c3'+`c2'-0);
local intra = 0.5*(`c1'-`c2'+`c3'-0);
local rinter = `inter' / `vindex' ;
local rintra = `intra' / `vindex' ;




qui count;
if (r(N) < $indica + 3) qui set obs `=$indica + 3';
shapar $indica;




tempvar vv1 vv2   ;





cap drop _shav;
qui gen  _shav=0;

tempvar Group INCS  ABSC  RELC;
qui gen `Group'="";
qui gen `INCS'=0;
qui gen `ABSC'=0;
qui gen `RELC'=0;


_dasp_kern;
local _par = cond("`index'"=="ge", `theta', cond("`index'"=="atk", `epsilon', 0));
mata: _dk_shvineqg("`1'", "`muk'", "`mu'", "`hgroup'", "gn1", "`fw'", "`index'", `_par', `c2', $indica);


local ll=24;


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

local kk = gn1[`k'];
if ( "`grlab`kk''" == "") local grlab`kk' = "Group_`kk'";
qui replace `Group' = "`kk': `grlab`kk''" in `k';
local ll=max(`ll',length("`kk': `grlab`kk''"));



local k1= (`k'-1)+1;




qui sum ``k'' [aw=`fw']; 


tempvar shav; qui gen `shav'=0;
qui replace `shav'         =  _shav*_shapwe`k';
qui sum `shav';
qui replace `ABSC'         = `r(sum)'               in `k1';
qui replace `RELC'         = `r(sum)'/(`vindex')     in `k1';

};





timer off 1;
qui timer list 1;
local ptime = `r(t1)';

local ka=`k1'+2;
local kb=`k1'+3;
qui replace `Group'     = "Population" in `ka';



qui replace `ABSC'         = `intra'  in `ka';

qui replace `RELC'         = 1.0    in `ka';
qui replace `RELC'         = 0.0    in `kb';


                     local kindex = "Gini";
if "`index'"== "atk"  local kindex = "Atkinson";
if "`index'"== "ge"   local kindex = "Generalised Entropy";
if "`index'"== "cvar" local kindex = "Coefficient of Variation";



 tempname table;
	_dasp_tab new, col(3) group(`hgroup') level(`level');
	_dasp_tab width |`ll'|16 16|;
	_dasp_tab strcolor . . yellow ;
	_dasp_tab numcolor  yellow yellow yellow;
	_dasp_tab numfmt %12.0g   %12.`dec'f %12.`dec'f ;
       di _n as text "{col 4} Decomposition of the `kindex' inequality index by population groups (using the Shapley value).";
       di as text  "{col 5}Execution  time :    "  %10.2f `ptime' " second(s)";
       
       if ("`hsize'"!="")   di as text     "{col 5}Household size  :  `hsize'";
       if ("`hweight'"!="") di as text     "{col 5}Sampling weight :  `hweight'";
       if ("`hgroup'"!="")  di as text     "{col 5}Group variable  :  `hgroup'";
     
	_dasp_tab sep, top;
	_dasp_tab titles "            "   "Absolute  " "Relative  " ;
	_dasp_tab titles "Components       "    "Contribution " "Contribution " ;
	_dasp_tab sep, mid;
    _dasp_tab numcolor white yellow yellow   ;
 
	_dasp_tab row "Inter-Group"   `inter' `rinter';	
	 _dasp_tab sep, mid;
	 _dasp_tab row "Intra-Group Components"   "" "";
	 
	  forvalues i=1/`k1'{;
             _dasp_tab numcolor  .  .  .    ;
             _dasp_tab row `Group'[`i']  `ABSC'[`i'] `RELC'[`i']; 
                    };
					 _dasp_tab sep, mid;
	_dasp_tab row "Intra-Group"   `intra' `rintra';                
    _dasp_tab sep, mid;
    _dasp_tab numcolor white yellow yellow   ;
    _dasp_tab row "Total" `vindex'  1.0;
	_dasp_tab sep, bot;
tempname _R;
matrix `_R' = J($indica, 2, 0);
forvalues k=1/$indica {;
 matrix `_R'[`k',1] = `ABSC'[`k'];
 matrix `_R'[`k',2] = `RELC'[`k'];
};
matrix colnames `_R' = Absolute Relative;
if (`_gask') {;
tempname _gd; matrix `_gd' = J($indica+1, 1, 0); local _gn "";
forvalues k=1/$indica {;
 matrix `_gd'[`k',1] = 100*`RELC'[`k'];
 local _gn `"`_gn' "`=regexr(`Group'[`k'], "^[0-9]+: ", "")'""';
};
matrix `_gd'[$indica+1,1] = 100*`rinter'; local _gn `"`_gn' "Between the groups""';
local _gc `""`=cond("`index'"=="ge", "Entropy index", "`kindex'")'" "`=strtrim(string(`vindex', "%6.3f"))'""';
if (`_gtype' == 1) _dasp_gdec hbar, values(`_gd') names(`_gn') unit("%") vfmt("%5.1f") xtitle("Contribution (total = 100%)") sgra(`sgra') egra(`egra') gopts(`options');
if (`_gtype' == 2) _dasp_gdec square, gval(`gval') values(`_gd') names(`_gn') ltitle("Contribution" "(total = 100%)") sgra(`sgra') egra(`egra') gopts(`options');
if (`_gtype' == 3) _dasp_gdec donut, pie gval(`gval') values(`_gd') names(`_gn') ltitle("Contribution" "(total = 100%)") sgra(`sgra') egra(`egra') gopts(`options');
if (`_gtype' == 4) _dasp_gdec donut, gval(`gval') values(`_gd') names(`_gn') ltitle("Contribution" "(total = 100%)") center(`_gc') sgra(`sgra') egra(`egra') gopts(`options');
};
ereturn clear;
ereturn scalar total = `vindex';
ereturn scalar between = `inter';
ereturn scalar within = `intra';
ereturn matrix groups = `_R';





/* the estimates of the tables, in e() */
_dasp_epost dsineqg, tables title(`"The decomposition of inequality indices by groups, with the Shapley approach"') cmdline(`"dsineqg `_full0'"');
end;
    

