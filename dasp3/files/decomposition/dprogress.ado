/*************************************************************************/
/* DASP  : Distributive Analysis Stata Package  (version 2.4)            */
/*************************************************************************/
/* Conceived and programmed by Dr. Araar Abdelkrim  (2006-2012)          */
/* Universite Laval, Quebec, Canada                                      */
/* email : Araar.Abdelkrim@ecn.ulaval.ca                                            */
/* Phone : 1 418 656 7507                                                */
/*************************************************************************/


#delim ;
cap program drop dprogress2;  
program define dprogress2, rclass ;    
version 9.2;         
syntax varlist (min=3 max=3) [, HSize(varname) HWeight(varname)  HGroup(varname)  GNumber(int -1) TYPE(string) ];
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


sort `1' , stable;
tempvar smw smwy1 l1smwy1 ca1;
tempvar smw smwy2 l1smwy2 ca2;
tempvar smw smwy3 l1smwy3 ca3;
qui gen `smw'  =sum(`fw');

qui gen `smwy1' =sum(`1'*`fw');
qui gen `l1smwy1'=0;
local mu=`smwy1'[_N]/`smw'[_N];

qui gen  `smwy2' =sum(`2'*`fw');
qui gen `l1smwy2'=0;
local muk=`smwy2'[_N]/`smw'[_N];

qui gen  `smwy3' =sum(`3'*`fw');
qui gen `l1smwy3'=0;
local mukt=`smwy3'[_N]/`smw'[_N];

