/*************************************************************************/
/* DASP  : Distributive Analysis Stata Package  (version 2.3)            */
/*************************************************************************/
/* Conceived and programmed by Dr. Araar Abdelkrim  (2006-2012)          */
/* Universite Laval, Quebec, Canada                                      */
/* email : aabd@ecn.ulaval.ca                                            */
/* Phone : 1 418 656 7507                                                */
/*************************************************************************/
/* module  : dmdafg                                                      */
/* 8- Decomposition of Alkire and Foster (2011) index by population groups */	                              */                                 
/*************************************************************************/



#delim ;

capture program drop dmdafg_af;
program define dmdafg_af, rclass;
version 9.2;
syntax varlist [,  HSize(string) HGroup(varname) GNumber(int -1)
nembarg(int 1) 
dec(int 3)

PL1(real 0)  PL2(real 0) PL3(real 0) PL4(real 0) PL5(real 0) PL6(real 0) PL7(real 0)  PL8(real 0) PL9(real 0) PL10(real 0) 
W1(real 1)   W2(real 1)  W3(real 1)  W4(real 1)  W5(real 1)  W6(real 1) W7(real 1)   W8(real 1)  W9(real 1)  W10(real 1) 
ALPHA(real 1)  DCUT(real 0.5) 
CONF(string)
LEVEL(real 95) 
];

preserve;
tokenize `varlist';
tempvar hs;
qui gen `hs' =`hsize';
tempvar hsp;
qui gen `hsp'=`hsize';
if (`gnumber'!=-1)    qui replace `hs'  =`hs'*(`hgroup'==`gnumber');


tempvar num00 num0 num1 num2 pnum00 pnum0 pnum1 pnum2 indt0 indt1 indt2 indp  c1 c2;
qui gen   `num00'   = 0;
qui gen   `num0'   = 0;
qui gen   `num1'   = 0;
qui gen   `num2'   = 0;

qui gen   `pnum00'   = 0;
qui gen   `pnum0'    = 0;
qui gen   `pnum1'    = 0;
qui gen   `pnum2'    = 0;

qui gen   `indp'  = 0;
qui gen double `indt0' = 0;
qui gen   `indt1' = 0;
qui gen   `indt2' = 0;

local swat=0;
forvalues i=1/`nembarg' {;
local swat=`swat'+ `w`i'';
};

forvalues i=1/`nembarg' {;
local w`i'=`w`i''/`swat';
};



forvalues i=1/`nembarg' {;
qui replace    `indt0' = `indt0'+ `w`i''*(`pl`i''> ``i'');
qui replace    `indt1' = `indt1'+ `w`i''*((`pl`i''-``i'')/`pl`i'')^1  if (`pl`i''>``i'');
qui replace    `indt2' = `indt2'+ `w`i''*((`pl`i''-``i'')/`pl`i'')^2  if (`pl`i''>``i'');
};


qui replace    `indp' = (`indt0'>= `dcut'/`swat' - 1e-9);

if (`gnumber'==-1) {;
forvalues i=1/`nembarg' {;
tempvar pnum0`i' pnum1`i' pnum2`i';
qui gen        `pnum0`i'' = `w`i''*`hsp'*`indp'*(`pl`i''> ``i'');
qui gen        `pnum1`i'' = 0;
qui replace    `pnum1`i'' = `w`i''*`hsp'*`indp'*((`pl`i''-``i'')/`pl`i'')^1  if (`pl`i''>``i'');
qui gen        `pnum2`i'' = 0;
qui replace    `pnum2`i'' = `w`i''*`hsp'*`indp'*((`pl`i''-``i'')/`pl`i'')^2  if (`pl`i''>``i'');
};
};


