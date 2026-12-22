/*************************************************************************/
/* DASP  : Distributive Analysis Stata Package  (version 2.3)            */
/*************************************************************************/
/* Conceived and programmed by Dr. Araar Abdelkrim   (2006-2012)          */
/* Universite Laval, Quebec, Canada                                      */
/* email : aabd@ecn.ulaval.ca                                            */
/* Phone : 1 418 656 7507                                                */
/*************************************************************************/
/* module  : egftg                                                       */
/*************************************************************************/


#delim ;
set more off;

capture program drop nargs;
program define nargs, rclass;
version 9.0;
syntax varlist(min=0);
quietly {;
tokenize `varlist';
local k = 1;
mac shift;
while "``k''" ~= "" {; 
local k = `k'+1;
};
};
global indica=`k';
end;



cap program drop pscong; // (equation_27)
program define pscong, rclass;
syntax varlist(min=1 max=1) [, RHO(real 2) HWeight(varname) HSize(varname) HGroup(varname) NGroup(string) RAnk(varname)];
version 8.0;
tokenize `varlist';
qui {;
preserve;
tempvar fw;
tempvar fwg;
qui gen `fw'=1;
if ("`hsize'"  ~="")     replace `fw'=`fw'*`hsize';
if ("`hweight'"~="")     replace `fw'=`fw'*`hweight';
qui gen `fwg'=`fw';
if ("`hgroup'"~="")      replace `fwg'=`fwg'*(`hgroup'==`ngroup');
if ("`rank'"=="")        _dasp_gsort `1';
if ("`rank'"~="")        _dasp_ties `1', rank(`rank') fw(`fw');
if ("`rank'"~="")        _dasp_gsort `rank';
cap drop if `1' >=.; 
cap drop if `fw'>=.;
gen _dg_vr = sum(`fw')^`rho'; gen _dg_p = _dg_vr  - _dg_vr[_n-1];
replace _dg_p = _dg_vr[1] in 1; 
replace _dg_p = _dg_p / _dg_vr[_N];
_dasp_ties, rank(`1') fw(`fw') ethical(_dg_p);

qui sum `1' [aw=`fwg']; 
local mug = `r(mean)';
qui sum `1' [aw=`fw']; 
local mu = `r(mean)';

gen   _dg_xi = sum((`mug'-`1')*_dg_p*(`hgroup'==`ngroup'));  
local xi = _dg_xi[_N];

local pscong = (`xi'/`mu');

};
qui sum `fwg' ; 
local s1=`r(sum)'; 
qui sum `fw' ; 
local s2=`r(sum)'; 
local phg=`s1'/`s2';
return scalar pscong = `pscong';
return scalar icrg   = `pscong'*(`mu')/(`mug'*`phg');
restore; 
end;


cap program drop agini;
program define agini, rclass;
syntax varlist(min=1 max=1) [, RHO(real 2)  HWeight(varname) HSize(varname) HGroup(varname) NGroup(string) RAnk(varname)];
version 8.0;
tokenize `varlist';
qui {;
preserve;
tempvar fw;
qui gen `fw'=1;
if ("`hsize'"  ~="")     replace `fw'=`fw'*`hsize';
if ("`hweight'"~="")     replace `fw'=`fw'*`hweight';
if ("`hgroup'"~="")      replace `fw'=`fw'*(`hgroup'==`ngroup');
if ("`rank'"=="")        _dasp_gsort `1';
if ("`rank'"~="")        _dasp_ties `1', rank(`rank') fw(`fw');
if ("`rank'"~="")        _dasp_gsort `rank';
cap drop if `1' >=.; 
cap drop if `fw'>=.;
gen _dg_vr = sum(`fw')^`rho'; gen _dg_p = _dg_vr  - _dg_vr[_n-1];
replace _dg_p = _dg_vr[1] in 1; replace _dg_p = _dg_p / _dg_vr[_N];
gen  _dg_xi = sum(_dg_p*`1');  local xi = _dg_xi[_N];
sum `1' [aw=`fw']; local mu = `r(mean)';
local gini = 1 - `xi'/`mu';
restore; 
};
return scalar gini = `gini';
return scalar mu   = `mu'  ;
end;

