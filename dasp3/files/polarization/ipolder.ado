/*************************************************************************/
/* DASP  : Distributive Analysis Stata Package  (version 2.3)            */
/*************************************************************************/
/* Conceived and programmed by Dr. Araar Abdelkrim   (2006-2012)          */
/* Universite Laval, Quebec, Canada                                      */
/* email : aabd@ecn.ulaval.ca                                            */
/* Phone : 1 418 656 7507                                                */
/*************************************************************************/
/* module  : ipolder                                                      */
/*************************************************************************/




#delim cr;

cap program drop opth                    
program define opth, rclass 
version 9.2
preserve             
args fw x 
qui count if `fw' != 0
local NN = `r(N)'                         
qui su `x' [aw=`fw'], detail            
local tmp = (`r(p75)'-`r(p25)')/1.34                           
local tmp = (`tmp'<`r(sd)')*`tmp'+(`tmp'>=`r(sd)')*`r(sd)'  
 
local h   = 0.9*`tmp'*`NN'^(-1.0/5.0)                            
return scalar h =  `h' 
restore 
end

cap program drop oph                    
program define oph, rclass  
version 9.2
args w y m alpha  
qui count if `w' != 0
local NN = `r(N)'                    
qui su `y' [aw=`w'], detail    
 if (`r(skewness)'>6) local m = 2  
local h  = 0 



      if (`m'==1)  local h = 4.7*`NN'^-0.5*`r(sd)'*`alpha'^(0.1) // is equal to25
else if  (`m'==2) {
local inter=(`r(p75)'-`r(p25)')
tempvar ly
qui gen `ly'=ln(`y')
qui sum `ly' [aw=`w']
local ls=`r(sd)'
local h = `NN'^-0.5 * `inter' * (3.76 + 14.7 *`ls')/((1+1.09*0.0001*`ls')^(7268+15323*`alpha'))
} // is equal to26                 
return scalar h = `h'
end


cap program drop fkerv
program define fkerv, rclass
args w y h alpha dname
cap drop _fker
qui gen double _fker = 1
if (`alpha'>0) {
_dasp_kern
mata: _dk_fker("`y'", "`w'", `h', `alpha', "_fker")
}
end




#delim ;
cap program drop ipolder2;  
program define ipolder2, rclass ;    
version 9.2;         
syntax varlist (min=1 max=1) [, HSize(varname) HWeight(varname) 
HGroup(varname) ALpha(real 0.5) FAST(int 0) 
GNumber(int -1) dname(string) CI(real 5)  CONF(string) LEVEL(real 95) BAND(string)];
preserve;
local ci=100-`level';
tokenize `varlist';
sort `1', stable;

                     qui drop if `1'>=. ;
if ("`hsize'"!="")   qui drop if `hsize'>=.;
if ("`hweight'"!="") qui drop if `hweight'>=.;
tempvar  hs sw fw ;
gen `sw'=1;
gen `hs'=1;

if ("`hsize'"!="")     qui replace `hs' = `hsize';
tempvar _in;
if ("`hgroup'" != "")  qui gen    `_in' = (`hgroup' == `gnumber');
if ("`hgroup'" != "")  qui replace `hs' = `hs' * `_in';
if ("`hweight'"!="")   qui replace `sw'=`hweight';

gen `fw'=`hs'*`sw';
qui sum `1' [aw=`fw'];
qui replace `1' = `1'/`r(mean)';
tempvar smw smwy l1smwy aa ca;
gen `smw'  =sum(`fw');
gen `smwy' =sum(`1'*`fw');
gen `l1smwy'=0;
local mu=`smwy'[_N]/`smw'[_N];
local suma=`smw'[_N];
qui count;
qui replace `l1smwy' = `smwy'[_n-1] if _n >= 2;

qui gen `aa'=`mu'+`1'*((1.0/`smw'[_N])*(2.0*`smw'-`fw')-1.0) - (1.0/`smw'[_N])*(2.0*`l1smwy'+`fw'*`1'); 


oph `fw' `1' 1 `alpha';
local h = `r(h)';


if ("`band'"!="")  local h = `band';


fkerv `fw' `1' `h' `alpha' "`dname'";
gen `ca' = _fker*`aa';  


 qui sum `aa' [aw=`fw'], meanonly;  
 local alien=`r(mean)'/(2.0*`mu');

 qui sum _fker [aw=`fw'], meanonly;  
 local ident=`r(mean)';
 
 qui sum `ca' [aw=`fw'], meanonly; 
local polder=`r(mean)'/(2.0*`mu'^(1.0-`alpha'));

local rho = `polder'/(`alien'*`ident')-1;
local tempo = r(mean);


