/*************************************************************************/
/* DASP  : Distributive Analysis Stata Package  (version 2.3)            */
/*************************************************************************/
/* Conceived and programmed by Dr. Araar Abdelkrim   (2006-2012)          */
/* Universite Laval, Quebec, Canada                                       */
/* email : aabd@ecn.ulaval.ca                                            */
/* Phone : 1 418 656 7507                                                */
/*************************************************************************/
/* module  : efgtineq                                                      */
/*************************************************************************/

#delim ;


capture program drop efgtineq2;
program define efgtineq2, rclass;
version 9.2;
syntax varlist [,  HWeight(string) HSize(string) HGroup(varname)
 GNumber(int -1) AL(real 0) PL(string)  CONF(string) LEVEL(real 95) INEQ(string)];
preserve;
tokenize `varlist';
                     qui drop if `1'>=. ;
if ("`hsize'"!="")   qui drop if `hsize'>=.;
if ("`fweight'"!="") qui drop if `fweight'>=.;
tempvar hs hst;
gen `hs' =`hsize';
gen `hst'=`hsize';


if ("`hgroup'"~="")     qui replace `hs'  =`hs'*(`hgroup'==`gnumber');






 sort `1', stable;


tempvar sw fw fwt ;
gen `sw'=1;
if ("`hweight'"!="")   qui replace `sw'=`hweight';

gen `fw' =`hs'*`sw';
gen `fwt'=`hst'*`sw';



tempvar smw smwt smwy smwyt l1smwy l1smwyt ca;
gen `smw'   =sum(`fw');
gen `smwy'  =sum(`1'*`fw');
local mug=`smwy'[_N]/`smw'[_N];

tempvar inc;
gen `inc'=`1'; 
if ("`hgroup'"~="")  qui replace `inc'=`mug' if `hgroup'!=`gnumber';

gen `smwt'   =sum(`fwt');
gen `smwyt'  =sum(`inc'*`fwt');
local mug=`smwy'[_N]/`smw'[_N];


gen `l1smwyt'=0; 

local sumat=`smwt'[_N];
qui count;


qui replace `l1smwyt' = `smwyt'[_n-1] if _n >= 2;

