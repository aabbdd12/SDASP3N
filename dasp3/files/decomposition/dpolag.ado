/*************************************************************/
/* program to decompose the DER index by population groups   */
/* by groups                                   			 */
/* By: Araar Abdelkrim:  02_10_2007           	             */
/* First version                              	             */
/*************************************************************/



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

cap program drop opth ;                  
program define opth, rclass ; 
version 9.2;
args w y m alpha ;                    
qui count if `w' != 0 & `w' < .;
local NN = r(N);
qui su `y' [aw=`w'], detail   ; 
 if (`r(skewness)'>6) local m = 2  ;
local h  = 0 ;
      if (`m'==1)  local h = 4.7*`NN'^-0.5*`r(sd)'*`alpha'^(0.1) ; // is equal to25
else if  (`m'==2) {;
local inter=(`r(p75)'-`r(p25)');
tempvar ly;
gen `ly'=ln(`y');
qui sum `ly' [aw=`w'];
local ls=`r(sd)';
local h = `NN'^-0.5 * `inter' * (3.76 + 14.7 *`ls')/((1+1.09*0.0001*`ls')^(7268+15323*`alpha'));
};  // is equal to26               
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



/***************************************/
/* DER Index (Version 1.0)             */
/***************************************/

cap program drop pola ; 
version 9.2 ;             
program define pola, rclass ;             
syntax varlist (min=1 max=1) [, HSize(varname) HWeight(varname) HGroup(varname) GNumber(int 1)  ALpha(real 0.5) FAst(int 0) OPtion(int 1) dname(string) ];
preserve;
tokenize `varlist';
sort `1', stable;

qui drop if `1'>=.;
if ("`hsize'"!="")   qui drop if `hsize'>=.;
if ("`hweight'"!="") qui drop if `hweight'>=.;
tempvar  hs hw fw ;
gen `hw'=1;
gen `hs'=1;
qui gen _in=1;

if ("`hsize'"  != "")     qui replace `hs' = `hsize';
if ("`hgroup'" != "")     qui replace _in = _in*(`hgroup' == `gnumber');

tempvar  fwo;
qui gen `fwo' = `hs';
if ("`hweight'"!="")   qui replace `fwo'=`hs'*`hweight';
qui sum `fwo', meanonly;
local pop=`r(mean)';

if ("`hgroup'" != "")   qui replace `hs' = `hs' * _in;
if ("`hweight'"!= "")   qui replace `hw' = `hweight';
gen `fw'=`hs'*`hw';

qui sum `fw', meanonly;
local popg=`r(mean)';

tempvar smw smwy l1smwy a ca ca0;

