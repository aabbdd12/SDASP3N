/*************************************************************************/
/* DASP  : Distributive Analysis Stata Package  (version 2.3)            */
/*************************************************************************/
/* Conceived and programmed by Dr. Araar Abdelkrim  (2006-2012)          */
/* Universite Laval, Quebec, Canada                                      */
/* email : aabd@ecn.ulaval.ca                                            */
/* Phone : 1 418 656 7507                                                */
/*************************************************************************/


#delim ;

cap program drop diginis2;  
program define diginis2, rclass ;    
version 9.2;         
syntax varlist (min=1 max=1) [, HSize(varname) HWeight(varname) RANK(varname) HGroup(varname)  GNumber(int -1) TYPE(string) ];
preserve;
tokenize `varlist';
tempvar  hs sw fw ;
qui gen `sw'=1;
qui gen `hs'=1;
                     qui drop if `1'>=. ;
if ("`hsize'"!="")   qui drop if `hsize'>=.;
if ("`hweight'"!="") qui drop if `hweight'>=.;

if ("`hsize'"!="")     qui replace `hs' = `hsize';

tempvar _in;
if ("`hgroup'" != "")  qui gen    `_in' = (`hgroup' == `gnumber');

if ("`hgroup'" != "")  qui replace `hs' = `hs' * `_in';
if ("`hweight'"!="")   qui replace `sw'=`hweight';
qui gen `fw'=`hs'*`sw';


sort `rank' , stable;

tempvar smw smwy l1smwy ca;
qui gen `smw'  =sum(`fw');
qui gen `smwy' =sum(`rank'*`fw');
qui gen `l1smwy'=0;
local mu=`smwy'[_N]/`smw'[_N];
local suma=`smw'[_N];
qui count;
qui replace `l1smwy'=`smwy'[_n-1]  in 2/`r(N)';

qui gen `ca'=`mu'+`rank'*((1.0/`smw'[_N])*(2.0*`smw'-`fw')-1.0) - (1.0/`smw'[_N])*(2.0*`l1smwy'+`fw'*`rank'); 
qui sum `ca' [aw=`fw'], meanonly; 
                       local gini=`r(mean)'/(2.0*`mu');