gen `ca'=`mug'+`inc'*((1.0/`smwt'[_N])*(2.0*`smwt'-`fwt')-1.0) - (1.0/`smwt'[_N])*(2.0*`l1smwyt'+`fwt'*`inc'); 

qui sum `ca' [aw=`fwt'], meanonly; 
local xi = `r(mean)';
tempvar vec_ag  theta v1 v2 sv1 sv2;
qui count;
            local fx=0;
            gen `v1'=`fwt'*`inc';
            gen `v2'=`fwt';
            gen `sv1'=sum(`v1');
            gen `sv2'=sum(`v2') ;
            qui replace `v1'=`sv1'[`r(N)']   in 1;
		qui replace `v2'=`sv2'[`r(N)']   in 1;

            qui replace `v1' = `sv1'[`r(N)']-`sv1'[_n-1] if _n >= 2;
qui replace `v2' = `sv2'[`r(N)']-`sv2'[_n-1] if _n >= 2;
            
           gen `theta'=`v1'-`v2'*`inc';
           qui replace `theta' = `theta'*(2.0/`sumat') in 1/l;
tempvar _cum;
qui gen double `_cum' = sum(`fwt'*`inc');
local fx = `fx' + `_cum'[_N];  
         
            local fx=`fx'/`sumat';
            gen `vec_ag' =  `hst'*((1.0)*`ca'+(`inc'-`fx')+`theta'-(1.0)*(`xi'));
/* the average income of the group, given to the other persons, is an estimate too: its influence on the concentration coefficient (DASP 3.10) */
if ("`hgroup'"~="") {;
tempvar rkm;
qui gen double `rkm' = `fw'*(2*`smwt'-`fwt')/`smwt'[_N];
qui sum `rkm';
local rk = `r(sum)';
qui sum `fw';
local rk = `rk'/`r(sum)'-1;
qui replace `vec_ag' = `vec_ag' - 2*`hs'*(`1'-`mug')*`rk';
};
 

cap drop `ca'; 
tempvar smw smwy l1smwy ca;
gen `smw'  =sum(`fwt');
gen `smwy' =sum(`1'*`fwt');
gen `l1smwy'=0;
local mu=`smwy'[_N]/`smw'[_N];

local suma=`smw'[_N];
qui count;
qui replace `l1smwy' = `smwy'[_n-1] if _n >= 2;
gen `ca'=`mu'+`1'*((1.0/`smw'[_N])*(2.0*`smw'-`fwt')-1.0) - (1.0/`smw'[_N])*(2.0*`l1smwy'+`fwt'*`1'); 
qui sum `ca' [aw=`fwt'], meanonly; 
local xi = `r(mean)';

tempvar vec_a vec_b  theta v1 v2 sv1 sv2;
qui count;
            local fx=0;
            gen `v1'=`fwt'*`1';
            gen `v2'=`fwt';
            gen `sv1'=sum(`v1');
            gen `sv2'=sum(`v2') ;
            qui replace `v1'=`sv1'[`r(N)']   in 1;
		qui replace `v2'=`sv2'[`r(N)']   in 1;

            qui replace `v1' = `sv1'[`r(N)']-`sv1'[_n-1] if _n >= 2;
qui replace `v2' = `sv2'[`r(N)']-`sv2'[_n-1] if _n >= 2;
           
            gen `theta'=`v1'-`v2'*`1';

           qui replace `theta' = `theta'*(2.0/`suma') in 1/l;
tempvar _cum;
qui gen double `_cum' = sum(`fwt'*`1');
local fx = `fx' + `_cum'[_N];            
            local fx=`fx'/`suma';
            gen `vec_a' = `hst'*((1.0)*`ca'+(`1'-`fx')+`theta'-(1.0)*(`xi'));




cap drop `num1' `num2' `num3' `num4' `num5';
tempvar num1 num2 num3 num4 num5;
qui gen  `num1'=0;
qui gen  `num2'=0;
qui gen  `num3'=0;
qui gen  `num4'=0;
qui gen  `num5'=0;

local al1=`al'-1;


if (`al' == 0)         {;
                        tempvar fww;
			      qui gen `fww' =`hs'*`hweight';
			      qui su `1' [aw=`fww'], detail;           
				local tmp = (`r(p75)'-`r(p25)')/1.34;                          
				local tmp = (`tmp'<`r(sd)')*`tmp'+(`tmp'>=`r(sd)')*`r(sd)' ;
                        qui count;   
                        if( "`hgroup'"~="") qui count if `hgroup'== `gnumber'; 
				local h   = 0.9*`tmp'*`r(N)'^(-1.0/5.0);  
				qui replace    `num1' = `hs' *exp(-0.5* ( ((`pl'-`1')/`h')^2  )  )/( `h'* sqrt(2*c(pi)));  
                        qui replace    `num3' = `hst'*(`pl'> `1') if (`pl'>`1');
				qui replace    `num4' = `hs'*(`1'-`pl');                     
                        qui replace    `num5' = `hs';  

qui svy: mean `vec_a' `vec_ag'  `num1' `num3' `num4' `num5' `hst';

cap drop matrix _aa;
matrix _aa=e(b);
global ws1=el(_aa,1,1);
global ws2=el(_aa,1,2);
global ws3=el(_aa,1,3);
global ws4=el(_aa,1,4);
global ws5=el(_aa,1,5);
global ws6=el(_aa,1,6);


local est=($ws1/$ws2)*($ws3/$ws4)*($ws5/$ws6); 

cap drop matrix mat;
matrix mat=e(V);
cap drop matrix gra;
matrix gra=
(
(1/$ws2)*($ws3/$ws4)*($ws5/$ws6)\
-($ws1/$ws2^2)*($ws3/$ws4)*($ws5/$ws6)\
($ws1/$ws2)*(1/$ws4)*($ws5/$ws6)\
-($ws1/$ws2)*($ws3/$ws4^2)*($ws5/$ws6)\
($ws1/$ws2)*($ws3/$ws4)*(1/$ws6)\
-($ws1/$ws2)*($ws3/$ws4)*($ws5/$ws6^2)\
0
);
/* ineq(group): 1% of increase of the Gini index of the group, for a group with the whole population (the same scale as efgtgr and efgtine) */
if ("`ineq'"=="group") {;
local wt=el(_aa,1,7);
local est=$ws3*$ws5*`wt'/($ws4*$ws6^2);
matrix gra=(0\ 0\ `est'/$ws3\ -`est'/$ws4\ $ws3*`wt'/($ws4*$ws6^2)\ -2*`est'/$ws6\ `est'/`wt');
};

cap matrix drop _zz;
matrix _zz=gra'*mat*gra;
local std= el(_zz,1,1)^0.5; 
   
                       };
if (`al' > 0)  {;


qui replace                    `num1' = `hs'*(1 - `1' / `pl' )^`al'          if (`pl'>`1');
if (`al1' == 0) qui replace    `num2' = `hs'*(`pl'> `1')                     if (`pl'>`1');
if (`al1' >  0) qui replace    `num2' = `hs'*(1 - `1' / `pl' )^`al1'         if (`pl'>`1');
                qui replace    `num3' = `hst'*(1 - `1' / `pl' )^`al'         if (`pl'>`1');	
		    qui replace    `num4' = `hs'*(`1'-`pl');                     
                qui replace    `num5' = `hs'*`pl';     


qui svy: mean `vec_a' `vec_ag'  `num1' `num2' `num3' `num4' `num5' `hst';

cap drop matrix _aa;
matrix _aa=e(b);
global ws1=el(_aa,1,1);
global ws2=el(_aa,1,2);
global ws3=el(_aa,1,3);
global ws4=el(_aa,1,4);
global ws5=el(_aa,1,5);
global ws6=el(_aa,1,6);
global ws7=el(_aa,1,7);

local est=`al'*($ws1/$ws2)*($ws3/$ws5+($ws4/$ws5)*($ws6/$ws7)); 

cap drop matrix mat;
matrix mat=e(V);
cap drop matrix gra;
matrix gra=
(
(1/$ws2)*($ws3/$ws5+($ws4/$ws5)*($ws6/$ws7))\
-($ws1/$ws2^2)*($ws3/$ws5+($ws4/$ws5)*($ws6/$ws7))\
($ws1/$ws2)*(1/$ws5)\
($ws1/$ws2)*((1/$ws5)*($ws6/$ws7))\
-($ws1/$ws2)*($ws3/$ws5^2+($ws4/$ws5^2)*($ws6/$ws7))\
($ws1/$ws2)*(($ws4/$ws5)*(1/$ws7))\
-($ws1/$ws2)*(($ws4/$ws5)*($ws6/$ws7^2))\
0
);
if ("`ineq'"=="group") {;
local wt=el(_aa,1,8);
local _k=`wt'*`pl'/($ws5*$ws7);
local _e=($ws3+$ws4*$ws6/$ws7)*`_k';
local est=`al'*`_e';
matrix gra=(0\ 0\ `_k'\ `_k'*$ws6/$ws7\ -`_e'/$ws5\ `_k'*$ws4/$ws7\ -`_k'*$ws4*$ws6/$ws7^2-`_e'/$ws7\ `_e'/`wt');
};

cap matrix drop _zz;
matrix _zz=gra'*mat*gra;
local std= `al'*el(_zz,1,1)^0.5; 
               
};





qui _dasp_df;
local fr=`r(N_units)'-`r(N_strata)';
local lvl=(100-`level')/100;
if ("`conf'"=="ts") local lvl=`lvl'/2;
local tt=invttail(`fr',`lvl');

return scalar est  = `est';
return scalar std  = `std';
return scalar lb   = `est' - `tt'*`std';
return scalar ub   = `est' + `tt'*`std';


end;

capture program drop efgtineq;
program define efgtineq, eclass;
version 9.2;
/* the estimates of the user (e()) are put aside: given back at the end, unless the command leaves its own; the tables drawn are kept for e() */
local _full0 `"`0'"';
tempname _ue;
_estimates hold `_ue', restore nullok;
global dasp_hold "`_ue'";
_dasp_tab keep;
syntax varlist(min=1)[, HSize(varname) HGroup(varname) 
ALpha(real 0) PLine(real 0) 
CONF(string)
LEVEL(real 95) DEC(int 6) INEQ(string)];
if ("`ineq'"=="") local ineq = "pop";
if (!inlist("`ineq'", "group", "pop")) {;
di as err "ineq(`ineq'): write pop (the Gini index of the population increases by 1%, and this increase comes from the group) or group (the Gini index of the group increases by 1%)";
exit 198;
};
_dasp_chkel, pline(`pline') alpha(`alpha');
/* the observations with a missing value are left out, with a warning; the command then runs on the others */
qui _dasp_left `varlist' `hsize' `hgroup', count;
if (r(N) > 0) {;
preserve;
_dasp_left `varlist' `hsize' `hgroup';
efgtineq `0';
capture _estimates drop `_ue';
exit;
};
if ("`hgroup'"!="") _dasp_hgnum `hgroup';



if ("`conf'"=="")          local conf="ts";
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
local ci=100-`level';
tempvar Variable Estimate STE LB UB PL;
qui gen `Variable'="";
qui gen double `Estimate'=0;
qui gen double `STE'=0;
qui gen double `LB'=0;
qui gen double `UB'=0;
qui gen `PL'=0;

tempvar _ths _fw;

local hweight=""; 
_dasp_wvar; 
local hweight=`"`e(wvar)'"';
cap ereturn clear; 
if (`"`hweight'"'=="") {;
tempvar hweight; qui gen `hweight'=1;
};

qui gen `_ths'=1;
if ( "`hsize'"!="") qui replace `_ths'=`hsize';
qui gen `_fw'=`_ths';
if (`"`hweight'"'~="") qui replace `_fw'=`_fw'*`hweight';




local ll=length("`1': `grlab`1''");
local component = "Variable";
forvalues k = 1/$indica {;
if ("`hgroup'"=="") {;
qui replace `Variable' = "``k''" in `k';
efgtineq2 ``k'' ,  hweight(`hweight')  hsize(`_ths') pl(`pline') al(`alpha')  conf(`conf') level(`level');
qui replace `Estimate' = `r(est)' in `k';
qui replace `STE'      = `r(std)' in `k';
qui replace `LB'       = `r(lb)'  in `k';
qui replace `UB'       = `r(ub)'  in `k';

if ("`conf'"=="lb")   qui replace `UB'       =.  in `k';
if ("`conf'"=="ub")   qui replace `LB'       =.  in `k';

};

if ("`hgroup'"!="") {;
local kk = gn1[`k'];

if ( "`grlab`kk''" == "") local grlab`kk' = "Group_`kk'";
qui replace `Variable' = "`kk': `grlab`kk''" in `k';

efgtineq2 `1' ,   hweight(`hweight') hsize(`_ths') pl(`pline') al(`alpha')   conf(`conf') 
level(`level') hgroup(`hgroup') gnumber(`kk') ineq(`ineq');

qui replace `Estimate' = `r(est)' in `k';
qui replace `STE'      = `r(std)' in `k';
qui replace `LB'       = `r(lb)'  in `k';
qui replace `UB'       = `r(ub)'  in `k';
if ("`conf'"=="lb")   qui replace `UB'       =.  in `k';
if ("`conf'"=="ub")   qui replace `LB'       =.  in `k';

local ll=max(`ll',length("`kk': `grlab`k''"));
local component = "Group";

};

};

local ll=`ll'+6;
set more off;
set trace off;
set tracedepth 2;

if ("`hgroup'"!="") {;
efgtineq2 `1' , hweight(`hweight')  hsize(`_ths') pl(`pline') al(`alpha')  conf(`conf')
 level(`level');
local kk =$indica + 1;
qui replace `Variable' = "Population" in `kk';
qui replace `Estimate' = `r(est)' in `kk';
qui replace `STE'      = `r(std)' in `kk';
qui replace `LB'       = `r(lb)'  in `kk';
qui replace `UB'       = `r(ub)'  in `kk';
if ("`conf'"=="lb")   qui replace `UB'       =.  in `kk';
if ("`conf'"=="ub")   qui replace `LB'       =.  in `kk';
};

local 1kk = $indica;
if ("`hgroup'"!="") local  1kk=`kk'-1;
tempname table;
	_dasp_tab new, col(5) group(`hgroup') level(`level');
	_dasp_tab width  `ll'|16 16 16 16  ;
	_dasp_tab strcolor . . yellow . .  ;
	_dasp_tab numcolor yellow yellow . yellow yellow  ;
	_dasp_tab numfmt %16.0g  %16.`dec'f  %16.`dec'f %16.`dec'f %16.`dec'f;
	                      di _n as result "{col 5}Elasticity of total poverty with respect to inequality.";
       if ("`hsize'"!="")   di as text     "{col 5}Household size  :  `hsize'";
       if ("`hweight'"!="") di as text     "{col 5}Sampling weight :  `hweight'";
       if ("`hgroup'"!="")  di as text     "{col 5}Group variable  :  `hgroup'";
       
        di  as text "{col 5}Parameter alpha : "  %5.2f `alpha'       ;
        di  as text "{col 5}Poverty line    : "  %12.2f `pline'       ;
      _dasp_tab sep, top;
	_dasp_tab titles "`component'  " "Estimate" "STE "	"  LB  " "  UB  "  ;
	
	_dasp_tab sep, mid;
	local nalt = "ddd";
	forvalues i=1/`1kk'{;
           		_dasp_tab row `Variable'[`i'] `Estimate'[`i'] `STE'[`i'] `LB'[`i'] `UB'[`i'] ; 
	};
 if ("`hgroup'"=="")  _dasp_tab sep,bot;
if ("`hgroup'"!="") {;
  _dasp_tab sep, mid;
  _dasp_tab numcolor white green   green  green green  ;
  _dasp_tab row `Variable'[`kk'] `Estimate'[`kk']  `STE'[`kk'] `LB'[`kk'] `UB'[`kk'] ;
  _dasp_tab sep,bot;
};


if ("`hgroup'"!="" & "`ineq'"=="pop") {;
di as text "{col 5}The Gini index of the population increases by 1%, and all this increase comes from one group:";
di as text "{col 5}the estimate is the change of total poverty, in %.";
};
if ("`hgroup'"!="" & "`ineq'"=="group") {;
di as text "{col 5}The Gini index increases by 1% in one group only:";
di as text "{col 5}the change of total poverty, in %, is the population share of the group x its estimate.";
};
cap ereturn clear;
local est="(";
local std="(";
forvalues i=1/$indica{;
local tem1=`Estimate'[`i'];
local tem2=`STE'[`i'];
 if (`i'!=$indica) local est = "`est'"+ "`tem1'\";
 if (`i'==$indica) local est = "`est'"+ "`tem1')";
 if (`i'!=$indica) local std = "`std'"+ "`tem2'\";
 if (`i'==$indica) local std = "`std'"+ "`tem2')";
};
tempname ES ST;
matrix define `ES'=`est';
matrix define `ST'=`std';
ereturn matrix est = `ES';
ereturn matrix std = `ST';

restore;
/* the estimates of the tables, in e() */
_dasp_epost efgtineq, tables title(`"The elasticity of poverty with respect to inequality"') cmdline(`"efgtineq `_full0'"');
end;