qui replace    `num00' = `hs'*`indp';
qui replace    `num0'  = `hs'*`indt0'*`indp';
qui replace    `num1'  = `hs'*`indt1'*`indp';
qui replace    `num2'  = `hs'*`indt2'*`indp';

qui replace    `pnum00' = `hsp'*`indp';
qui replace    `pnum0'  = `hsp'*`indt0'*`indp';
qui replace    `pnum1'  = `hsp'*`indt1'*`indp';
qui replace    `pnum2'  = `hsp'*`indt2'*`indp';




qui svy: ratio `hs'/`hsp';
cap drop matrix _aa;
matrix _aa=e(b);
local est_PS = el(_aa,1,1);
cap drop matrix _vv;
matrix _vv=e(V);
local std_PS = el(_vv,1,1)^0.5;


qui svy: ratio `num00'/`hs';
cap drop matrix _aa;
matrix _aa=e(b);
local est_H0 = el(_aa,1,1);
cap drop matrix _vv;
matrix _vv=e(V);
local std_H0 = el(_vv,1,1)^0.5;

qui svy: ratio `num00'/`hsp';
cap drop matrix _aa;
matrix _aa=e(b);
local a_est_H0 = el(_aa,1,1);
cap drop matrix _vv;
matrix _vv=e(V);
local a_std_H0 = el(_vv,1,1)^0.5;


qui svy: ratio `num00'/`pnum00';
cap drop matrix _aa;
matrix _aa=e(b);
local r_est_H0 = el(_aa,1,1)*100;
cap drop matrix _vv;
matrix _vv=e(V);
local r_std_H0 = el(_vv,1,1)^0.5*100;



qui svy: ratio `num0'/`hs';
cap drop matrix _aa;
matrix _aa=e(b);
local est_M0 = el(_aa,1,1);
cap drop matrix _vv;
matrix _vv=e(V);
local std_M0 = el(_vv,1,1)^0.5;


qui svy: ratio `num0'/`hsp';
cap drop matrix _aa;
matrix _aa=e(b);
local a_est_M0 = el(_aa,1,1);
cap drop matrix _vv;
matrix _vv=e(V);
local a_std_M0 = el(_vv,1,1)^0.5;


qui svy: ratio `num0'/`pnum0';
cap drop matrix _aa;
matrix _aa=e(b);
local r_est_M0 = el(_aa,1,1)*100;
cap drop matrix _vv;
matrix _vv=e(V);
local r_std_M0 = el(_vv,1,1)^0.5*100;



qui svy: ratio `num1'/`hs';
cap drop matrix _aa;
matrix _aa=e(b);
local est_M1 = el(_aa,1,1);
cap drop matrix _vv;
matrix _vv=e(V);
local std_M1 = el(_vv,1,1)^0.5;



qui svy: ratio `num1'/`hsp';
cap drop matrix _aa;
matrix _aa=e(b);
local a_est_M1 = el(_aa,1,1);
cap drop matrix _vv;
matrix _vv=e(V);
local a_std_M1 = el(_vv,1,1)^0.5;


qui svy: ratio `num1'/`pnum1';
cap drop matrix _aa;
matrix _aa=e(b);
local r_est_M1 = el(_aa,1,1)*100;
cap drop matrix _vv;
matrix _vv=e(V);
local r_std_M1 = el(_vv,1,1)^0.5*100;



qui svy: ratio `num2'/`hs';
cap drop matrix _aa;
matrix _aa=e(b);
local est_M2 = el(_aa,1,1);
cap drop matrix _vv;
matrix _vv=e(V);
local std_M2 = el(_vv,1,1)^0.5;


qui svy: ratio `num2'/`hsp';
cap drop matrix _aa;
matrix _aa=e(b);
local a_est_M2 = el(_aa,1,1);
cap drop matrix _vv;
matrix _vv=e(V);
local a_std_M2 = el(_vv,1,1)^0.5;


qui svy: ratio `num2'/`pnum2';
cap drop matrix _aa;
matrix _aa=e(b);
local r_est_M2 = el(_aa,1,1)*100;
cap drop matrix _vv;
matrix _vv=e(V);
local r_std_M2 = el(_vv,1,1)^0.5*100;