if ("`type'" == "abs") local gini=`r(mean)'/(2.0);
local xi = `r(mean)';
tempvar vec_a vec_b  vec_ob vec_zb theta v1 v2 sv1 sv2;
qui count;

         
            local fx=0;
            gen `v1'=`fw'*`rank';
            gen `v2'=`fw';
            gen `sv1'=sum(`v1');
            gen `sv2'=sum(`v2') ;
            qui replace `v1'=`sv1'[`r(N)']   in 1;
		    qui replace `v2'=`sv2'[`r(N)']   in 1;

            qui replace `v1'=`sv1'[`r(N)']-`sv1'[_n-1]   in 2/`r(N)';
		    qui replace `v2'=`sv2'[`r(N)']-`sv2'[_n-1]   in 2/`r(N)';
            
			 gen `theta'=`v1'-`v2'*`rank';
            qui replace `theta'=`theta'*(2.0/`suma')  in 1/`=_N'; 
            tempvar fxvar;
            qui gen `fxvar'=sum(`fw'*`rank');
            local fx = `fxvar'[`=_N']/`suma';
            qui  gen `vec_a' = `hs'*((1.0)*`ca'+(`rank'-`fx')+`theta'-(1.0)*(`xi'));
            qui  gen `vec_b' =  2*`hs'*`rank';

           if  ("`type'" == "abs") qui replace `vec_b' =  2*`hs';

			
            gen `vec_ob' =  2*`hs'*`rank';
                       qui   gen `vec_zb' =  2*`hs'*`rank';
 if  ("`type'" == "abs")  qui replace `vec_zb' =  2*`hs';
//===================================
tempvar smw smwy l1smwy ca;
gen `smw'  =sum(`fw');
gen `smwy' =sum(`1'*`fw');
gen `l1smwy'=0;
local muk=`smwy'[_N]/`smw'[_N];
local suma=`smw'[_N];
qui count;

qui replace `l1smwy'=`smwy'[_n-1]  in 2/`r(N)' ;


gen `ca'=`muk'+`1'*((1.0/`smw'[_N])*(2.0*`smw'-`fw')-1.0) - (1.0/`smw'[_N])*(2.0*`l1smwy'+`fw'*`1'); 
if ("$DASP_ETHIC"=="balanced") qui by `rank': replace `ca' = `muk'+`1'*((`smw'[1]-`fw'[1]+`smw'[_N])/`suma'-1.0) - (`l1smwy'[1]+`smwy'[_N])/`suma' if _N>1;
qui sum `ca' [aw=`fw'], meanonly; 
local conc=`r(mean)'/(2.0*`muk');
if  ("`type'" == "abs")  local conc=`r(mean)'/(2.0); 
local xi = `r(mean)';
tempvar vec_c vec_d vec_od   vec_zd   theta v1 v2 sv1 sv2;
qui count;

            local fx=0;
            gen `v1'=`fw'*`1';
            gen `v2'=`fw';
            gen `sv1'=sum(`v1');
            gen `sv2'=sum(`v2') ;
            qui replace `v1'=`sv1'[`r(N)']   in 1;
		qui replace `v2'=`sv2'[`r(N)']   in 1;

            qui replace `v1'=`sv1'[`r(N)']-`sv1'[_n-1]   in 2/`r(N)' ;
		    qui replace `v2'=`sv2'[`r(N)']-`sv2'[_n-1]   in 2/`r(N)' ;
              
								   
								   
		    gen `theta'=`v1'-`v2'*`1';
            qui replace `theta'=`theta'*(2.0/`suma')  in 1/`=_N'; 
            tempvar fxvar;
            qui gen `fxvar'=sum(`fw'*`1');
            local fx = `fxvar'[`=_N']/`suma';
            qui  gen `vec_c' = `hs'*((1.0)*`ca'+(`1'-`fx')+`theta'-(1.0)*(`xi'));
            if ("$DASP_ETHIC"=="balanced") qui by `rank': replace `vec_c' = `hs'*(2.0*`ca'-`xi') if _N>1;
            qui  gen `vec_d' =  2*`hs'*`1';
			if  ("`type'" == "abs")  qui  replace `vec_d' =  2*`hs';

       
		                                  qui gen `vec_od' =  2*(`hs'*`1');
									      qui gen `vec_zd' =  2*(`hs'*`1');
							   if  ("`type'" == "abs") 		qui replace `vec_zd' =  2*(`hs');	  
						   

        
//===================================



qui svy: ratio `vec_od'/`vec_ob'; 

cap drop matrix _aa;
matrix _aa=e(b);
local incs = el(_aa,1,1);
return scalar incs    = el(_aa,1,1);
cap drop matrix _vv;
matrix _vv=e(V);
local std = el(_vv,1,1)^0.5;
return scalar incs_s  = `std';


qui svy: ratio `vec_c'/`vec_d'; 
cap drop matrix _aa;
matrix _aa=e(b);
local incs = el(_aa,1,1);
return scalar conc    = el(_aa,1,1);
cap drop matrix _vv;
matrix _vv=e(V);
local std = el(_vv,1,1)^0.5;
return scalar conc_s  = `std';

if  ("`type'" ~= "abs") {;
/*qui svy: ratio `vec_c'/`vec_bm'; */
qui  svy: mean `vec_od' `vec_ob' `vec_c' `vec_d'; 
  if (_b[`vec_ob']!=0 & _b[`vec_d']!=0) {;
 qui nlcom (_b[`vec_od']/_b[`vec_ob'])*(_b[`vec_c']/_b[`vec_d']), iterate(50000);

cap drop matrix _aa;
matrix _aa=r(b);
local incs = el(_aa,1,1);

cap drop matrix _vv;
matrix _vv=r(V);
 return scalar absc    = el(_aa,1,1);
 return scalar  absc_s  = el(_vv,1,1)^0.5;
  };
  
    if (_b[`vec_ob']==0 | _b[`vec_d']==0) {;

 return scalar absc    = 0;
 return scalar  absc_s  = 0;
  };
};



