/*************************************************************************/
/* DASP  : Distributive Analysis Stata Package  (version 2.3)            */
/*************************************************************************/
/* Conceived and programmed by Dr. Araar Abdelkrim  (2006-2012)          */
/* Universite Laval, Quebec, Canada                                      */
/* email : aabd@ecn.ulaval.ca                                            */
/* Phone : 1 418 656 7507                                                */
/*************************************************************************/

#delim ;

cap program drop opthn;                    
program define opthn, rclass ;
version 9.2;
preserve ;            
args fw x ;                       
qui su `x' [aw=`fw'], detail ;           
local tmp = (`r(p75)'-`r(p25)')/1.34 ;                          
local tmp = (`tmp'<`r(sd)')*`tmp'+(`tmp'>=`r(sd)')*`r(sd)' ;    
local h   = 0.9*`tmp'*_N^(-1.0/5.0)  ;                          
return scalar h =  `h' ;
restore; 
end;

cap program drop opth  ;                  
program define opth, rclass ; 
version 9.2;
args w y m alpha ;                    
qui su `y' [aw=`w'], detail   ; 
 if (`r(skewness)'>6) local m = 2  ;
local h  = 0 ;
      if (`m'==1)  local h = 4.7*_N^-0.5*`r(sd)'*`alpha'^(0.1) ; // eq 25
else if  (`m'==2) {;
local inter=(`r(p75)'-`r(p25)');
tempvar ly;
gen `ly'=ln(`y');
qui sum `ly' [aw=`w'];
local ls=`r(sd)';
local h = _N^-0.5 * `inter' * (3.76 + 14.7 *`ls')/((1+1.09*0.0001*`ls')^(7268+15323*`alpha'));
}; // is equal to26                
return scalar h = `h';
end;

cap program drop fkerv;
program define fkerv, rclass;
args w y h alpha dname;
cap drop _fker;
qui gen double _fker = 1;
if (`alpha'>0) {;
_dasp_kern;
mata: _dk_fker("`y'", "`w'", `h', `alpha', "_fker");
};
end;



cap program drop polas;  
version 9.2;                 
program define polas, rclass;              
syntax varlist (min=1 max=1) [, RANK(varname) HSize(varname) HWeight(varname) HGroup(varname) GNumber(int 1)  ALpha(string) FAst(int 0) OPtion(int 1) ];
preserve;
tokenize `varlist';
if ("`rank'"=="")        sort `1', stable;
if ("`rank'"~="")        sort `rank', stable;

qui drop if `1'>=.;
if ("`hsize'"!="")   qui drop if `hsize'>=.;
if ("`hweight'"!="") qui drop if `hweight'>=.;
tempvar  hs hw fw ;
gen `hw'=1;
gen `hs'=1;

if ("`hsize'"!="")     qui replace `hs' = `hsize';
if ("`hgroup'" != "")  qui gen _in = (`hgroup' == `gnumber');

tempvar  fwo;
qui gen `fwo' = `hs';
if ("`hweight'"!="")   qui replace `fwo'=`hs'*`hweight';
qui sum `fwo', meanonly;
local pop=`r(mean)';

if ("`hgroup'" != "")  qui replace `hs' = `hs' * _in;
if ("`hweight'"!="")   qui replace `hw'=`hweight';
gen `fw'=`hs'*`hw';

qui sum `fw', meanonly;
local popg=`r(mean)';


tempvar smw smwy l1smwy a ca ;

gen `smw'  =sum(`fw');
gen `smwy' =sum(`1'*`fw');
gen `l1smwy'=0;

local mu=`smwy'[_N]/`smw'[_N];
local suma=`smw'[_N];
qui count;
qui replace `l1smwy' = `smwy'[_n-1] if _n >= 2;
gen `a'=`mu'+`1'*((1.0/`smw'[_N])*(2.0*`smw'-`fw')-1.0) - (1.0/`smw'[_N])*(2.0*`l1smwy'+`fw'*`1') ;
if ("`rank'"!="" & "$DASP_ETHIC"=="balanced") qui by `rank': replace `a' = `mu'+`1'*((`smw'[1]-`fw'[1]+`smw'[_N])/`suma'-1.0) - (`l1smwy'[1]+`smwy'[_N])/`suma' if _N>1;

tempvar ca;
gen `ca' =   _fker*`a';  
qui sum `ca' [aw=`fw'], meanonly; 

if ("`rank'"=="") {;
local der=r(mean)/(2.0*`mu'^(1.0-`alpha'));
return scalar der   = `der';
return scalar mu    = `mu';
};

if ("`rank'"~="") {;
local der=r(mean)/(2.0*`mu'^(1.0-`alpha'))*($mu/`mu')^(`alpha');
return scalar der   = `der';
return scalar mu    = `mu';
return scalar incs    = `mu'/$mu;

local absc = (`mu'/$mu)*`der';
return scalar absc    = `absc';
return scalar relc    = `absc'/$der;

};
restore;
end;



capture program drop dpolas;
program define dpolas, eclass;
version 9.2;
/* the estimates of the user (e()) are put aside: given back at the end, unless the command leaves its own; the tables drawn are kept for e() */
local _full0 `"`0'"';
tempname _ue;
_estimates hold `_ue', restore nullok;
global dasp_hold "`_ue'";
_dasp_tab keep;
syntax varlist(min=1)[, ETHIC(string) HSize(varname)  HGroup(varname)    DEC(int 6)  ALpha(real 0.5) OPtion(int 1) FAst(int 0) DGRA(int 0) SGRA(string) EGRA(string) GVAL(string) * ];/* options of earlier versions that did nothing: refused */
foreach _o in appr dste {;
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
dpolas `0';
capture _estimates drop `_ue';
exit;
};
_dasp_ethic "`ethic'" `0';
if ("`hgroup'"!="") _dasp_hgnum `hgroup';
preserve;
local ll=0;
qui svyset ;
if ( "`r(settings)'"==", clear") qui svyset _n, vce(linearized);
if ("`appr'"=="") local appr="rao";
local hweight=""; 
_dasp_wvar; 
local hweight=`"`e(wvar)'"';
cap ereturn clear; 



tokenize  `varlist';
_nargs    `varlist';




tempvar Variable Variable2 INCS  CONC  ABSC  RELC GIC GIK;
qui gen `Variable'="";
qui gen `Variable2'="";
qui gen `INCS'=0;
qui gen `CONC'=0;
qui gen `ABSC'=0;
qui gen `RELC'=0;

qui gen `GIC'=0;
qui gen `GIK'=0;

tempvar MINS  VAEF  COEF ;
qui gen `MINS'=0;
qui gen `VAEF'=0;
qui gen `COEF'=0;

qui count;
local minobs=$indica+2;
if (`r(N)'<`minobs') qui set obs `minobs'; 

tempvar totinc totince;
qui gen `totinc'=0;
qui gen `totince'=0;
forvalues k = 1/$indica {;
qui replace `totinc' = `totinc' + ``k'';
};


tempvar _ths;
qui gen `_ths'=1;
if ( "`hsize'"!="") qui replace `_ths'=`hsize';

tempvar ww;
qui gen `ww' = `_ths';
if ("`hweight'"~="") qui replace `ww' = `_ths'*`hweight';
qui sum `totinc' [aw=`ww'], meanonly;
local mu = `r(mean)';


opth `ww' `totinc' `option' `alpha';
local h = `r(h)';
fkerv `ww' `totinc' `h' `alpha' population ;
gen __fker=_fker;


global der=1;
polas `totinc',  hw(`hweight') hs(`hsize') alpha(`alpha') fast(`fast') option(`option');

local tder  =  `r(der)';
global der  =  `r(der)';
global mu    =  `r(mu)';


local k1=$indica+1;



local ll=length("`1': `grlab`1''");
local component = "Variable";

qui count;
local mobs = 2*$indica+2;
if (`r(N)'< `mobs' ) qui set obs `mobs';
local check = 0;
if ("`appr'"=="rao" | "`appr'"=="lay") {;

forvalues k = 1/$indica {;
qui replace `Variable' = "`k': ``k''" in `k';
polas ``k'' , hweight(`hweight') rank(`totinc') hsize(`_ths') alpha(`alpha') fast(`fast') option(`option');
qui replace `INCS'         = `r(incs)'    in `k';
qui replace `CONC'         = `r(der)'     in `k';
qui replace `ABSC'         = `r(absc)'    in `k';
qui replace `RELC'         = `r(relc)'    in `k';
};
};
local ll=`ll'+10;




	tempname table;
	_dasp_tab new, col(5) group(`hgroup') level(`level');
	_dasp_tab width |`ll'|16 16 16 16 |;
	_dasp_tab strcolor . . . yellow .  ;
	_dasp_tab numcolor yellow yellow yellow . yellow ;
	_dasp_tab numfmt %16.0g  %16.`dec'f  %16.`dec'f %16.`dec'f %16.`dec'f ;
	di _n as text "{col 4} Decomposition of the DER Index of polarization by Income Sources: Araar's (2008) Approach.";
       if ("`hsize'"!="")   di as text     "{col 5}Household size  :  `hsize'";
       if ("`hweight'"!="") di as text     "{col 5}Sampling weight :  `hweight'";
	_dasp_tab sep, top;
	_dasp_tab titles "Sources  "  "Income   "   "Concentration"  "  Absolute  " "  Relative  " ;
	_dasp_tab titles "         "  " Share   "   " Index       "  "Contribution" "Contribution" ;
	_dasp_tab sep, mid;
	local nalt = "ddd";
	forvalues i=1/$indica{;
        

		     _dasp_tab row `Variable'[`i'] `INCS'[`i']  `CONC'[`i'] `ABSC'[`i'] `RELC'[`i'];	        
              };
                     
  _dasp_tab sep, mid;
_dasp_tab numcolor white yellow yellow  yellow yellow  ;
_dasp_tab row  "Total " 1.0   "---" $der   1.0;
	_dasp_tab sep,bot;
if (`_gask') _dasp_gpart, type(`_gtype') gval(`gval') n($indica) rel(`RELC') names(`Variable') share(`INCS') sname("Share of the income") iname("DER index") value("`=strtrim(string($der, "%6.3f"))'") sgra(`sgra') egra(`egra') gopts(`options');
cap ereturn clear;
restore;
/* the estimates of the tables, in e() */
_dasp_epost dpolas, tables title(`"dpolas"') cmdline(`"dpolas `_full0'"');
end;