gen `smw'  =sum(`fw');
gen `smwy' =sum(`1'*`fw');
gen `l1smwy'=0;

local mu=`smwy'[_N]/`smw'[_N];
local suma=`smw'[_N];
qui count;
qui replace `l1smwy' = `smwy'[_n-1] if _n >= 2;
gen `a'=`mu'+`1'*((1.0/`smw'[_N])*(2.0*`smw'-`fw')-1.0) - (1.0/`smw'[_N])*(2.0*`l1smwy'+`fw'*`1') ;
#delim ;
opth `fw' `1' `option' `alpha';
local h = `r(h)';

if ("`dname'" ~= "population" )  fkerv `fw' `1' `h' `alpha' "`dname'";

if ( "`dname'" == "population" ) {;
cap drop _fker; gen _fker=__fker;
};

gen `ca0' = __fker*`a';
gen `ca' =   _fker*`a'; 

qui sum `ca0' [aw=`fwo'], meanonly;  
local tder=r(mean)/(2.0*`mu'^(1.0-`alpha'));
return scalar tder = `tder';


qui sum `ca' [aw=`fw'], meanonly; 
local der=r(mean)/(2.0*`mu'^(1.0-`alpha'));
return scalar der = `der';
local m1 = r(mean);
qui sum `ca0' [aw=`fw'], meanonly; 
local m2 = r(mean);
return scalar mu    = `mu';
return scalar spop  = `popg'/`pop';

return scalar rg  = `m2'/`m1';

qui sum __fker [aw=`fw'], meanonly;
local s1= `r(sum)';
qui sum __fker [aw=`fwo'], meanonly;
local s2= `r(sum)';
return scalar vg = `s1'/`s2';

restore;
end;


cap program drop poldep;
program define poldep, rclass sortpreserve;
syntax varlist(min=1 max=1) [, HWeight(varname) HSize(varname) HGroup(varname) NGroup(string) RAnk(varname) alpha(real 0.5)];
version 8.0;
tokenize `varlist';
set more off;
tempvar fw;
qui gen `fw'=1;
if ("`hsize'"  ~="")    qui replace `fw'=`fw'*`hsize';
if ("`hweight'"~="")   qui  replace `fw'=`fw'*`hweight';
if ("`hgroup'"~="")    qui  replace `fw'=`fw'*(`hgroup'==`ngroup');


qui sum `1' [aw=`fw']; 
local mu = `r(mean)';
sort `1', stable;
cap drop _ww;
cap drop _wy;
cap drop _dp;
cap drop _sp;

cap drop _dp2;
cap drop _sp2;

qui gen _ww = sum(`fw');
qui gen _wy = sum(`fw'*`1');
local suma = _wy[_N];
local sumw = _ww[_N] ; 
local norm=1;

gen _dp=(_wy[_N]-_wy[_n]-(_ww[_N]-_ww[_n])*`1'[_n])/(`sumw');
gen _sp=(`1'[_n]*_ww[_n]-_wy[_n])/(`sumw');


if (`alpha'>0){;
qui replace _dp=_dp*__fker;
qui replace _sp=_sp*__fker;
};
qui sum _dp  [aw=`fw'];
local D=`r(mean)';
qui sum _sp [aw=`fw'];
local S=`r(mean)';

local der=(`D'+`S')/(2*`mu'^(1-`alpha'));

cap drop _ww;
cap drop _wy;

return scalar cd = (`D')/(2*`mu'^(1-`alpha'));
return scalar cs = (`S')/(2*`mu'^(1-`alpha'));
end;





cap program drop dpolag;
program define dpolag, rclass sortpreserve;
/* the estimates of the user (e()) are put aside: given back at the end, unless the command leaves its own; the tables drawn are kept for e() */
local _full0 `"`0'"';
tempname _ue;
_estimates hold `_ue', restore nullok;
global dasp_hold "`_ue'";
_dasp_tab keep;

syntax varlist (min=1 max=1) [, HGroup(varname) HSize(varname) ALpha(real 0.5) DEC(int 3) OPtion(int 1) DGRA(int 0) SGRA(string) EGRA(string) GVAL(string) *];/* options of earlier versions that did nothing: refused */
foreach _o in fast {;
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
dpolag `0';
capture _estimates drop `_ue';
return add;
exit;
};
if ("`hgroup'"!="") _dasp_hgnum `hgroup';
version 9.2;
if ("`hgroup'"=="")  {;
disp as error " You need to specify the group variable with option hgroup(varname)";
exit;
};
local hweight="";
_dasp_wvar;
local hweight=`"`e(wvar)'"';
cap ereturn clear;





if ("`hgroup'"!="") {;
preserve;
capture {;
local lvgroup:value label `hgroup';
uselabel `lvgroup' , clear;
qui count;
forvalues i=1/`r(N)' {;
local grlab`i' = label[`i'];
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


tempvar Variable POPS INCS ABSC RELC ABSCR RELCR  ABS_CR REL_CR POLG RATG WITH BETW ;
tempvar fw;
quietly{;
gen `fw'=1;
if ("`hsize'"  ~="")    qui replace `fw'=`fw'*`hsize';
if ("`hweight'"~="")    qui replace `fw'=`fw'*`hweight';
};
tokenize `varlist';
opth `fw' `1' `option' `alpha';
local h = `r(h)';
fkerv `fw' `1' `h' `alpha' population;
cap drop __fker;
qui gen __fker=_fker;



pola `1',  hw(`hweight') hs(`hsize') alpha(`alpha') option(`option') dname(population);
local tder  = `r(tder)';
global mu = `r(mu)';
poldep `1', hs(`hsize')  hw(`hweight') alpha(`alpha');
local TD = `r(cd)';
local TS = `r(cs)';

qui gen _muk  = 0;
qui gen _phik = 0;


qui sum `fw';
local suma = `r(sum)';

cap drop  `POPS' `RELCR' `ABSCR' Total;



cap gen _component="";
cap gen `POLG'    =0;
cap gen `RATG'      =0;
cap gen _dg_V_g      =0;
cap gen `POPS'=0;
cap gen `INCS'=0;
cap gen _dg_Inc_k    =0;
cap gen _dg_ef_k     =0;
cap gen _dg_contr    =0;
cap gen `RELCR'=0;
cap gen `ABSCR'=0;

cap gen `REL_CR'=0;
cap gen `ABS_CR'=0;

cap gen `RELC'=0;
cap gen `ABSC'=0;
qui gen `Variable'="";

cap gen _dg_D_Cont   = 0;
cap gen _dg_S_Cont   = 0;
cap gen _dg_RATIO_DS = 0;

cap gen _dg_adit = 0;
local t1=0;
local t2=0;
local t3=0;
local t4=0;
local t5=0;
qui sum `fw';
local tot=`r(sum)';
local nobsa=$indica+1;
local ll = 20;
forvalues k = 1/$indica {;
local kk = gn1[`k'];
if ( "`grlab`k''" == "") local grlab`k' = "Group_`kk'";


local ll=max(`ll',length(" `grlab`k''"));
qui replace `Variable' = " `grlab`k''" in `k';
local gg=gn1[`k'];
 pola `1',  hw(`hweight') hs(`hsize') hgroup(`hgroup') gn(`gg') alpha(`alpha') option(`option') dname("`grlab`k''" );
qui replace `POLG' = `r(der)' in `k';
qui replace `RATG'   = `r(rg)'  in `k' ;
qui replace _dg_V_g   = `r(vg)'  in `k';
local t1=`t1'+`POLG'[`k'];
qui replace _muk=`r(mu)'              if (`hgroup'==gn1[`k']) ;
local ttem=(`r(spop)'/`tot')^`alpha';
qui replace _phik=`ttem'               if (`hgroup'==gn1[`k']);

qui replace `POPS' =`r(spop)'                      in `k';
qui replace `INCS' = `POPS'[`k']*`r(mu)'/$mu    in `k';

qui replace _dg_Inc_k = `r(mu)'   in `k';
qui replace _dg_ef_k =  `r(vg)'   in `k';

local t2=`t2'+`POPS'[`k'];
local t3=`t3'+`INCS'[`k'];