tempvar vec_a vec_b vec_c theta v1 v2 sv1 sv2;
qui count;

            local mfx=0;
            local fx=0;
           
            gen `v1'=`fw'*_fker*`1';
            gen `v2'=`fw'*_fker;
            gen `sv1'=sum(`v1');
            gen `sv2'=sum(`v2') ;
            qui replace `v1'=`sv1'[`r(N)']   in 1;
		qui replace `v2'=`sv2'[`r(N)']   in 1;
            qui replace `v1' = `sv1'[`r(N)']-`sv1'[_n-1] if _n >= 2;
qui replace `v2' = `sv2'[`r(N)']-`sv2'[_n-1] if _n >= 2; 
           
                gen `theta'=`v1'-`v2'*`1';
                qui replace `theta' = `theta'*(2.0/`suma') in 1/l;
tempvar _cum;
qui gen double `_cum' = sum(`fw'*_fker);
local mfx = `mfx' + `_cum'[_N];
tempvar _cum;
qui gen double `_cum' = sum(`fw'*`1'*_fker);
local fx = `fx' + `_cum'[_N];

            
            local mfx=`mfx'/`suma';
            local fx=`fx'/`suma';   
            gen `vec_a'= `hs'*((1.0+`alpha')*`ca'+(`1'*`mfx'-`fx')+`theta'-(1.0+`alpha')*(`tempo'));
            gen `vec_b'= `hs'*`1'   ;                                                                    
            gen `vec_c'= `hs' ;  
               



local est = `polder';

qui svy:mean `vec_a' `vec_b' `vec_c';
matrix res=e(b);
local s1=el(res,1,1);
local s2=el(res,1,2);
local s3=el(res,1,3);

local v1=1/(`s2'^(1.0-`alpha')*`s3'^`alpha');
local v2=`s1'*(`alpha'-1.0)/(`s2'^(2.0-`alpha')*(`s3'^`alpha') );
local v3=-(`alpha')*`s1'/(`s2'^(1.0-`alpha')*`s3'^(`alpha'+1.0));

matrix grad = (`v1',`v2',`v3');
matrix vv=grad*e(V)*grad';


local std= el(vv,1,1)^0.5/2.0 ;


qui _dasp_df;
local fr=`r(N_units)'-`r(N_strata)';
local lvl=(100-`level')/100;
if ("`conf'"=="ts") local lvl=`lvl'/2;
local tt=invttail(`fr',`lvl');


return scalar est  = `est';
return scalar std  = `std';
return scalar lb   = `est' - `tt'*`std';
return scalar ub   = `est' + `tt'*`std';


return scalar alien  = `alien';
return scalar ident  = `ident';
return scalar rho    = `rho';

end;     







capture program drop ipolder;
program define ipolder, eclass;
version 9.2;
syntax varlist(min=1)[, 
HSize(varname)  HGroup(varname)
ALpha(real 0.5) FAST(int 0)
CONF(string) LEVEL(real 95) DEC(int 6)
BAND(string) *

];


if ("`conf'"=="")          local conf="ts";
local ll=0;

qui svyset ;
if ( "`r(settings)'"==", clear") qui svyset _n, vce(linearized);


local hweight=""; 
_dasp_wvar; 
local hweight=`"`e(wvar)'"';
cap ereturn clear; 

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

tempvar Variable Estimate STE LB UB;
qui gen `Variable'="";
qui gen double `Estimate'=0;
qui gen double `STE'=0;
qui gen double `LB'=0;
qui gen double `UB'=0;

tempvar alienat identi correl;

qui gen `alienat'=0;
qui gen `identi'=0;
qui gen `correl'=0;



tempvar _ths;

qui gen `_ths'=1;
if ( "`hsize'"!="") qui replace `_ths'=`hsize';



local ll=length("`1': `grlab`1''");
local component = "Variable";
forvalues k = 1/$indica {;
if ("`hgroup'"=="") {;


qui replace `Variable' = "`k': ``k''" in `k';

ipolder2 ``k'' , hweight(`hweight') hsize(`_ths') fast(`fast') alpha(`alpha')   conf(`conf') level(`level') dname("``k''") band(`band');

qui replace `Estimate' = `r(est)' in `k';
qui replace `STE'      = `r(std)' in `k';
qui replace `LB'       = `r(lb)'  in `k';
qui replace `UB'       = `r(ub)'  in `k';

qui replace `alienat'      = `r(alien)'  in `k';
qui replace `identi'       = `r(ident)'  in `k';
qui replace `correl'       = `r(rho)'    in `k';

if ("`conf'"=="lb")   qui replace `UB'       =.  in `k';
if ("`conf'"=="ub")   qui replace `LB'       =.  in `k';




};



if ("`hgroup'"!="") {;
local kk = gn1[`k'];
local label`k'  : label (`hgroup') `kk';
if "`label`k''"=="" local label`k'="Group: `kk'";
qui replace `Variable' = "`k': `label`k''" in `k';

ipolder2 `1' ,  hweight(`hweight')   hsize(`_ths')  fast(`fast') alpha(`alpha')  conf(`conf')   dname("`label`k''")
level(`level') hgroup(`hgroup') gnumber(`kk') band(`band');
qui replace `Estimate' = `r(est)' in `k';
qui replace `STE'      = `r(std)' in `k';
qui replace `LB'       = `r(lb)'  in `k';
qui replace `UB'       = `r(ub)'  in `k';

qui replace `alienat'      = `r(alien)'  in `k';
qui replace `identi'       = `r(ident)'  in `k';
qui replace `correl'       = `r(rho)'    in `k';


if ("`conf'"=="lb")   qui replace `UB'       =.  in `k';
if ("`conf'"=="ub")   qui replace `LB'       =.  in `k';

local ll=max(`ll',length("`kk': `grlab`k''"));
local component = "Group";



};

};

local ll=`ll'+10;


if ("`hgroup'"!="") {;
local kk =$indica + 1;
qui count;
if (`r(N)'<`kk') qui set obs `kk';
ipolder2 `1' ,   hweight(`hweight') hsize(`_ths') fast(`fast') alpha(`alpha')    conf(`conf') level(`level') dname("`1'") band(`band');
qui replace `Variable' = "Population" in `kk';
qui replace `Estimate' = `r(est)' in `kk';
qui replace `STE'      = `r(std)' in `kk';
qui replace `LB'       = `r(lb)'  in `kk';
qui replace `UB'       = `r(ub)'  in `kk';

qui replace `alienat'      = `r(alien)'  in `kk';
qui replace `identi'       = `r(ident)'  in `kk';
qui replace `correl'       = `r(rho)'    in `kk';

if ("`conf'"=="lb")   qui replace `UB'       =.  in `kk';
if ("`conf'"=="ub")   qui replace `LB'       =.  in `kk';
};

local 1kk = $indica;
local index = "Duclos, Esteban and Ray (2004) polarization index";


if ("`hgroup'"!="") local  1kk=`kk'-1;

tempname table;
	_dasp_tab new, col(5) group(`hgroup') level(`level');
	_dasp_tab width  `ll'|16 16 16 16 ;
	_dasp_tab strcolor . . yellow . . ;
	_dasp_tab numcolor yellow yellow . yellow yellow ;
	_dasp_tab numfmt %16.0g  %16.`dec'f  %16.`dec'f %16.`dec'f %16.`dec'f ;
	                      di _n as text in white "{col 5}Index            :  `index'";
                            di as text     "{col 5}Parameter alpha  :  `alpha'";
       if ("`hsize'"!="")   di as text     "{col 5}Household size   :  `hsize'";
       if ("`hweight'"!="") di as text     "{col 5}Sampling weight  :  `hweight'";
       if ("`hgroup'"!="")  di as text     "{col 5}Group variable   :  `hgroup'";

       
      _dasp_tab sep, top;
	_dasp_tab titles "`component'  " "Estimate" "STE "	"  LB  " "  UB  ";
	
	_dasp_tab sep, mid;
	local nalt = "ddd";
	forvalues i=1/`1kk'{;
           		_dasp_tab row `Variable'[`i'] `Estimate'[`i'] `STE'[`i'] `LB'[`i'] `UB'[`i']; 
	};
 if ("`hgroup'"=="")  _dasp_tab sep,bot;