return scalar est_PS  = `est_PS';
return scalar std_PS  = `std_PS';

return scalar est_H0  = `est_H0';
return scalar std_H0  = `std_H0';

return scalar r_est_H0  = `r_est_H0';
return scalar r_std_H0  = `r_std_H0';

return scalar a_est_H0  = `a_est_H0';
return scalar a_std_H0  = `a_std_H0';


return scalar est_M0  = `est_M0';
return scalar std_M0  = `std_M0';


return scalar r_est_M0  = `r_est_M0';
return scalar r_std_M0  = `r_std_M0';

return scalar a_est_M0  = `a_est_M0';
return scalar a_std_M0  = `a_std_M0';

return scalar est_M1  = `est_M1';
return scalar std_M1  = `std_M1';
return scalar r_est_M1  = `r_est_M1';
return scalar r_std_M1  = `r_std_M1';

return scalar a_est_M1  = `a_est_M1';
return scalar a_std_M1  = `a_std_M1';

return scalar est_M2  = `est_M2';
return scalar std_M2  = `std_M2';

return scalar r_est_M2  = `r_est_M2';
return scalar r_std_M2  = `r_std_M2';

return scalar a_est_M2  = `a_est_M2';
return scalar a_std_M2  = `a_std_M2';






end;







capture program drop dmdafg;
program define dmdafg, rclass;
version 9.2;
/* the estimates of the user (e()) are put aside: given back at the end, unless the command leaves its own; the tables drawn are kept for e() */
local _full0 `"`0'"';
tempname _ue;
_estimates hold `_ue', restore nullok;
global dasp_hold "`_ue'";
_dasp_tab keep;
syntax varlist(min=1)[,  
HSize(varname)
HGroup(varname)
dec(int 3)
alpha(real 1)  beta(real 1) gamma(real 1) DCUT(real 0.5)
PL1(real 0)  PL2(real 0) PL3(real 0) PL4(real 0) PL5(real 0) PL6(real 0) PL7(real 0)  PL8(real 0) PL9(real 0) PL10(real 0) 
AL1(real 0)  AL2(real 0) AL3(real 0) AL4(real 0) AL5(real 0) AL6(real 0) AL7(real 0)  AL8(real 0) AL9(real 0) AL10(real 0)
A1(real 1)   A2(real 1)  A3(real 1)  A4(real 1)  A5(real 1)  A6(real 1) A7(real 1)   A8(real 1)  A9(real 1)  A10(real 1) 
B1(real 0)   B2(real 0)  B3(real 0)  B4(real 0)  B5(real 0)  B6(real 0) B7(real 0)   B8(real 0)  B9(real 0)  B10(real 0)  
W1(real 1)   W2(real 1)  W3(real 1)  W4(real 1)  W5(real 1)  W6(real 1) W7(real 1)   W8(real 1)  W9(real 1)  W10(real 1) 
XFIL(string) XSHE(string) XLAN(string) XTIT1(string) XTIT2(string) XTIT3(string) XTIT4(string) MODREP(string)
CONF(string)
LEVEL(real 95) DSTE(int 1) DGRA(int 0) SGRA(string) EGRA(string) *
];
if ("`hgroup'"=="") {;
di as err "option hgroup() is required: the variable of the groups";
exit 198;
};
_dasp_gask, dgra(`dgra') sgra(`sgra') egra(`egra') types(1 4) `options';
local _gask = r(ask); local _gtype = r(type);
local _nd : word count `varlist';
if (`_nd' > 10) {;
di as err "no more than 10 dimensions";
exit 198;
};
forvalues i=1/`_nd' {;
local _v : word `i' of `varlist';
if (`pl`i'' == 0) {;
di as err "option pl`i'() is required: the poverty line of `_v'";
exit 198;
};
};
/* the observations with a missing value are left out, with a warning; the command then runs on the others */
qui _dasp_left `varlist' `hsize' `hgroup', count;
if (r(N) > 0) {;
preserve;
_dasp_left `varlist' `hsize' `hgroup';
dmdafg `0';
capture _estimates drop `_ue';
return add;
exit;
};
forvalues i=1/`: word count `varlist'' {;
if (`pl`i'' < 0) di as txt "Warning : the line of `: word `i' of `varlist'' is negative: read H0 and M0 only, the gaps of M1 and M2 have no meaning";
};
if ("`hgroup'"!="") _dasp_hgnum `hgroup';


qui svyset ;
if ( "`r(settings)'"==", clear") qui svyset _n, vce(linearized);