qui replace  `ABSC' = `INCS'[`k']^( 1-`alpha')*`POPS'[`k']^(1+`alpha')*`RATG'[`k']*`POLG'[`k']   in `k';

local t4=`t4'+`ABSC'[`k'];
qui replace  `RELC' =`ABSC'[`k']/`tder' in `k';
local t5=`t5'+`RELC'[`k'];
tempvar fwg;
gen `fwg' = `fw'*(`hgroup'==`gg');
qui sum _dp [aw=`fwg'];
qui replace _dg_D_Cont =  `r(mean)'/(2*$mu^(1-`alpha'))*`POPS'[`k']   in `k';
qui sum _sp [aw=`fwg'];
qui replace _dg_S_Cont =  `r(mean)'/(2*$mu^(1-`alpha'))*`POPS'[`k']   in `k';
qui replace _dg_RATIO_DS =  _dg_D_Cont[`k']/_dg_S_Cont[`k']   in `k' ;

};
local ll=`ll'+10;

local pbar=0;
forvalues k = 1/$indica {;
local tmp=0;
forvalues v = 1/$indica {;
local tmp=`tmp'+`POPS'[`v']*abs(_dg_Inc_k[`k']/$mu - _dg_Inc_k[`v']/$mu);
};
local pbar  = `pbar'   + (`POPS'[`k'])^(1+`alpha')*`tmp';
};
local pbar=`pbar'/2.0;


qui replace _dg_adit = `pbar'     in 1;
qui replace _dg_adit = `TD'       in 2;
qui replace _dg_adit = `TS'       in 3;




qui replace  `POLG'  =    . in `nobsa';
qui replace  `POPS'   =`t2' in `nobsa';
qui replace  `INCS'   =`t3' in `nobsa';
qui replace  `ABSC'   =`t4' in `nobsa';
qui replace  `RELC'   =`t5' in `nobsa';

qui replace _dg_D_Cont   =   `TD'  in `nobsa';
qui replace _dg_S_Cont   =   `TS'  in `nobsa';
qui replace _dg_RATIO_DS =   `TD'/`TS'       in  `nobsa';