if ("`hgroup'"!="") {;
  _dasp_tab sep, mid;
  _dasp_tab numcolor white green   green  green green ;
  _dasp_tab row `Variable'[`kk'] `Estimate'[`kk']  `STE'[`kk'] `LB'[`kk'] `UB'[`kk'];
  _dasp_tab sep,bot;
};



tempname table;
	_dasp_tab new, col(4) group(`hgroup') level(`level');
	_dasp_tab width  `ll'|16 16 16  ;
	_dasp_tab strcolor . . yellow .  ;
	_dasp_tab numcolor yellow yellow . yellow  ;
	_dasp_tab numfmt %16.0g  %16.`dec'f  %16.`dec'f %16.`dec'f ;
	                      di _n as text in white "{col 5}Main polarization components";  
      _dasp_tab sep, top;
	_dasp_tab titles "`component'  " "Alienation   " "    Identification "	   "Correlation ";
	
	_dasp_tab sep, mid;
	local nalt = "ddd";
	forvalues i=1/`1kk'{;
           		_dasp_tab row `Variable'[`i'] `alienat'[`i'] `identi'[`i'] `correl'[`i']; 
	};
 if ("`hgroup'"=="")  _dasp_tab sep,bot;
if ("`hgroup'"!="") {;
  _dasp_tab sep, mid;
  _dasp_tab numcolor white green   green  green  ;
  _dasp_tab row `Variable'[`kk'] `alienat'[`kk'] `identi'[`kk'] `correl'[`kk'];
  _dasp_tab sep,bot;
};

if (`"$dasp_gind"' != "") {;
local _gp 0; if ("`hgroup'"!="") local _gp `kk';
_dasp_gindv `Variable' `Estimate' `STE' `LB' `UB', n(`1kk') pop(`_gp') gvar(`hgroup') iname("DER polarization index (alpha = `alpha')") fac(1) level(`level') conf(`conf') positive;
};
cap ereturn clear;
local kk =$indica + 1;
qui keep in 1/`kk';
tempname ES ST;
mkmat `Estimate', matrix(`ES');
ereturn matrix est = `ES';
mkmat `STE', matrix(`ST');
ereturn matrix std = `ST';
restore;
end;