local suma=`smw'[_N];
qui count;
qui replace `l1smwy1' = `smwy1'[_n-1] if _n >= 2;
qui replace `l1smwy2' = `smwy2'[_n-1] if _n >= 2;
qui replace `l1smwy3' = `smwy3'[_n-1] if _n >= 2;
dis " `muk' `mukt'  " ;
qui gen `ca1'=`mu'  + `1'*((1.0/`smw'[_N])*(2.0*`smw'-`fw')-1.0) - (1.0/`smw'[_N])*(2.0*`l1smwy1'+`fw'*`1'); 
qui gen `ca2'=`muk' + `2'*((1.0/`smw'[_N])*(2.0*`smw'-`fw')-1.0) - (1.0/`smw'[_N])*(2.0*`l1smwy2'+`fw'*`2'); 
qui gen `ca3'=`mukt'+ `3'*((1.0/`smw'[_N])*(2.0*`smw'-`fw')-1.0) - (1.0/`smw'[_N])*(2.0*`l1smwy3'+`fw'*`3');
qui sum `ca1' [aw=`fw'], meanonly; 
local gini=`r(mean)'/(2.0*`mu');
local xi1 = `r(mean)';

qui sum `ca2' [aw=`fw'], meanonly; 
local conc=`r(mean)'/(2.0*`muk');
local xi2 = `r(mean)';

qui sum `ca3' [aw=`fw'], meanonly; 
local ctax=`r(mean)'/(2.0*`mukt');
local xi3 = `r(mean)';


tempvar vec_a1 vec_b1 vec_c1  vec_ob1 theta1 v11 v12 sv11 sv12;
tempvar vec_a2 vec_b2 vec_c2  vec_ob2 theta2 v21 v22 sv21 sv22;
tempvar vec_a3 vec_b3 vec_c3  vec_ob3 theta3 v31 v32 sv31 sv32;
qui count;

         
            local fx1=0;
			local fx2=0;
			local fx3=0;
            gen `v11'=`fw'*`1';
			gen `v21'=`fw'*`2';
			gen `v31'=`fw'*`3';
			
            gen `v12'=`fw';
			gen `v22'=`fw';
			gen `v32'=`fw';
			
            gen `sv11'=sum(`v11');
			gen `sv21'=sum(`v21');
			gen `sv31'=sum(`v31');
			
            gen `sv12'=sum(`v12') ;
			gen `sv22'=sum(`v22') ;
			gen `sv32'=sum(`v32') ;
			 
            qui replace `v11'=`sv11'[`r(N)']   in 1;
			qui replace `v21'=`sv21'[`r(N)']   in 1;
			qui replace `v31'=`sv31'[`r(N)']   in 1;
			
            qui replace `v12'=`sv12'[`r(N)']   in 1;
            qui replace `v22'=`sv22'[`r(N)']   in 1;
			qui replace `v32'=`sv32'[`r(N)']   in 1;

           
            qui replace `v11'=`sv11'[`r(N)']-`sv11'[_n-1]   in  2/`r(N)';
			qui replace `v21'=`sv21'[`r(N)']-`sv21'[_n-1]   in  2/`r(N)';
			qui replace `v31'=`sv31'[`r(N)']-`sv31'[_n-1]   in  2/`r(N)';
			
			
            qui replace `v12'=`sv12'[`r(N)']-`sv12'[_n-1]   in  2/`r(N)';
            qui replace `v22'=`sv22'[`r(N)']-`sv22'[_n-1]   in  2/`r(N)';
			qui replace `v32'=`sv32'[`r(N)']-`sv32'[_n-1]   in  2/`r(N)';
            
           
            gen `theta1'=`v11'-`v12'*`1';
			gen `theta2'=`v21'-`v22'*`2';
			gen `theta3'=`v31'-`v32'*`3';

       
		       forvalues j=1/3 {;
                qui replace `theta`j''=`theta`j''*(2.0/`suma')  ;
				tempvar fxvar`j';
                qui gen `fxvar`j''=sum(`fw'*``j'');
                 local fx`j' = `fxvar`j''[`=_N']/`suma';
				

			   };
            
			
			
	
			
            gen `vec_a1' = `hs'*((1.0)*`ca1'+(`1'-`fx1')+`theta1'-(1.0)*(`xi1'));
			gen `vec_a2' = `hs'*((1.0)*`ca2'+(`2'-`fx2')+`theta2'-(1.0)*(`xi2'));
			gen `vec_a3' = `hs'*((1.0)*`ca3'+(`3'-`fx3')+`theta3'-(1.0)*(`xi3'));
			
            gen `vec_b1' =  2*`hs'*`1';
			gen `vec_b2' =  2*`hs'*`2';
			gen `vec_b3' =  2*`hs'*`3';




 

svy: ratio `vec_a1'/`vec_b1'; 
cap drop matrix _vv;
matrix _vv=e(V);
local std = el(_vv,1,1)^0.5;
return scalar gini  = `gini';
return scalar sgini  = `std';


svy: ratio `vec_a2'/`vec_b2'; 
cap drop matrix _vv;
matrix _vv=e(V);
local std = el(_vv,1,1)^0.5;
return scalar  conc   = `conc';
return scalar sconc  = `std';

svy: ratio `vec_b2'/`vec_b3';
cap drop matrix _aa;
matrix _aa=e(b);
local share = el(_aa,1,1); 
cap drop matrix _vv;
matrix _vv=e(V);
local sshare = el(_vv,1,1)^0.5;
return scalar  share   = `share';
return scalar sshare = `sshare';

qui svy: mean `vec_a1' `vec_b1' `vec_a3' `vec_b3'  ;
nlcom  (_b[`vec_a3']/_b[`vec_b3'] - _b[`vec_a1']/_b[`vec_b1']), iterate(10000) post ;
cap drop matrix _aa;
matrix _aa=e(b);
local prog = el(_aa,1,1);
return scalar prog    = `prog' ;
matrix _vv=e(V);
local std = el(_vv,1,1)^0.5;
return scalar sprog  = `std';


qui svy: mean `vec_a1' `vec_b1' `vec_a2' `vec_b2'  `vec_a3' `vec_b3'  ;
qui nlcom  (_b[`vec_b2']/_b[`vec_b3'])*(_b[`vec_a2']/_b[`vec_b2'] - _b[`vec_a1']/_b[`vec_b1']), iterate(10000) post;
cap drop matrix _aa;
matrix _aa=e(b);
local acont = el(_aa,1,1);
return scalar acont    = el(_aa,1,1);
matrix _vv=e(V);
local std = el(_vv,1,1)^0.5;
return scalar sacont  = `std';



svy: mean `vec_a1' `vec_b1' `vec_a2' `vec_b2'  `vec_a3' `vec_b3'  ;
qui nlcom  (_b[`vec_b2']/_b[`vec_b3'])*(_b[`vec_a2']/_b[`vec_b2'] - _b[`vec_a1']/_b[`vec_b1']) / (_b[`vec_a3']/_b[`vec_b3'] - _b[`vec_a1']/_b[`vec_b1']), iterate(10000) post;
cap drop matrix _aa;
matrix _aa=e(b);
local rcont = el(_aa,1,1);
return scalar rcont    = el(_aa,1,1);
matrix _vv=e(V);
local std = el(_vv,1,1)^0.5;
return scalar srcont  = `std';

end ;



capture program drop dprogress;
program define dprogress, eclass;
version 9.2;
/* the estimates of the user (e()) are put aside: given back at the end, unless the command leaves its own; the tables drawn are kept for e() */
local _full0 `"`0'"';
tempname _ue;
_estimates hold `_ue', restore nullok;
global dasp_hold "`_ue'";
_dasp_tab keep;
syntax varlist(min=1)[, HSize(varname)    GROSSINC(varname) TYPE(string) CONF(string)
LEVEL(real 95) DEC(int 4) DSTE(int 1) 
XFIL(string) XSHE(string) XLAN(string) XTIT(string) MODREP(string) DGRA(int 0) SGRA(string) EGRA(string) *
];/* options of earlier versions that did nothing: refused */
foreach _o in hgroup {;
	if regexm(lower(`" `options' "'), "[ ]`_o'([(]|[ ])") {;
		di as error "option `_o'() not allowed";
		exit 198;
	};
};

if ("`grossinc'"=="") {;
di as err "option grossinc() is required: the variable of the gross income";
exit 198;
};
_dasp_gask, dgra(`dgra') sgra(`sgra') egra(`egra') types(1) `options';
local _gask = r(ask);
/* the observations with a missing value are left out, with a warning; the command then runs on the others */
qui _dasp_left `varlist' `hsize' `grossinc' `hgroup', count;
if (r(N) > 0) {;
preserve;
_dasp_left `varlist' `hsize' `grossinc' `hgroup';
dprogress `0';
capture _estimates drop `_ue';
exit;
};
if ("`hgroup'"!="") _dasp_hgnum `hgroup';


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

tempvar Variable Variable2 INCS  GINI CONC  ABSC  RELC;
qui gen `Variable'="";
qui gen `Variable2'="";
qui gen `INCS'=0;
qui gen `CONC'=0;
qui gen `GINI'=0;
qui gen `ABSC'=0;
qui gen `RELC'=0;



tempvar MINS  VAEF  COEF ;
qui gen `MINS'=0;
qui gen `VAEF'=0;
qui gen `COEF'=0;


qui count;
local minobs=$indica+2;
if (`r(N)'<`minobs') qui set obs `minobs'; 

tempvar tottax;
qui gen `tottax'=0;
forvalues k = 1/$indica {;
qui drop if ``k''==.;
qui replace `tottax' = `tottax' + ``k'';
};

qui sum `MINS';
local k1=$indica+1;
local smin  = `r(sum)';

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



local ll=`ll'+10;
//set trace on;
forvalues k = 1/$indica {;
local k1= (`k'-1)*2+1;

local lvvar:var label ``k'';
                     qui replace `Variable' = "`k': ``k''"   in `k1';
if ("`lvvar'" ~= "") qui replace `Variable' = "`k': `lvvar'" in `k1';
local ts = `Variable'[`k1'] ;
local ns = strlen("`ts'")+2;
local ll = max(`ll',`ns' );
};



forvalues k = 1/$indica {;
local k1= (`k'-1)*2+1;
local k2= (`k'-1)*2+2;



qui  dprogress2 `grossinc' ``k'' `tottax' , hweight(`hweight')  hsize(`_ths') type(`type') ;



qui replace `INCS'         = `r(share)'*100    in `k1';
qui replace `INCS'         = `r(sshare)'*100   in `k2';

qui replace `GINI'          = `r(gini)'    in `k1';
qui replace `GINI'          = `r(sgini)'  in `k2';

qui replace `CONC'         = `r(conc)'    in `k1';
qui replace `CONC'         = `r(sconc)'  in `k2';

qui replace `ABSC'         = `r(acont)'    in `k1';
qui replace `ABSC'         = `r(sacont)'   in `k2';
qui replace `RELC'         = `r(rcont)'*100    in `k1';
qui replace `RELC'         = `r(srcont)'*100  in `k2';

};

local ka=`k1'+2;
local kb=`k1'+3;
qui replace `Variable'    = "Total" in `ka';
qui replace `INCS'         = 100      in `ka';
qui replace `INCS'         = 0      in `kb';

qui replace `GINI'         = `r(gini)'        in `ka';
qui replace `GINI'         = `r(sgini)'       in `kb';


qui replace `ABSC'         =  r(prog)  in `ka';
qui replace `ABSC'         =  r(sprog) in `kb';
qui replace `RELC'         = 100.0    in `ka';
qui replace `RELC'         = 0.0    in `kb';
qui  dprogress2 `grossinc' `tottax' `tottax' , hweight(`hweight')  hsize(`_ths') type(`type') ;
qui replace `CONC'        = r(conc)    in `ka';
qui replace `CONC'        = r(sconc)   in `kb';





        tempname table;
        _dasp_tab new, col(6) group(`hgroup') level(`level');
        _dasp_tab width |`ll'|16 16 16 16 16 |;
        _dasp_tab strcolor . . . yellow . .  ;
        _dasp_tab numcolor yellow yellow yellow . yellow yellow ;;
        _dasp_tab numfmt %16.0g  %16.2f  %16.`dec'f %16.`dec'f %16.`dec'f %16.2f ;
        di _n as text "{col 4} Decomposition of the Kakwani progressivity index by tax sources.";
       if ("`hsize'"!="")   di as text     "{col 5}Household size  :  `hsize'";
       if ("`hweight'"!="") di as text     "{col 5}Sampling weight :  `hweight'";
        _dasp_tab sep, top;
        _dasp_tab titles "Sources  "  "Tax   "   "Gini"   "Concentration"  "  Absolute  " "  Relative  " ;
        _dasp_tab titles "         "  " Share   "   "Index" " Index       "     "Contribution" "Contribution" ;
        _dasp_tab sep, mid;
        local nalt = "ddd";
        forvalues i=1/`k2'{;
        
             if (`i'/2!=round(`i'/2)) _dasp_tab numcolor white yellow yellow  yellow  yellow yellow ;
             if !(`i'/2!=round(`i'/2)) _dasp_tab numcolor white green green  green  green green ;
                  if (`dste'==1 | (`i'/2!=round(`i'/2))) _dasp_tab row `Variable'[`i'] `INCS'[`i']  `GINI'[`i'] `CONC'[`i'] `ABSC'[`i'] `RELC'[`i'];         
              };
                     
  _dasp_tab sep, mid;
_dasp_tab numcolor white yellow yellow  yellow yellow  yellow;
_dasp_tab row  "Total" `INCS'[`ka']  `GINI'[`ka'] `CONC'[`ka'] `ABSC'[`ka'] `RELC'[`ka'];
if (`dste'==1){;
_dasp_tab numcolor white green   green green green green ;
_dasp_tab row " " `INCS'[`kb']  `GINI'[`kb'] `CONC'[`kb'] `ABSC'[`kb'] `RELC'[`kb'];
};
        _dasp_tab sep,bot;
if (`_gask') _dasp_gpart, type(1) histonly n($indica) step(2) rel(`ABSC') names(`Variable') xt("Contribution to the Kakwani index") vfmt("%7.3f") sgra(`sgra') egra(`egra') gopts(`options');

		
		/******/
		


tempname zz;
local k22 = `k2'+2;
tempvar RELCX ;
qui gen `RELCX'= `RELC'/100;
mkmat	`INCS' `GINI' `CONC' `ABSC' `RELCX' in 1/`k22' ,	matrix(`zz');




local lng = ($indica*2+2);
qui keep in 1/`lng';
if (`dste'==0 ) {;
local bf=`lng'/2+1;
forvalues j=2(1)`bf'{;
qui drop in `j';
};
};



local cnam;

if ("`xlan'"~="fr") {;

local cnam `"`cnam' "Tax Share""';

  local cnam `"`cnam' "Gini Index""';

if ("`xlan'"~="fr")  local cnam `"`cnam' "Concentration Index""';

if ("`xlan'"~="fr")  local cnam `"`cnam' "Absolute contribution""';

if ("`xlan'"~="fr")  local cnam `"`cnam' "Relative contribution""';



if ("`xtit'"=="")    local xtit = "Table ##: Decomposition of the Progressivity Kakwani Index by Tax Sources";
};

if ("`xlan'"=="fr") {;

local cnam `"`cnam' "Proportions de la taxe""';

  local cnam `"`cnam' "Indice de  Gini""';

if ("`xlan'"~="fr")  local cnam `"`cnam' "Indice de concentration""';

if ("`xlan'"~="fr")  local cnam `"`cnam' "Contribution absolue""';

if ("`xlan'"~="fr")  local cnam `"`cnam' "Contribution relative""';



if ("`xtit'"=="")    local xtit = "Tableau ##: Décomposition de l'indice de progressivité de Kakwani par source de taxes";
};
global cnam `"`cnam'"';
if ("`xtit'"~="")    local xtit = "`xtit'";







if ("`xfil'" ~="") {;

local rnamn ="";
local lng1 = `lng'-1;
local pass = 2 ;
if `dste'~=1 local pass = 1 ;
forvalues i=1(`pass')`lng'  {;
local temn= `Variable'[`i'];
if (`i'!=`lng1' & `dste'==1)                local rnamn `rnamn'  `temn' @ @  ;
if (`i'!=`lng1' & `dste'!=1)                local rnamn `rnamn'  `temn' @  ;
if (`i'==`lng1' | `i'==`lng')               local rnamn `rnamn'  `temn'       ;

};

global rnamn `"`rnamn'"';


local cnamn `index' @ ;                      local cnamn `cnamn' Tax share  @;
local cnamn `cnamn' Gini Index  @;
local cnamn `cnamn' Concentration Index @;
local cnamn `cnamn' Absolute contribution @;
local cnamn `cnamn' Relative contribution @;
global cnamn `cnamn';



global cnamn `cnamn';


tokenize "`xfil'" ,  parse(".");
local xfil = "`1'";
 mk_xls `1' ,  matn(`zz') dec(`dec')   etitle(`xtit') xlan(`xlan') dste(`dste')  fexcel(`xfil') esheet(`xshe') fcname(Income sources) modrep(`modrep') note2(`note2');
 
};



		

cap ereturn clear;
restore;
/* the estimates of the tables, in e() */
_dasp_epost dprogress, tables title(`"dprogress"') cmdline(`"dprogress `_full0'"');
end;