local nobsa = $indica+1;
qui count;
if(`r(N)' < $indica) qui set obs `nobsa';

cap drop Component;
qui gen Component   ="";
cap gen `ABS_CR'   =0;
cap gen `REL_CR'   =0;
qui replace Component = "A: Intra-group" in 1;
qui replace Component = "B: Inter-group" in 2;
qui replace Component = "Total         " in 3;

qui replace _component = "P_BAR          "  in 1;
qui replace _component = "Lambda         "  in 2;
qui replace _component = "TOT_DEPRIV. (D)"  in 3;
qui replace _component = "TOT_SURPLU. (S)"  in 4;


qui replace `ABS_CR' = `t4'                      in 1;
qui replace `ABS_CR' = `tder'-`t4'               in 2;
qui replace `ABS_CR' = `tder'                    in 3;


qui replace `REL_CR' = `t4'/`tder'                     in 1;
qui replace `REL_CR' = (`tder'-`t4')/`tder'            in 2;
qui replace `REL_CR' = `tder'/`tder'                   in 3;


tempname table;
	_dasp_tab new, col(3) group(`hgroup') level(`level');
	_dasp_tab width |16|16 16|;
	_dasp_tab strcolor . . yellow ;
	_dasp_tab numcolor yellow yellow .  ;
	_dasp_tab numfmt %16.0g  %16.`dec'f  %16.`dec'f ;
	di _n as text "{col 4} Decomposition of the DER index of polarization by population groups: Araar (2008) approach.";
      
       if ("`hsize'"!="")   di as text     "{col 5}Household size  :  `hsize'";
       if ("`hweight'"!="") di as text     "{col 5}Sampling weight :  `hweight'";
       if ("`hgroup'"!="")  di as text     "{col 5}Group variable  :  `hgroup'";
                            di  as text "{col 5}Parameter alpha : "  %5.2f `alpha'       ;
                            di  as text "{col 5}Pure between-group polarization index : "  %8.`dec'f `pbar'       ;
     
      _dasp_tab sep, top;
	_dasp_tab titles "Component  " "Absolute"       "Relative " ;
	_dasp_tab titles "       "     "Contribution"   "Contribution  " ;
	_dasp_tab sep, mid;
	local nalt = "ddd";
	
        
             _dasp_tab numcolor white yellow yellow  ;
		 _dasp_tab row "Intra-Group" `ABS_CR'[1]  `REL_CR'[1];
		 _dasp_tab row "Inter-Group" `ABS_CR'[2]  `REL_CR'[2];	        
		 _dasp_tab sep, mid;
		 _dasp_tab numcolor white yellow yellow;
		 _dasp_tab row "Total"       `ABS_CR'[3]  `REL_CR'[3];
		 _dasp_tab sep,bot;



local nobsa_1 = `nobsa' - 1 ; 

tempname table;
	_dasp_tab new, col(5) group(`hgroup') level(`level');
	_dasp_tab width |`ll'|16 16 16 16|;
	_dasp_tab strcolor . . yellow . . ;
	_dasp_tab numcolor yellow yellow . yellow yellow ;
	_dasp_tab numfmt %16.0g  %16.`dec'f  %16.`dec'f %16.`dec'f %16.`dec'f;
	      _dasp_tab sep, top;
	_dasp_tab titles "Group  " "Population"  "Income "  "Polarization" "Ratio R" ;
	_dasp_tab titles "       " "Share     "  "Share  "  "index   "     " " ;
	_dasp_tab sep, mid;
	local nalt = "ddd";
	forvalues i=1/`nobsa_1'{;
        
             _dasp_tab numcolor white yellow yellow yellow yellow ;
		 _dasp_tab row `Variable'[`i'] `POPS'[`i']  `INCS'[`i'] `POLG'[`i'] `RATG'[`i'];	        
             };
_dasp_tab sep,bot;

	 di _n as text "{col 4} Intra-group polarization";


tempname table;
	_dasp_tab new, col(6) group(`hgroup') level(`level');
	_dasp_tab width |`ll'|16 16 16 16 16|;
	_dasp_tab strcolor . . yellow . . . ;
	_dasp_tab numcolor yellow yellow . yellow yellow yellow;
	_dasp_tab numfmt %16.0g  %16.`dec'f  %16.`dec'f %16.`dec'f %16.`dec'f %16.`dec'f;
	      _dasp_tab sep, top;
	_dasp_tab titles "Group  " "Absolute     "  "Relative    "  "Deficit "    "Surplus "   "Ratio ";
	_dasp_tab titles "       " "Contribution "  "Contribution"  "(D) " "(S) "  "(D/S)";
	_dasp_tab sep, mid;
	local nalt = "ddd";
	forvalues i=1/`nobsa_1'{;
        
             _dasp_tab numcolor white yellow yellow yellow yellow yellow ;
		 _dasp_tab row `Variable'[`i'] `ABSC'[`i']  `RELC'[`i'] _dg_D_Cont[`i'] _dg_S_Cont[`i'] _dg_RATIO_DS[`i'];	        
             };
 _dasp_tab sep, mid;
	
             _dasp_tab numcolor white yellow yellow yellow yellow yellow ;
		 _dasp_tab row "Total" `ABSC'[`nobsa']  `RELC'[`nobsa'] _dg_D_Cont[`nobsa'] _dg_S_Cont[`nobsa'] _dg_RATIO_DS[`nobsa'];	        
             _dasp_tab sep,bot;

if (`_gask') _dasp_gpart, type(`_gtype') gval(`gval') n($indica) rel(`RELC') names(`Variable') share(`POPS') sname("Share of the population") extra("Between the groups" `REL_CR'[2]) iname("DER index") value("`=strtrim(string(`tder', "%6.3f"))'") sgra(`sgra') egra(`egra') gopts(`options');
drop __fker;
drop _fker;

restore;


/* the estimates of the tables, in e() */
_dasp_epost dpolag, tables title(`"dpolag"') cmdline(`"dpolag `_full0'"');
end;