cap program drop totwimp;
program define totwimp, rclass;
syntax varlist(min=2) [, RHO(real 2) HWeight(varname) HSize(varname) HGroup(varname) NGroup(string) RAnk(varname)];
version 8.0;
tokenize `varlist';
qui {;
preserve;
tempvar fw;
qui gen `fw'=1;
if ("`hsize'"  ~="")     replace `fw'=`fw'*`hsize';
if ("`hweight'"~="")     replace `fw'=`fw'*`hweight';
if ("`hgroup'"~="")      replace `fw'=`fw'*(`hgroup'==`ngroup');
if ("`rank'"=="")        _dasp_gsort `1';
//if ("`rank'"~="")        _dasp_gsort `rank';
cap drop if `1' >=.; 
cap drop if `fw'>=.;
gen _dg_vr = sum(`fw')^`rho'; gen _dg_p = _dg_vr  - _dg_vr[_n-1];
replace _dg_p = _dg_vr[1] in 1; replace _dg_p = _dg_p / _dg_vr[_N];
_dasp_ties, rank(`1') fw(`fw') ethical(_dg_p);
gen  _dg_xi = sum(_dg_p*(`2'-`1'));  local xi = _dg_xi[_N];
sum `1' [aw=`fw']; local mu = `r(mean)';
local totwimp = `xi'/`mu';
restore; 
};
return scalar totwimp = `totwimp';
return scalar mu   = `mu'  ;
end;



capture program drop ifg;
program define ifg, rclass;
version 9.0;
syntax varlist [,  HWeight(varname) HGroup(varname) GNumber(int -1) AL(real 0) PL(string) type(string)];
tokenize `varlist';
cap drop _hhw;
gen      _hhw=1;
if ("`hweight'"!="") qui replace  _hhw=`hweight';
qui sum _hhw;
local s3=`r(mean)';
if ("`hgroup'"!="")  qui replace  _hhw=_hhw*(`hgroup'==`gnumber');
cap drop _num;
qui gen  _num=0;
if (`al' == 0) qui replace                      _num = _hhw*(`pl'> `1');
if (`al' ~= 0  & "`type'"~="nor" )  qui replace _num = _hhw*(`pl'-`1')^`al'  if (`pl'>`1');
if (`al' ~= 0  & "`type'"=="nor" )  qui replace _num = _hhw*((`pl'-`1')/`pl')^`al'  if (`pl'>`1');
qui sum _num;
local s1=`r(mean)';
qui sum _hhw;
local s2=`r(mean)';
return scalar est   = `s1'/`s2';
return scalar psh   = `s2'/`s3';
end;


/***************************************/
/* Density function                    */
/***************************************/

cap program drop den;                    
program define den, rclass;             
syntax varlist(min=1 max=1) [, HSize(string) HWeight(string) HGroup(string) GNumber(integer 1) XVal(real 0) ] ; 
tokenize `varlist';
tempvar x s1 s2 fw;
gen `fw' = 1;
if ("`hsize'"  ~="")    qui replace `fw'=`fw'*`hsize';
if ("`hweight'"~="")    qui replace `fw'=`fw'*`hweight';
local prop = 1;
if ("`hgroup'" ~="") {;
qui sum `fw';
local pop = `r(sum)';
qui sum `fw' if(`hgroup' == `gnumber');
local psh = `r(sum)'/`pop';
};
if ("`hgroup'" ~="")    qui replace `fw'=`fw'*(`hgroup'==`gnumber');  
gen `x' = `1';                 
qui su `x' [aw=`fw'], detail;            
local tmp = (`r(p75)'-`r(p25)')/1.34;                           
local tmp = (`tmp'<`r(sd)')*`tmp'+(`tmp'>=`r(sd)')*`r(sd)';     
local h   = 0.9*`tmp'*_N^(-1.0/5.0);                                                                              
gen `s1' = sum( `fw' *exp(-0.5* ( ((`xval'-`x')/`h')^2  )  ));  
gen `s2' = sum( `fw' );
return scalar den = `s1'[_N]/( `h'* sqrt(2*c(pi)) * `s2'[_N] ); 
return local psh `psh'; 
end;


capture program drop efgtg;
program define efgtg, rclass;
version 9.0;
/* the estimates of the user (e()) are put aside: given back at the end, unless the command leaves its own; the tables drawn are kept for e() */
local _full0 `"`0'"';
tempname _ue;
_estimates hold `_ue', restore nullok;
global dasp_hold "`_ue'";
_dasp_tab keep;
syntax varlist(min=1 max=1)[, ETHIC(string) HSize(varname)  HGroup(varname) RHO(real 2) ALpha(real 0) PLine(real 0) prc(real 1) type(string) dist(string) INDex(string) STE(string) dec(int 6) CI(real 5)];
if ("`hgroup'"=="") {;
di as err "option hgroup() is required: the variable of the groups";
exit 198;
};
_dasp_chkel, pline(`pline') alpha(`alpha');
/* the observations with a missing value are left out, with a warning; the command then runs on the others */
qui _dasp_left `varlist' `hsize' `hgroup', count;
if (r(N) > 0) {;
preserve;
_dasp_left `varlist' `hsize' `hgroup';
efgtg `0';
capture _estimates drop `_ue';
return add;
exit;
};
_dasp_ethic "`ethic'" `0';
if ("`hgroup'"!="") _dasp_hgnum `hgroup';
local type="nor";
if ("`hgroup'"!="") {;
preserve;

local prc=`prc'/100;
qui svyset ;
if ( "`r(settings)'"==", clear") qui svyset _n, vce(linearized);

local hweight=""; 
_dasp_wvar; 
local hweight=`"`e(wvar)'"';
cap ereturn clear; 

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
nargs    `varlist';
preserve;
};


local ll=length("`1': `grlab`1''");
cap drop _ths;
qui gen _ths=1;
if ( "`hsize'"!="") qui replace _ths=`hsize';

cap drop _w;
qui gen _w = _ths ;
if ( "`hweight'"!="") qui replace _w=_ths*`hweight';

qui sum `1' [aw=_w];
local mu=`r(mean)';



gen _y_mu=`mu';
gen _y_mug=0;
gen _y_phi=0;
gen _y_mu_mug=0;



cap drop _sy _sy2;
gen _sy =`1'+`prc'*(`1'-`mu');
gen _sy2=0;
gen _sy3=0;



if (`alpha'==0){;
ifg `1' , hw(_w) pl(`pline') al(`alpha') type(`type');
local p_y = `r(est)';
ifg _sy , hw(_w) pl(`pline') al(`alpha') type(`type');
local p_sy = `r(est)';
local simp =`p_sy'-`p_y';
den `1' , hw(_w) xval(`pline');
local fz=`r(den)';
local timp=`fz'*(`mu'-`pline')*`prc';
};

if (`alpha'>0){;
ifg `1' , hw(_w) pl(`pline') al(`alpha') type(`type');
local p_y = `r(est)';
local al1=`alpha'-1;
ifg `1' , hw(_w) pl(`pline') al(`al1') type(`type');
local p_y_1 = `r(est)';
ifg _sy , hw(_w) pl(`pline') al(`alpha') type(`type');
local p_sy = `r(est)';

local simp =`p_sy'-`p_y';
local timp=`alpha'*(`p_y'+`p_y_1'*(`mu'-`pline')/`pline')*`prc';
};

global p_y=`p_y';
qui agini `1' , rho(`rho') hw(_w);
global I_y=`r(gini)';


local CW=0;
local CB2=0;
local CB3=0;
local cons2=0;

qui gen _dg_Group="";
qui gen _dg_EST=0;
qui gen _dg_EST2=0;
qui gen _dg_EST3=0;
qui gen _dg_EST4=0;

qui gen _dg_COMP="";
qui gen _dg_IMPC =0;
qui replace _dg_COMP = "TOTAL"      in 1;
qui replace _dg_IMPC = `timp'/$p_y  in 1;
global timp=`timp';
local swipov=0;

forvalues k = 1/$indica {;
local kk = gn1[`k'];
pscong `1', rho(`rho') hweight(_w) hgroup(`hgroup') ngroup(`kk');
local pscong=`r(pscong)';
local icrg=`r(icrg)';


qui sum `1' [aw=_w] if (`hgroup'==`kk');
local mug=`r(mean)';


qui replace _y_mug=`mug' if (`hgroup'==`kk');
qui sum _w if (`hgroup'==`kk'); local s1=`r(sum)';
qui sum _w ; local s2=`r(sum)';
local phi=`s1'/`s2';
qui replace _y_phi=`phi' if (`hgroup'==`kk');
qui replace _y_mu_mug=(`mu'/`mug')*`1'                  if (`hgroup'==`kk');
qui replace _sy2=`1'+`prc'*(`mug'-`mu')               if (`hgroup'==`kk');
qui replace _sy3=`1'+`1'*(`prc'*(`mug'-`mu')/`mug')   if (`hgroup'==`kk');


cap drop _syg;
gen _syg =`1'+`prc'*(`1'-`mug')*(`hgroup'==`kk');

ifg _syg , hw(_w) pl(`pline') al(`alpha') type(`type');
local p_y_t = `r(est)';
qui agini _syg , rho(`rho') hw(_w);
local I_y_t=`r(gini)';
local relpg=((`p_y_t'-$p_y)/$p_y);
local relig=((`I_y_t'-$I_y)/$I_y);
local sim_elas=`relpg'/`relig'; 


if (`alpha'==0){;
den `1' , hw(_w) xval(`pline') hg(`hgroup') gnumber(`kk');
local fz = `r(den)';
local psh=`r(psh)';
local timp =`fz'*(`mug'-`pline')*`prc';
local timp2=`fz'*(`mu'-`mug')*`prc';
local timp3=`fz'*(`mu'-`mug')/`mug'*`pline'*`prc';
local timp4=`psh'*(`mug'-`mu')/`mu'*`icrg';
};

if (`alpha'>0){;
ifg `1' , hw(_w) pl(`pline') al(`alpha') type(`type') hg(`hgroup') gnumber(`kk');
local p_y = `r(est)';
local psh=`r(psh)';
local al1=`alpha'-1;
ifg `1' , hw(_w) pl(`pline') al(`al1') type(`type') hg(`hgroup') gnumber(`kk');
local p_y_1 = `r(est)';
local timp=`alpha'*(`p_y'+`p_y_1'*(`mug'-`pline')/`pline')*`prc';
local timp2=`alpha'*(`p_y_1'*(`mu'-`mug')/`pline')*`prc';
local timp3=`alpha'*(`mug'-`mu')/`mug'*(`p_y'-`p_y_1')*`prc';
local timp4=`psh'*(`mug'-`mu')/`mu'*`icrg';
};


ifg _sy2 , hw(_w) pl(`pline') al(`alpha') type(`type');
local p_sy2 = `r(est)';
local simp2 =`p_sy2'-$p_y;

ifg _sy3 , hw(_w) pl(`pline') al(`alpha') type(`type');
local p_sy3 = `r(est)';
local simp3 =`p_sy3'-$p_y;


local CW=`CW'+`psh'*`timp';
local CB2=`CB2'+`psh'*`timp2';
local CB3=`CB3'+`psh'*`timp3';
local cons2=`cons2'+`timp4';


local pscong=`pscong'*`prc';

qui replace _dg_EST       = `psh'           in    `k';
qui replace _dg_EST2      = (`psh'*`timp')  in    `k';
qui replace _dg_EST3      = `pscong'        in    `k';
qui replace _dg_EST4      = ((`psh'*`timp')/$p_y)/(`pscong'/$I_y)   in    `k';
local swpov= `swpov' +`psh'*`timp';


if (`kk'==1){;
return scalar th = _dg_EST4[`k'];
return scalar sm = `sim_elas' ;
};

if ( "`grlab`kk''" == "") local grlab`kk' = "Group_`kk'";
qui replace _dg_Group = "`kk': `grlab`kk''" in `k';
local ll=max(`ll',length("`kk': `grlab`kk''"));
};



local ll=max(`ll',10);




qui replace _dg_COMP = "Within"      in 2;
qui replace _dg_IMPC = `CW'/$p_y     in 2;


if (`alpha'==0){;
den _y_mug , hw(_w) xval(`pline');
local fz = `r(den)';
local CB=`fz'*(`mu'-`pline')*`prc';
};
if(`alpha'>0){;
ifg _y_mug , hw(_w) pl(`pline') al(`alpha') type(`type') ;
local p_y = `r(est)';
local al1=`alpha'-1;
ifg _y_mug  , hw(_w) pl(`pline') al(`al1') type(`type');
local p_y_1 = `r(est)';
local CB=`alpha'*(`p_y'+`p_y_1'*(`mu'-`pline')/`pline')*`prc';
};


qui agini _y_mug , rho(`rho') hw(_w) rank(`1');
local cons1=`r(gini)';

local consbgin=(`cons1'+`cons2');
qui replace _dg_COMP = "Between_AP1" in 3;
qui replace _dg_COMP = "Between_AP2" in 4;
qui replace _dg_COMP = "Between_AP3" in 5;
qui replace _dg_IMPC = `CB'/$p_y       in 3;
qui replace _dg_IMPC = `CB2'/$p_y      in 4;
qui replace _dg_IMPC = (`CB3'/$p_y)/(`consbgin'/$I_y)      in 5;

qui totwimp `1' _y_mug _y_phi , rho(`rho') hw(_w);
local totwi=`r(totwimp)'*`prc';

qui gen _sy4=`1'+(`prc'*(`1'-_y_mug))  ;

qui agini _sy4 , rho(`rho') hw(_w);
local twgini=(`r(gini)'-$I_y);



local j=$indica+1;
local k=$indica+2;
local l=$indica+3;

local consbgin=`consbgin'*`prc';

qui replace _dg_EST       = .   in    `j';
qui replace _dg_EST2      =  `swpov'                           in    `j';
qui replace _dg_EST3      = `totwi'                            in    `j';
qui replace _dg_EST4      = (`swpov'/$p_y)/((`totwi')/$I_y)   in    `j';

return scalar is2 = `swpov' ;
return scalar el2 = (`swpov'/$p_y)/((`totwi')/$I_y) ;

qui replace _dg_EST       = .           in    `k';
qui replace _dg_EST2      = (`CB3')     in    `k';
qui replace _dg_EST3      = `consbgin'    in    `k';
qui replace _dg_EST4      = (`CB3'/$p_y)/((`consbgin')/$I_y)   in    `k';


return scalar is3 = `CB3';
return scalar el3 = (`CB3'/$p_y)/((`consbgin')/$I_y);

ifg _sy3 , hw(_w) pl(`pline') al(`alpha') type(`type');
local p_sy3 = `r(est)';
local simp3 =(`p_sy3'-$p_y)/$p_y;


qui agini _sy3 , rho(`rho') hw(_w);
local tbgini=(`r(gini)'-$I_y)/$I_y;


local simgam=`simp3'/`tbgini';


return scalar sm2= `simgam' ;
return scalar tm2= _dg_EST4[`k'];


qui replace _dg_EST       = 1.0                     in    `l';
qui replace _dg_EST2      = $timp                   in    `l';
qui replace _dg_EST3      = $I_y*`prc'            in    `l';
qui replace _dg_EST4      = ($timp/$p_y)/`prc'    in    `l';


return scalar is1= $timp;
return scalar el1= ($timp/$p_y)/`prc';

if ("`dist'"!="no"){;
set more off;
tempname table;
	_dasp_tab new, col(2) group(`hgroup') level(`level');
	_dasp_tab width |15|18|;
	_dasp_tab strcolor . . ;
	_dasp_tab numcolor yellow yellow    ;
	_dasp_tab numfmt %16.0g  %16.`dec'f   ;
      di _n as text "{col 3}Poverty and inequality indices";
	_dasp_tab sep, top;
	_dasp_tab titles "Indices  " "Estimate "     ;
	_dasp_tab sep, mid;
	local nalt = "ddd";
      _dasp_tab numcolor white yellow ;
      _dasp_tab row "FGT   " $p_y;
      _dasp_tab row "Gini  " $I_y;
     _dasp_tab sep,bot;

local j=$indica+1;
local k=$indica+2;
local l=$indica+3;


tempname table;
	_dasp_tab new, col(5) group(`hgroup') level(`level');
	_dasp_tab width |`ll'|16|16|16|16|;
	_dasp_tab strcolor . . yellow yellow yellow  ;
	_dasp_tab numcolor yellow yellow .  .  . ;
	_dasp_tab numfmt %16.0g  %16.`dec'f  %16.`dec'f  %16.`dec'f  %16.`dec'f;
	 di _n as text "{col 3}Marginal impacts and elasticities of poverty with respect to within/between" _n "{col 3}group inequality";
	_dasp_tab sep, top;
	_dasp_tab titles "Group  " "Population "     "Marginal       "  "Marginal      " "Elasticity  " ;
	_dasp_tab titles "       " "Share      "     "impact on ineq."  "impact on pov." "            ";
	_dasp_tab sep, mid;
	local nalt = "ddd";
	forvalues i=1/$indica{;
            _dasp_tab numcolor white yellow yellow yellow yellow ;
		_dasp_tab row _dg_Group[`i'] _dg_EST[`i']  _dg_EST3[`i']  _dg_EST2[`i']  _dg_EST4[`i'];
          
	};
  _dasp_tab sep,mid;
  _dasp_tab row "Within" _dg_EST[`j']  _dg_EST3[`j']  _dg_EST2[`j']  _dg_EST4[`j'];
  _dasp_tab sep,mid;
  _dasp_tab row "Between" _dg_EST[`k']  _dg_EST3[`k']  _dg_EST2[`k']  _dg_EST4[`k'];
  _dasp_tab sep,mid;
  _dasp_tab row "Population"   _dg_EST[`l']  _dg_EST3[`l']  _dg_EST2[`l']  _dg_EST4[`l'];
  _dasp_tab sep,bot;

};
tempname RS;
mkmat _dg_EST _dg_EST3 _dg_EST2 _dg_EST4 in 1/`l', matrix(`RS');
matrix colnames `RS' = share inequality poverty elasticity;
return matrix est = `RS';
return scalar  tot = _dg_IMPC[1];
return scalar stot = `simp'/$p_y;
return scalar sb2  = `simp2'/$p_y;
return scalar sb3  = `simp3'/$p_y;
return scalar wit  = _dg_IMPC[2];
return scalar bet  = _dg_IMPC[3];
return scalar bet2 = _dg_IMPC[4];
return scalar bet3 = _dg_IMPC[5];


restore;
/* the estimates of the tables, in e() */
_dasp_epost efgtg, tables title(`"The elasticity of poverty with respect to the inequality within and between groups"') cmdline(`"efgtg `_full0'"');
end;