if  ("`type'" == "abs") {;
qui svy: ratio `vec_c'/`vec_d'; 
cap drop matrix _aa;
matrix _aa=e(b);
local incs = el(_aa,1,1);
cap drop matrix _vv;
matrix _vv=e(V);
local std = el(_vv,1,1)^0.5;
 return scalar absc    = el(_aa,1,1);
 return scalar  absc_s  = el(_vv,1,1)^0.5;
};
if  ("`type'" ~= "abs") {;
 qui svy: mean `vec_a' `vec_b'  `vec_c' `vec_d' `vec_od' `vec_ob'; 
 if (_b[`vec_d']!=0 & _b[`vec_b'] !=0 & _b[`vec_ob']!=0) {;
 qui nlcom (_b[`vec_c']/_b[`vec_d'])/(_b[`vec_a']/_b[`vec_b'])*(_b[`vec_od']/_b[`vec_ob']), iterate(50000);
cap drop matrix _aa;
matrix _aa=r(b);
local incs = el(_aa,1,1);
return scalar relc    = el(_aa,1,1);
cap drop matrix _vv;
matrix _vv=r(V);
local std = el(_vv,1,1)^0.5;
return scalar relc_s  = `std';
 };
 
  if (_b[`vec_d']==0 | _b[`vec_b'] ==0 | _b[`vec_ob']==0) {;

return scalar relc    = 0;
return scalar relc_s  = 0;
 };
 
};

if  ("`type'" == "abs") {;
 qui svy: mean `vec_a' `vec_b'  `vec_c' `vec_d' ; 
 qui nlcom (_b[`vec_c']/_b[`vec_d'])/(_b[`vec_a']/_b[`vec_b']), iterate(50000);
cap drop matrix _aa;
matrix _aa=r(b);
local incs = el(_aa,1,1);
return scalar relc    = el(_aa,1,1);
cap drop matrix _vv;
matrix _vv=r(V);
local std = el(_vv,1,1)^0.5;
return scalar relc_s  = `std';
};

qui svy: ratio `vec_a'/`vec_b'; 
return scalar gini    = `gini';
cap drop matrix _vv;
matrix _vv=e(V);
return scalar gini_s = el(_vv,1,1)^0.5;


//==================



sort `1' , stable;
tempvar smw smwy l1smwy ca;
qui gen `smw'  =sum(`fw');
qui gen `smwy' =sum(`1'*`fw');
qui gen `l1smwy'=0;
local mu=`smwy'[_N]/`smw'[_N];
local suma=`smw'[_N];
qui count;
qui replace `l1smwy' = `smwy'[_n-1] if _n >= 2;

qui gen `ca'=`mu'+`1'*((1.0/`smw'[_N])*(2.0*`smw'-`fw')-1.0) - (1.0/`smw'[_N])*(2.0*`l1smwy'+`fw'*`1'); 
qui sum `ca' [aw=`fw'], meanonly; 
local gini=`r(mean)'/(2.0*`mu');
if ("`type'"=="abs")  local gini=`r(mean)'/(2.0);
local xi = `r(mean)';
tempvar vec_aa vec_bb theta v1 v2 sv1 sv2;
qui count;

         
            local fx=0;
            gen `v1'=`fw'*`1';
            gen `v2'=`fw';
            gen `sv1'=sum(`v1');
            gen `sv2'=sum(`v2') ;
            qui replace `v1'=`sv1'[`r(N)']   in 1;
		qui replace `v2'=`sv2'[`r(N)']   in 1;

            qui replace `v1' = `sv1'[`r(N)']-`sv1'[_n-1] if _n >= 2;
qui replace `v2' = `sv2'[`r(N)']-`sv2'[_n-1] if _n >= 2;
           
            gen `theta'=`v1'-`v2'*`1';

           qui replace `theta' = `theta'*(2.0/`suma') in 1/l;
tempvar _cum;
qui gen double `_cum' = sum(`fw'*`1');
local fx = `fx' + `_cum'[_N];            
            local fx=`fx'/`suma';
            gen `vec_aa' = `hs'*((1.0)*`ca'+(`1'-`fx')+`theta'-(1.0)*(`xi'));
            if ("`type'" == "")    gen `vec_bb' =  2*`hs'*`1';
            if ("`type'" == "abs") gen `vec_bb' =  2*`hs';



//==================

qui svy: ratio `vec_aa'/`vec_bb'; 
cap drop matrix _aa;
matrix _aa=e(b);
local gik = el(_aa,1,1);
return scalar gik    = el(_aa,1,1);
cap drop matrix _vv;
matrix _vv=e(V);
local std = el(_vv,1,1)^0.5;
return scalar gik_s  = `std';

qui svy: ratio `vec_c'/`vec_aa'; 
cap drop matrix _aa;
matrix _aa=e(b);
local gic = el(_aa,1,1);
return scalar gic    = el(_aa,1,1);
cap drop matrix _vv;
matrix _vv=e(V);
local std = el(_vv,1,1)^0.5;
return scalar gic_s  = `std';

end;     







capture program drop diginisr;
program define diginisr, eclass;
version 9.2;
syntax varlist(min=1)[, HSize(varname)  HGroup(varname)  APPR(string) TYPE(string) CONF(string)
LEVEL(real 95) DEC(int 6) DSTE(int 1) 
XFIL(string) XSHE(string) XLAN(string) XTIT(string) MODREP(string) DGRA(int 0) SGRA(string) EGRA(string) GVAL(string) *
];
_dasp_gask, dgra(`dgra') sgra(`sgra') egra(`egra') types(1 2 3 4) `options';
local _gask = r(ask); local _gtype = r(type);
if (!inlist("`gval'", "", "legend", "graph")) {;
di as err "gval() must be legend or graph: where the values are written";
exit 198;
};



if ("`conf'"=="")          local conf="ts";
local ll=0;
if ("`type'"~="abs") local type="";

qui svyset ;
if ( "`r(settings)'"==", clear") qui svyset _n, vce(linearized);
if ("`appr'"=="") local appr="rao";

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
/* the rows of the table are added below, after the computed variables (DASP 3.10) */

tempvar totinc totince;
qui gen `totinc'=0;
qui gen `totince'=0;
forvalues k = 1/$indica {;
qui drop if ``k''==.;
qui replace `totinc' = `totinc' + ``k'';
tempvar mina s`k';
egen `mina'= min(``k'');
qui gen `s`k''= ``k''-`mina';
qui replace `totince' = `totince' + `s`k'';
local mins`k' = `mina'[1];
};

local smin = 0;
forvalues k = 1/$indica {; local smin = `smin' + `mins`k''; };
local k1=$indica+1;

tempvar _ths;

qui gen `_ths'=1;
if ( "`hsize'"!="") qui replace `_ths'=`hsize';

tempvar ww;
qui gen `ww' = `_ths';
if ("`hweight'"~="") qui replace `ww' = `_ths'*`hweight';
qui sum `totinc' [aw=`ww'], meanonly;
local mu = `r(mean)';

local ll=length("`1': `grlab`1''");
local component = "Variable";

qui count;
local mobs = 2*$indica+2;
if (`r(N)'< `mobs' ) qui set obs `mobs';
forvalues k = 1/$indica {; qui replace `MINS' = `mins`k'' in `k'; };




if ("`appr'"=="rao" | "`appr'"=="lay") {;

forvalues k = 1/$indica {;
local k1= (`k'-1)*2+1;
local k2= (`k'-1)*2+2;




qui replace `Variable' = "`k': ``k''" in `k1';
 diginis2 ``k'' , hweight(`hweight') rank(`totinc') hsize(`_ths') type(`type') ;
qui replace `INCS'         = `r(incs)'    in `k1';
qui replace `INCS'         = `r(incs_s)'  in `k2';
qui replace `CONC'         = `r(conc)'    in `k1';
qui replace `CONC'         = `r(conc_s)'  in `k2';

qui replace `ABSC'         = `r(absc)'    in `k1';
qui replace `ABSC'         = `r(absc_s)'  in `k2';
qui replace `RELC'         = `r(relc)'    in `k1';
qui replace `RELC'         = `r(relc_s)'  in `k2';

qui replace `GIC'         = `r(gic)'    in `k1';
qui replace `GIC'         = `r(gic_s)'  in `k2';
qui replace `GIK'         = `r(gik)'    in `k1';
qui replace `GIK'         = `r(gik_s)'  in `k2';

global gini = `r(gini)';
global ginis = `r(gini_s)';

};

local ka=`k1'+2;
local kb=`k1'+3;
qui replace `Variable'    = "Total" in `ka';
qui replace `INCS'         = 1      in `ka';
qui replace `INCS'         = 0      in `kb';

qui replace `GIC'         = 1    in `ka';
qui replace `GIC'         = 0   in `kb';
qui replace `GIK'         = $gini     in `ka';
qui replace `GIK'         = $ginis    in `kb';
qui replace `CONC'        = .    in `ka';
qui replace `CONC'        = .    in `kb';

qui replace `ABSC'         = $gini  in `ka';
qui replace `ABSC'         = $ginis in `kb';
qui replace `RELC'         = 1.0    in `ka';
qui replace `RELC'         = 0.0    in `kb';
};

if ("`appr'"=="ara") {;

qui diginis2 `s1' , hweight(`hweight') rank(`totinc') hsize(`_ths') type(`type');
global gini = `r(gini)';
forvalues k = 1/$indica {;
qui replace `Variable2' = "`k': ``k''" in `k';
diginis2 `s`k'' , hweight(`hweight') rank(`totince') hsize(`_ths') type(`type') ;

qui replace `VAEF'         = `r(absc)'      in `k';
qui replace `COEF'         = -(`MINS'[`k']/`mu')*`r(gini)'    in `k';
qui replace `ABSC'         = (`VAEF'[`k']+`COEF'[`k']) in `k';
qui replace `RELC'         = `ABSC'[`k']/$gini    in `k';
global ginie = `r(gini)';
};

local k1=$indica+1;

qui replace `Variable2' = "Total" in `k1';
qui replace `MINS'         = `smin'   in `k1';
qui replace `VAEF'         = $ginie      in `k1';
qui replace `COEF'         = -(`smin'/`mu')*`r(gini)'   in `k1';
qui replace `ABSC'         = $gini in `k1';
qui replace `RELC'         = 1.0   in `k1';

};

local ll=`ll'+10;





if ("`appr'" == "lay") {;
	tempname table;
	_dasp_tab new, col(6) group(`hgroup') level(`level');
	_dasp_tab width |`ll'|16 16 16 16 16 |;
	_dasp_tab strcolor . . . yellow . .  ;
	_dasp_tab numcolor yellow yellow yellow . yellow yellow ;
	_dasp_tab numfmt %16.0g  %16.`dec'f  %16.`dec'f %16.`dec'f %16.`dec'f  %16.`dec'f  ;
	di _n as text "{col 4} Decomposition of the Gini Index by Income Sources: Lerman & Yitzhaki (1985) Approach.";
       if ("`hsize'"!="")   di as text     "{col 5}Household size  :  `hsize'";
       if ("`hweight'"!="") di as text     "{col 5}Sampling weight :  `hweight'";
	_dasp_tab sep, top;
	_dasp_tab titles "Sources  "  "Income   "   "Gini         "          "Gini   "   "  Absolute  " "  Relative  " ;
	_dasp_tab titles "         "  "Share    "   "Correlation  "          "Index  "   "Contribution" "Contribution" ;
      _dasp_tab titles "         "  "(S_k)    "   "(R_k)        "          "(G_k)  "   "(S_k*R_k*G_k) " "(S_k*R_k*G_k/G)" ;
	_dasp_tab sep, mid;
	local nalt = "ddd";
	forvalues i=1/`k2'{;
        
             if (`i'/2!=round(`i'/2)) _dasp_tab numcolor white yellow yellow  yellow yellow  yellow ;
             if !(`i'/2!=round(`i'/2)) _dasp_tab numcolor white green green  green  green  green   ;
		  if (`dste'==1 | (`i'/2!=round(`i'/2))) _dasp_tab row `Variable'[`i'] `INCS'[`i'] `GIC'[`i'] `GIK'[`i'] `ABSC'[`i'] `RELC'[`i'];	        
              };
                     
  _dasp_tab sep, mid;
_dasp_tab numcolor white yellow yellow  yellow yellow yellow  ;
_dasp_tab row  "Total"  1   "---" "---" $gini   1.0;
if (`dste'==1){;
_dasp_tab numcolor white green   green green green  green  ;
_dasp_tab row " " 0   "---"    "---"   $ginis   0.0;
};
	_dasp_tab sep,bot;
	
	tempname  Variableo;
qui gen  `Variableo'=`Variable';
};




if ("`appr'" == "rao") {;
 if ("`type'" ~= "abs") {;
	tempname table;
	_dasp_tab new, col(5) group(`hgroup') level(`level');
	_dasp_tab width |`ll'|16 16 16 16 |;
	_dasp_tab strcolor . . . yellow .  ;
	_dasp_tab numcolor yellow yellow yellow . yellow ;
	_dasp_tab numfmt %16.0g  %16.`dec'f  %16.`dec'f %16.`dec'f %16.`dec'f ;
	di _n as text "{col 4} Decomposition of the Gini Index by Income Sources: Rao's (1969) Approach.";
       if ("`hsize'"!="")   di as text     "{col 5}Household size  :  `hsize'";
       if ("`hweight'"!="") di as text     "{col 5}Sampling weight :  `hweight'";
	_dasp_tab sep, top;
	_dasp_tab titles "Sources  "  "Income   "   "Concentration"  "  Absolute  " "  Relative  " ;
	_dasp_tab titles "         "  " Share   "   " Index       "  "Contribution" "Contribution" ;
	_dasp_tab sep, mid;
	local nalt = "ddd";
	forvalues i=1/`k2'{;
        
             if (`i'/2!=round(`i'/2)) _dasp_tab numcolor white yellow yellow  yellow  yellow ;
             if !(`i'/2!=round(`i'/2)) _dasp_tab numcolor white green green  green  green  ;
		  if (`dste'==1 | (`i'/2!=round(`i'/2))) _dasp_tab row `Variable'[`i'] `INCS'[`i']  `CONC'[`i'] `ABSC'[`i'] `RELC'[`i'];	        
              };
                     
  _dasp_tab sep, mid;
_dasp_tab numcolor white yellow yellow  yellow yellow  ;
_dasp_tab row  "Total" 1   "---" $gini   1.0;
if (`dste'==1){;
_dasp_tab numcolor white green   green green green  ;
_dasp_tab row " " 0   "---" $ginis   0.0;
};
	_dasp_tab sep,bot;
};

 if ("`type'" == "abs") {;
	tempname table;
	_dasp_tab new, col(4) group(`hgroup') level(`level');
	_dasp_tab width |`ll'|16 16 16  |;
	_dasp_tab strcolor . . . yellow   ;
	_dasp_tab numcolor yellow yellow yellow .  ;
	_dasp_tab numfmt %16.0g  %16.`dec'f  %16.`dec'f %16.`dec'f ;
	di _n as text "{col 4} Decomposition of the Gini Index by Income Sources: Rao's (1969) Approach.";
       if ("`hsize'"!="")   di as text     "{col 5}Household size  :  `hsize'";
       if ("`hweight'"!="") di as text     "{col 5}Sampling weight :  `hweight'";
	_dasp_tab sep, top;
	_dasp_tab titles "Sources  "    "Concentration"  "  Absolute  " "  Relative  " ;
	_dasp_tab titles "         "    " Index       "  "Contribution" "Contribution" ;
	_dasp_tab sep, mid;
	local nalt = "ddd";
	forvalues i=1/`k2'{;
        
             if (`i'/2!=round(`i'/2)) _dasp_tab numcolor  white yellow yellow  yellow   ;
             if !(`i'/2!=round(`i'/2)) _dasp_tab numcolor white green green  green    ;
		  if (`dste'==1 | (`i'/2!=round(`i'/2))) _dasp_tab row `Variable'[`i']   `CONC'[`i'] `ABSC'[`i'] `RELC'[`i'];	        
              };
                     
  _dasp_tab sep, mid;
_dasp_tab numcolor white yellow yellow  yellow   ;
_dasp_tab row  "Total" $gini  $gini   1.0;
if (`dste'==1){;
_dasp_tab numcolor white green   green green   ;
_dasp_tab row " " $ginis  $ginis   0.0;
};
	_dasp_tab sep,bot;
};

tempname  Variableo;
qui gen  `Variableo'=`Variable';

};


if ("`appr'" == "ara") {; 

tempname table;
	_dasp_tab new, col(6) group(`hgroup') level(`level');
	_dasp_tab width |`ll'|16 16 16 16 16|;
	_dasp_tab strcolor . . . yellow   yellow yellow ;
	_dasp_tab numcolor yellow yellow yellow .  . .;
	_dasp_tab numfmt %16.0g  %16.`dec'f  %16.`dec'f %16.`dec'f %16.`dec'f %16.`dec'f;
	di _n as text "{col 4} Decomposition of the Gini Index by Income Sources: Araar's (2006) Approach.";
       if ("`hsize'"!="")   di as text     "{col 5}Household size  :  `hsize'";
       if ("`hweight'"!="") di as text     "{col 5}Sampling weight :  `hweight'";
	_dasp_tab sep, top;
	_dasp_tab titles "Sources  "  " Min. Income   "   "  Variation  "  "  Constant  " "  Absolute  " "  Relative  " ;
	_dasp_tab titles "         "  " Source           "   "Effect   "  "Effect   " "Contribution" "Contribution" ;
	_dasp_tab sep, mid;
	local nalt = "ddd";
	forvalues i=1/$indica{;
             _dasp_tab numcolor white yellow yellow  yellow  yellow yellow;
		 _dasp_tab row `Variable2'[`i'] `MINS'[`i']  `VAEF'[`i'] `COEF'[`i'] `ABSC'[`i'] `RELC'[`i'];	        
              };
                     
  _dasp_tab sep, mid;
_dasp_tab numcolor white yellow yellow  yellow   yellow yellow ;
_dasp_tab row  "Total" `MINS'[$indica+1]   `VAEF'[$indica+1] `COEF'[$indica+1] `ABSC'[$indica+1] `RELC'[$indica+1] ;


_dasp_tab sep,bot;

tempname  Variableo;
qui gen  `Variableo'=`Variable2';

};


local _gv = cond("`type'" == "abs", strtrim(string($gini, "%12.1fc")), strtrim(string($gini, "%6.3f")));
local _gi = cond("`type'" == "abs", "Absolute Gini", "Gini index");
if ("`appr'" == "ara") {;
if (`_gask') _dasp_gpart, type(`_gtype') gval(`gval') n($indica) rel(`RELC') names(`Variable2') iname("`_gi'") value("`_gv'") sgra(`sgra') egra(`egra') gopts(`options');
};
else {;
if (`_gask') _dasp_gpart, type(`_gtype') gval(`gval') n($indica) step(2) rel(`RELC') names(`Variable') `=cond("`type'" == "abs", "", "share(`INCS')")' sname("Share of the income") iname("`_gi'") value("`_gv'") sgra(`sgra') egra(`egra') gopts(`options');
};

local rnam;

forvalues k=1/$indica {;
                local tnv:var label ``k'';
if ("`tnv'"=="")  local tnv ="``k''";
                local rnam `"`rnam' "`tnv'""';
if (`dste'~=0 ) local rnam `"`rnam' " ""';
};
local rnam `"`rnam' "Total""';
local rnam `"`rnam' " ""';
global rnam `"`rnam'"';




if ("`appr'"~="ara") {;
local lng = ($indica*2+2);
qui keep in 1/`lng';
if (`dste'==0 ) {;
local bf=`lng'/2+1;
forvalues j=2(1)`bf'{;
qui drop in `j';
};
};


};

if ("`appr'"=="ara") {;
local lng = $indica+1;
qui keep in 1/`lng';
local dste=0;
};



tempname zz;

if ("`appr'" == "lay") mkmat	`INCS' `GIC' `GIK' `ABSC' `RELC',	matrix(`zz');

if ("`appr'" == "rao") mkmat	`INCS'   `CONC' `ABSC' `RELC',	matrix(`zz');

if ("`appr'" == "ara") mkmat	`MINS' `VAEF' `COEF' `ABSC' `RELC',	matrix(`zz');




local cnam;

if ("`appr'" != "ara" & "`xlan'"~="fr")   local cnam `"`cnam' "Income share""';
if ("`appr'" != "ara" & "`xlan'"=="fr")   local cnam `"`cnam' "Proportion du revenu total""';

if ("`appr'" == "ara" & "`xlan'"~="fr")  {;
local cnam `"`cnam' "Min. income source""';
local cnam `"`cnam' "Variation effect""';
local cnam `"`cnam' "Constant effect""';
};
if ("`appr'" == "ara" & "`xlan'"=="fr")   {;
local cnam `"`cnam' "Min. de la composante""';
local cnam `"`cnam' "Effet de variation""';
local cnam `"`cnam' "Effet de constante""';
};


if ("`appr'" == "rao" & "`xlan'"~="fr")  {;
local cnam `"`cnam' "Concentration index""';
};
if ("`appr'" == "rao" & "`xlan'"=="fr")   {;
local cnam `"`cnam' "Indice de concentration""';
};

if ("`appr'" == "lay" & "`xlan'"~="fr")  {;
local cnam `"`cnam' "Gini correlation""';
local cnam `"`cnam' "Gini index""';

};
if ("`appr'" == "lay" & "`xlan'"=="fr")   {;
local cnam `"`cnam' "Corrlation de Gini""';
local cnam `"`cnam' "Indice de Gini""';

};



if ("`xlan'"~="fr")  local cnam `"`cnam' "Absolute contribution""';

if ("`xlan'"~="fr")  local cnam `"`cnam' "Relative contribution""';

global cnam `"`cnam'"';

if ("`xtit'"=="")    local xtit = "Table ##: Decomposition of the Gini index by income sources";
if ("`xtit'"~="")    local xtit = "`xtit'";

if ("`appr'" == "rao") local note2 = "Decomposition with Rao's approach (1969).";
if ("`appr'" == "lay") local note2 = "Decomposition with Lerman and Yitzhaki's approach (1985).";
if ("`appr'" == "ara") local note2 = "Decomposition with Araar's approach (2006).";


/*
if ("`xfil'" ~="") {;
mk_xtab_m1 `1' ,  matn(`zz') dec(`dec') xfil(`xfil') xshe(`xshe') xtit(`xtit') xlan(`xlan') dste(`dste') note(`note2');
};

*/


if ("`xfil'" ~="") {;

local rnamn ="";
local lng1 = `lng'-1;
local pass = 2 ;
if `dste'~=1 local pass = 1 ;
forvalues i=1(`pass')`lng'  {;
local temn= `Variableo'[`i'];
if (`i'!=`lng1' & `dste'==1)                local rnamn `rnamn'  `temn' @ @  ;
if (`i'!=`lng1' & `dste'!=1)                local rnamn `rnamn'  `temn' @  ;
if (`i'==`lng1' | `i'==`lng')               local rnamn `rnamn'  `temn'       ;

};

global rnamn `"`rnamn'"';


local cnamn `index' @ ; 
                     local cnamn `cnamn' Income share  @;
if ("`xlan'"~="fr")  local cnamn `cnamn' Absolute contribution @;
if ("`xlan'"~="fr")  local cnamn `cnamn' Relative contribution @;
global cnamn `cnamn';




local cnamn;

if ("`appr'" != "ara" & "`xlan'"~="fr")   local cnamn `cnamn' Income share @ ;

if ("`appr'" == "ara" & "`xlan'"~="fr")  {;
local cnamn `cnamn' Min. income source  @;
local cnamn `cnamn' Variation effect  @;
local cnamn `cnamn' Constant effect  @;
};



if ("`appr'" == "rao" & "`xlan'"~="fr")  {;
local cnamn `cnamn' Concentration index  @;
};


if ("`appr'" == "lay" & "`xlan'"~="fr")  {;
local cnamn `cnamn' Gini correlation  @;
local cnamn `cnamn' Gini index  @;
};



if ("`xlan'"~="fr")  local cnamn `cnamn' Absolute contribution  @;
if ("`xlan'"~="fr")  local cnamn `cnamn' Relative contribution ;
global cnamn `cnamn';


tokenize "`xfil'" ,  parse(".");
local xfil = "`1'";
 mk_xls `1' ,  matn(`zz') dec(`dec')   etitle(`xtit') xlan(`xlan') dste(`dste')  fexcel(`xfil') esheet(`xshe') fcname(Income sources) modrep(`modrep') note2(`note2');
 
};





cap ereturn clear;
restore;
end;