global indicag=0;
local hweight=""; 
_dasp_wvar; 
local hweight=`"`e(wvar)'"';
cap ereturn clear; 






preserve;
cap drop gn1;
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
restore;
};

preserve;
qui tabulate `hgroup', matrow(gn);
svmat long gn;
global indicag=r(r);

tokenize  `varlist';
_nargs    `varlist';

local ci=100-`level';
tempvar Variable Estimate STE LB UB PL;
qui gen `Variable'="";
qui gen double `Estimate'=0;
qui gen double `STE'=0;
qui gen double `LB'=0;
qui gen double `UB'=0;
qui gen `PL'=0;

tempvar _ths _fw;

qui gen `_ths'=1;
if ( "`hsize'"!="") qui replace `_ths'=`hsize';
qui gen `_fw'=`_ths';
if (`"`hweight'"'~="") qui replace `_fw'=`_fw'*`hweight';

local ll = 12;
local k=1;
tempvar _ths;
qui gen `_ths'=1;
if ( "`hsize'"!="") qui replace `_ths'=`hsize';




dmdafg_af `varlist', hsize(`_ths') nembarg($indica) dec(`dec') 
pl1(`pl1')  pl2(`pl2') pl3(`pl3') pl4(`pl4') pl5(`pl5') pl6(`pl6') pl7(`pl7') pl8(`pl8') pl9(`pl9') pl10(`pl10')
w1(`w1')  w2(`w2') w3(`w3') w4(`w4') w5(`w5') w6(`w6') w7(`w7') w8(`w8') w9(`w9') w10(`w10')
alpha(`alpha')  dcut(`dcut')
conf(`conf') level(`level');



/* The table is written in rows of variables: a small file can have fewer observations than rows (DASP 3.10).
   The rows added have no household size: every estimation leaves them out. */
local _rows = 2*($indicag+1) + 2;
if (_N < `_rows') qui set obs `_rows';
local k=$indicag+1;

tempvar Component CONT0 CONT1 CONT2;
qui gen `Component'="";
qui gen `CONT0'=0;
qui gen `CONT1'=0;
qui gen `CONT2'=0;
local f = 0;


tempvar Variable EST1 EST2 EST2r EST2a EST3 EST3r EST3a  EST4 EST4r EST4a  EST5 EST5r EST5a    ;
qui gen `Variable'="";

qui gen `EST1'=0;

qui gen `EST2'=0;
qui gen `EST2r'=0;
qui gen `EST2a'=0;

qui gen `EST3'=0;
qui gen `EST3r'=0;
qui gen `EST3a'=0;

qui gen `EST4'=0;
qui gen `EST4r'=0;
qui gen `EST4a'=0;

qui gen `EST5'=0;
qui gen `EST5r'=0;
qui gen `EST5a'=0;


local k1= (`k'-1)*2+1;
local k2= (`k'-1)*2+2;
qui replace `EST1'      = `r(est_PS)' in `k1';
qui replace `EST1'      = `r(std_PS)' in `k2';

qui replace `EST2'      = `r(est_H0)' in `k1';
qui replace `EST2'      = `r(std_H0)' in `k2';

qui replace `EST2r'      = `r(r_est_H0)' in `k1';
qui replace `EST2r'      = `r(r_std_H0)' in `k2';

qui replace `EST2a'      = `r(a_est_H0)' in `k1';
qui replace `EST2a'      = `r(a_std_H0)' in `k2';


qui replace `EST3'      = `r(est_M0)' in `k1';
qui replace `EST3'      = `r(std_M0)' in `k2';

qui replace `EST3r'      = `r(r_est_M0)' in `k1';
qui replace `EST3r'      = `r(r_std_M0)' in `k2';

qui replace `EST3a'      = `r(a_est_M0)' in `k1';
qui replace `EST3a'      = `r(a_std_M0)' in `k2';


qui replace `EST4'      = `r(est_M1)' in `k1';
qui replace `EST4'      = `r(std_M1)' in `k2';

qui replace `EST4r'      = `r(r_est_M1)' in `k1';
qui replace `EST4r'      = `r(r_std_M1)' in `k2';

qui replace `EST4a'      = `r(a_est_M1)' in `k1';
qui replace `EST4a'      = `r(a_std_M1)' in `k2';

qui replace `EST5'      = `r(est_M2)' in `k1';
qui replace `EST5'      = `r(std_M2)' in `k2';

qui replace `EST5r'      = `r(r_est_M2)' in `k1';
qui replace `EST5r'      = `r(r_std_M2)' in `k2';

qui replace `EST5a'      = `r(a_est_M2)' in `k1';
qui replace `EST5a'      = `r(a_std_M2)' in `k2';


qui replace `Variable' = "Population" in `k1';


 
if ("`hgroup'"~=""){;

forvalues k=1/$indicag {; 



local kk = gn1[`k'];
local ll=max(`ll',length("`kk': `grlab`k''"));
local component = "Group";

/*
if ( "`grlab`kk''" == "") local grlab`kk' = "Group_`kk'";
qui replace `Variable' = "`kk': `grlab`kk''" in `k';

*/


local k1= (`k'-1)*2+1;
local k2= (`k'-1)*2+2;
local kk = gn1[`k'];
if ( "`grlab`kk''" == "") local grlab`kk' = "Group_`kk'";
qui replace `Variable' = "`kk': `grlab`kk''" in `k1';
dmdafg_af `varlist', hsize(`_ths') hgroup(`hgroup') gnumber(`kk') 
nembarg($indica) dec(`dec') 
pl1(`pl1')  pl2(`pl2') pl3(`pl3') pl4(`pl4') pl5(`pl5') pl6(`pl6') pl7(`pl7') pl8(`pl8') pl9(`pl9') pl10(`pl10')
w1(`w1')  w2(`w2') w3(`w3') w4(`w4') w5(`w5') w6(`w6') w7(`w7') w8(`w8') w9(`w9') w10(`w10')
alpha(`alpha')   dcut(`dcut')
conf(`conf') level(`level');
qui replace `EST1'      = `r(est_PS)' in `k1';
qui replace `EST1'      = `r(std_PS)' in `k2';

qui replace `EST2'      = `r(est_H0)' in `k1';
qui replace `EST2'      = `r(std_H0)' in `k2';

qui replace `EST2r'      = `r(r_est_H0)' in `k1';
qui replace `EST2r'      = `r(r_std_H0)' in `k2';

qui replace `EST2a'      = `r(a_est_H0)' in `k1';
qui replace `EST2a'      = `r(a_std_H0)' in `k2';


qui replace `EST3'      = `r(est_M0)' in `k1';
qui replace `EST3'      = `r(std_M0)' in `k2';

qui replace `EST3r'      = `r(r_est_M0)' in `k1';
qui replace `EST3r'      = `r(r_std_M0)' in `k2';

qui replace `EST3a'      = `r(a_est_M0)' in `k1';
qui replace `EST3a'      = `r(a_std_M0)' in `k2';


qui replace `EST4'      = `r(est_M1)' in `k1';
qui replace `EST4'      = `r(std_M1)' in `k2';

qui replace `EST4r'      = `r(r_est_M1)' in `k1';
qui replace `EST4r'      = `r(r_std_M1)' in `k2';

qui replace `EST4a'      = `r(a_est_M1)' in `k1';
qui replace `EST4a'      = `r(a_std_M1)' in `k2';

qui replace `EST5'      = `r(est_M2)' in `k1';
qui replace `EST5'      = `r(std_M2)' in `k2';

qui replace `EST5r'      = `r(r_est_M2)' in `k1';
qui replace `EST5r'      = `r(r_std_M2)' in `k2';

qui replace `EST5a'      = `r(a_est_M2)' in `k1';
qui replace `EST5a'      = `r(a_std_M2)' in `k2';



};





  
};


local kk1 = `k2'+1;
local kk2 = `k2'+2;
tempname table;
	_dasp_tab new, col(6) group(`hgroup') level(`level');
	_dasp_tab width |`ll'|16 16 16 16 16|;
	_dasp_tab strcolor . . yellow . . . ;
	_dasp_tab numcolor yellow yellow . yellow yellow yellow ;
	_dasp_tab numfmt %16.0g  %16.`dec'f  %16.`dec'f %16.`dec'f %16.`dec'f %16.`dec'f;
	di _n as text "{col 4} Alkire and Foster (2011) MDP indices";
	    di as text     "{col 5}Dimensional cutoff :  `dcut'";
       if ("`hsize'"!="")   di as text     "{col 5}Household size  :  `hsize'";
       if ("`hweight'"!="") di as text     "{col 5}Sampling weight :  `hweight'";
       if ("`hgroup'"!="")  di as text     "{col 5}Group variable  :  `hgroup'";
     
	_dasp_tab sep, top;
	_dasp_tab titles "Group  " "Pop. share"  " H0 "  " M0 " " M1 " " M2 " ;

	_dasp_tab sep, mid;
	local nalt = "ddd";
	forvalues i=1/`k2'{;
        
             if (`i'/2!=round(`i'/2)) _dasp_tab numcolor white yellow yellow yellow yellow yellow ;
             if !(`i'/2!=round(`i'/2)) _dasp_tab numcolor white green   green  green green green ;
		  if (`dste'==1 | (`i'/2!=round(`i'/2))) _dasp_tab row `Variable'[`i'] `EST1'[`i']  `EST2'[`i'] `EST3'[`i'] `EST4'[`i'] `EST5'[`i'];
              	        
                };

if ("`hgroup'"~=""){;
  _dasp_tab sep, mid;
_dasp_tab numcolor white yellow yellow yellow yellow yellow  ;
_dasp_tab row `Variable'[`kk1'] `EST1'[`kk1']  `EST2'[`kk1'] `EST3'[`kk1'] `EST4'[`kk1'] `EST5'[`kk1'];
if (`dste'==1){;
_dasp_tab numcolor white green   green  green green green;
_dasp_tab row `Variable'[`kk2'] `EST1'[`kk2']  `EST2'[`kk2'] `EST3'[`kk2'] `EST4'[`kk2'] `EST5'[`kk2'];
};

};
_dasp_tab sep,bot;



local ind2 = "H0"; 
local ind3 = "M0"; 
local ind4 = "M1"; 
local ind5 = "M2"; 

forvalues j = 2/5 {;
	tempname table;
	_dasp_tab new, col(5) group(`hgroup') level(`level');
	_dasp_tab width |`ll'|20 20 20 20|;
	_dasp_tab strcolor . . yellow . . ;
	_dasp_tab numcolor yellow yellow . yellow yellow ;
	_dasp_tab numfmt %16.0g  %16.`dec'f  %16.`dec'f %16.`dec'f %16.2f;
	di _n as text "{col 4} Decomposition of the AF-`ind`j'' index by groups";
 	    di as text     "{col 5}Dimensional cutoff :  `dcut'";
       if ("`hsize'"!="")   di as text     "{col 5}Household size  :  `hsize'";
       if ("`hweight'"!="") di as text     "{col 5}Sampling weight :  `hweight'";
       if ("`hgroup'"!="")  di as text     "{col 5}Group variable  :  `hgroup'";
     
	_dasp_tab sep, top;
	_dasp_tab titles "Group  " "Population"  "    `ind`j''     "  "  Absolute  " "  Relative  " ;
	_dasp_tab titles "       " "   share   "   "        "  "contribution" "contribution (in %)" ;
	_dasp_tab sep, mid;
	local nalt = "ddd";
	forvalues i=1/`k2'{;
        
             if (`i'/2!=round(`i'/2)) _dasp_tab numcolor white yellow yellow yellow yellow ;
             if !(`i'/2!=round(`i'/2)) _dasp_tab numcolor white green   green  green green ;
		  if (`dste'==1 | (`i'/2!=round(`i'/2))) _dasp_tab row `Variable'[`i'] `EST1'[`i']  `EST`j''[`i'] `EST`j'a'[`i'] `EST`j'r'[`i'];
              	        
                };
  _dasp_tab sep, mid;
_dasp_tab numcolor white yellow yellow yellow yellow ;
_dasp_tab row `Variable'[`kk1'] `EST1'[`kk1']  `EST`j''[`kk1'] `EST`j'a'[`kk1'] `EST`j'r'[`kk1'];
if (`dste'==1){;
_dasp_tab numcolor white green   green  green green ;
_dasp_tab row `Variable'[`kk2'] `EST1'[`kk2']  `EST`j''[`kk2'] `EST`j'a'[`kk2'] `EST`j'r'[`kk2'];
};


_dasp_tab sep,bot;

};

if (`_gask') {;
tempname _gv; matrix `_gv' = J($indicag, 5, 0); local _gn "";
forvalues k=1/$indicag {;
local k1 = (`k'-1)*2+1; local _s = `Variable'[`k1']; local _s = substr(`"`_s'"', strpos(`"`_s'"', ": ") + 2, .);
matrix `_gv'[`k',1] = 100*`EST1'[`k1'];
forvalues j = 2/5 {; matrix `_gv'[`k',`j'] = `EST`j'r'[`k1']; };
local _gn `"`_gn' "`_s'""';
};
_dasp_gdec `=cond(`_gtype' == 4, "donut", "share")', values(`_gv') names(`_gn') bars("Population" "H0" "M0" "M1" "M2") ytitle("Share of each group (%)") sgra(`sgra') egra(`egra') gopts(`options');
};
tempname  Variableo;
qui gen  `Variableo'=`Variable';
global indica = `k2'/2;

cap drop __compa;
qui gen  __compna=`Variable';

local lng = ($indica*2+2);
qui keep in 1/`lng';


local rnam;
forvalues i=1(2)`lng'  {;
local temn=__compna[`i'];
               local rnam `"`rnam' "`temn'""';
if (`dste'~=0) local rnam `"`rnam' " ""';
};

global rnam `"`rnam'"';
if (`dste'==0) {;
local bf=`lng'/2+1;
forvalues j=2(1)`bf'{;
qui drop in `j';
};
};
tempname zz00;
qui mkmat	 `EST1'  `EST2' `EST2a' `EST2r',	matrix(`zz00');

tempname zz0;
qui mkmat	 `EST1'  `EST3' `EST3a' `EST3r',	matrix(`zz0');

tempname zz1;
qui mkmat	 `EST1'  `EST4' `EST4a' `EST4r',	matrix(`zz1');

tempname zz2;
qui mkmat	 `EST1'  `EST5' `EST5a' `EST5r',	matrix(`zz2');


                                 local index = "AF_Index";
             if ("`xlan'"=="fr") local index = "Indice AF";


local cnam;
			        
if ("`xlan'"~="fr")  local cnam `"`cnam' "Population share""';
                     local cnam `"`cnam' "`index'""';
if ("`xlan'"~="fr")  local cnam `"`cnam' "Absolute contribution""';
if ("`xlan'"~="fr")  local cnam `"`cnam' "Relative contribution""';
global cnam `"`cnam'"';

if ("`xtit1'"=="")    local xtit1 = "Table  ##: Decomposition of AF-H0 index by groups";
if ("`xtit1'"~="")    local xtit1 = "`xtit1'";

if ("`xtit2'"=="")    local xtit2 = "Table   ##: Decomposition of AF-M0 index by groups";
if ("`xtit2'"~="")    local xtit2 = "`xtit2'";

if ("`xtit3'"=="")    local xtit3 = "Table   ##: Decomposition of AF-M1 index by groups";
if ("`xtit3'"~="")    local xtit3 = "`xtit3'";

if ("`xtit4'"=="")    local xtit4 = "Table   ##: Decomposition of AF-M2 index by groups";
if ("`xtit4'"~="")    local xtit4 = "`xtit4'";



if ("`xfil'" ~="") {;


local rnamn ="";
local lng1 = `lng'-1;
local pass = 2 ;
if `dste'~=1 local pass = 1 ;
forvalues i=1(`pass')`lng'  {;
local temn=`Variableo'[`i'];
if (`i'!=`lng1' & `dste'==1)                local rnamn `rnamn'  `temn' @ @  ;
if (`i'!=`lng1' & `dste'!=1)                local rnamn `rnamn'  `temn' @  ;
if (`i'==`lng1' | `i'==`lng')   local rnamn `rnamn'  `temn'       ;

};

global rnamn `"`rnamn'"';
local cnamn `index' @ ; 
if ("`xlan'"~="fr")  local cnamn `cnamn' Population share @;
                     local cnamn `cnamn' `index' @;
if ("`xlan'"~="fr")  local cnamn `cnamn' Absolute contribution @ ;
if ("`xlan'"~="fr")  local cnamn `cnamn' Relative contribution ;
global cnamn `cnamn';


tokenize "`xfil'" ,  parse(".");
local xfil = "`1'";

 mk_xls `1' ,  matn(`zz00') dec(`dec')   etitle(`xtit1') xlan(`xlan') dste(`dste')  fexcel(`xfil') esheet(Dec_H0) modrep(`modrep')  fcname(Population groups)  dislink(0) perclast(0);
 mk_xls `1' ,  matn(`zz0')  dec(`dec')   etitle(`xtit2') xlan(`xlan') dste(`dste')  fexcel(`xfil') esheet(Dec_M0) modrep(modify)    fcname(Population groups)  dislink(0) perclast(0);
 mk_xls `1' ,  matn(`zz1')  dec(`dec')   etitle(`xtit3') xlan(`xlan') dste(`dste')  fexcel(`xfil') esheet(Dec_M1) modrep(modify)    fcname(Population groups)  dislink(0) perclast(0); 
 mk_xls `1' ,  matn(`zz2')  dec(`dec')   etitle(`xtit4') xlan(`xlan') dste(`dste')  fexcel(`xfil') esheet(Dec_M2) modrep(modify)    fcname(Population groups)  dislink(1) perclast(0);
  

};
cap matrix drop _vv _aa gn;

restore;
/* the estimates of the tables, in e() */
_dasp_epost dmdafg, tables title(`"The decomposition of the index of Alkire and Foster by groups"') cmdline(`"dmdafg `_full0'"');
end;





/*

dmdafg  fd_exp nfd_exp, pl1(300) pl2(200) hg( strata) hs(size) index(1);
*/
 
