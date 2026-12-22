/*************************************************************************/
/* DASP  : Distributive Analysis Stata Package  (version 2.3)            */
/*************************************************************************/
/* Conceived and programmed by Dr. Araar Abdelkrim   (2006-2012)          */
/* Universite Laval, Quebec, Canada                                      */
/* email : aabd@ecn.ulaval.ca                                            */
/* Phone : 1 418 656 7507                                                */
/*************************************************************************/
/* module  : dmdafs                                                      */            
/*************************************************************************/
#delim ;
capture program drop dmdafsaf;
program define dmdafsaf, rclass;
version 9.2;
syntax varlist [,  FWeight(string) 
nembarg(int 1) 
dec(int 3) 
ALPHA(real 1)
PL1(real 0)  PL2(real 0) PL3(real 0) PL4(real 0) PL5(real 0) PL6(real 0) PL7(real 0)  PL8(real 0) PL9(real 0) PL10(real 0) 
W1(real 1)   W2(real 1)  W3(real 1)  W4(real 1)  W5(real 1)  W6(real 1) W7(real 1)   W8(real 1)  W9(real 1)  W10(real 1)  
ALPHA(real 1)  DCUT(real 0.5) 
CONF(string)
LEVEL(real 95) 
];

preserve;
tokenize `varlist';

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

qui replace    `num00' = `indp';
qui replace    `num0'  = `indt0'*`indp';
qui replace    `num1'  = `indt1'*`indp';
qui replace    `num2'  = `indt2'*`indp';


qui sum `num00' [aw= `fweight'] ,  meanonly; local nom1  = r(mean); 
qui sum `num0'  [aw= `fweight']  , meanonly; local nom2  = r(mean); 
qui sum `num1'  [aw= `fweight'] ,  meanonly;  local nom3  = r(mean); 
qui sum `num2'  [aw= `fweight'] ,  meanonly;  local nom4  = r(mean); 



return scalar est_H0  = `nom1'  ;
return scalar est_M0  = `nom2'  ;
return scalar est_M1  = `nom3'  ;
return scalar est_M2  = `nom4'  ;


end;





capture program drop dmdafs;
program define dmdafs, eclass;
version 9.2;
/* the estimates of the user (e()) are put aside: given back at the end, unless the command leaves its own; the tables drawn are kept for e() */
local _full0 `"`0'"';
tempname _ue;
_estimates hold `_ue', restore nullok;
global dasp_hold "`_ue'";
_dasp_tab keep;
syntax varlist(min=1)[,  
HSize(varname)
dec(int 3)
PL1(real 0)  PL2(real 0) PL3(real 0) PL4(real 0) PL5(real 0) PL6(real 0) PL7(real 0)  PL8(real 0) PL9(real 0) PL10(real 0) 
W1(real 1)   W2(real 1)  W3(real 1)  W4(real 1)  W5(real 1)  W6(real 1) W7(real 1)   W8(real 1)  W9(real 1)  W10(real 1) 
DCUT(real 0.5) 
XFIL(string)  XLAN(string) XTIT1(string) XTIT2(string) XTIT3(string) XTIT4(string) MODREP(string)
DGRA(int 0) SGRA(string) EGRA(string) *];/* options of earlier versions that did nothing: refused */
foreach _o in xshe {;
	if regexm(lower(`" `options' "'), "[ ]`_o'([(]|[ ])") {;
		di as error "option `_o'() not allowed";
		exit 198;
	};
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
qui _dasp_left `varlist' `hsize', count;
if (r(N) > 0) {;
preserve;
_dasp_left `varlist' `hsize';
dmdafs `0';
capture _estimates drop `_ue';
exit;
};

forvalues i=1/`: word count `varlist'' {;
if (`pl`i'' < 0) di as txt "Warning : the line of `: word `i' of `varlist'' is negative: read H0 and M0 only, the gaps of M1 and M2 have no meaning";
};
local dste = 0;
timer clear 1;
timer on 1;
preserve;
local ll=0;

 tokenize `varlist';
_nargs    `varlist';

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

shapar $indica;
tempvar tinco   ;
gen    `tinco'=0 ;
forvalues j=1/$indica {;
qui replace `tinco' = `tinco'+``j'';
tempvar vpl`j';
gen `vpl`j'' = `pl`j'';
};

dmdafsaf `varlist' , fweight(`fw') nembarg($indica) dec(`dec') 
pl1(`pl1')  pl2(`pl2') pl3(`pl3') pl4(`pl4') pl5(`pl5') pl6(`pl6') 
pl7(`pl7')  pl8(`pl8') pl9(`pl9') pl10(`pl10') 
w1(`w1')  w2(`w2') w3(`w3') w4(`w4') w5(`w5') w6(`w6')
w7(`w7')  w8(`w8') w9(`w9') w10(`w10')
  dcut(`dcut');
  

local     taf1 = `r(est_H0)'; 
local     taf2 = `r(est_M0)';
local     taf3 = `r(est_M1)';
local     taf4 = `r(est_M2)';




tempvar Variable   ;  qui gen `Variable'="";

forvalues z=1/4 {;
cap drop _shav`z'; qui gen  _shav`z'=0;

tempvar   ABSC`z'  RELC`z' ;
qui gen `ABSC`z''=0;
qui gen `RELC`z''=0;
};

forvalues i=1/$shasize {;
local mylist  = "" ;
forvalues j=1/$indica {;
if (_o`j'[`i'] != .) local mylist `mylist' ``j'' ;
if (_o`j'[`i'] == .) local mylist `mylist' `vpl`j'' ;
};


dmdafsaf `mylist' , fweight(`fw') nembarg($indica) dec(`dec') 
pl1(`pl1')  pl2(`pl2') pl3(`pl3') pl4(`pl4') pl5(`pl5') pl6(`pl6') 
pl7(`pl7')  pl8(`pl8') pl9(`pl9') pl10(`pl10') 
w1(`w1')  w2(`w2') w3(`w3') w4(`w4') w5(`w5') w6(`w6')
w7(`w7')  w8(`w8') w9(`w9') w10(`w10')
  dcut(`dcut');
qui replace _shav1 = `r(est_H0)' in `i';
qui replace _shav2 = `r(est_M0)' in `i';
qui replace _shav3 = `r(est_M1)' in `i';
qui replace _shav4 = `r(est_M2)' in `i';
                                              
};



forvalues i=1/$indica  {;
local temn= "Level `i'";
local cnam `"`cnam' "`temn'""';
			   
local temn= "``i''";
local rnam `"`rnam' "`temn'""';
};



forvalues l=1/$indica {;
forvalues z=1/4 {;
cap drop level`z'_`l' ; 
qui gen level`z'_`l'=0;

forvalues j=1/$indica {;
cap drop `temp`z'' ;
tempvar temp`z';  
qui gen `temp`z'' = 0;
qui replace `temp`z''   =  (_o`j'==`j')*(_sg==`l') | (_o`j'!=`j')*(_sg==`l'-1) ;
qui replace `temp`z''   =  `temp`z''*_shav`z'*_shapwe`j';
qui sum `temp`z'' in 1/$shasize;
qui replace level`z'_`l' =  `r(sum)' in `j' ; 
};
};
};

forvalues k=1/$indica {;
local k1= (`k'-1)*2+1;
local k2= (`k'-1)*2+2;
qui replace `Variable' = "`k': ``k''"    in `k1';
};


local ka=`k1'+2;
qui replace `Variable'     = "Total" in `ka';

forvalues z=1/4 {;

forvalues k=1/$indica {;
local k1= (`k'-1)*2+1;
tempvar shav`z'; qui gen `shav`z''=0;
qui replace `shav`z''         =  _shav`z'*_shapwe`k';
qui sum `shav`z'';
qui replace `ABSC`z''         = `r(sum)'                in `k1';
qui replace `RELC`z''         = `r(sum)'/ (`taf`z'')    in `k1';
};

local ka=`k1'+2;
local kb=`k1'+3;

qui replace `ABSC`z''         = `taf`z''  in `ka';
qui replace `RELC`z''         = 1.0    in `ka';
qui replace `RELC`z''         = 0.0    in `kb';

};




timer off 1;
qui timer list 1;
local ptime = `r(t1)';
/****TO DISPLAY RESULTS *****/
set more off;

local ind1 = "H0"; 
local ind2 = "M0";  
local ind3 = "M1";  
local ind4 = "M2"; 

          di _n as text "{col 4} Decomposition of the AF indices by dimensions using the Shapley approach.";
           di as text  "{col 5}Execution  time {col 25}:" %10.2f `ptime' " second(s)";
        
       if ("`hsize'"!="")   di as text     "{col 5}Household size   {col 25}:  `hsize'";
       if ("`hweight'"!="") di as text     "{col 5}Sampling weight  {col 25}:  `hweight'";
						    di as text     "{col 5}Cut-off          {col 25}:  `dcut'";

 
							
	forvalues z=1/4 {;
	di _n ;
	di _n as text "{col 4} - `ind`z'' index";
	local ll = 20;
        tempname table;
        _dasp_tab new, col(3) group(`hgroup') level(`level');
        _dasp_tab width |`ll'|16 16  |;
        _dasp_tab strcolor . . yellow   ;
        _dasp_tab numcolor yellow . yellow ;
        _dasp_tab numfmt %16.0g  %16.`dec'f  %16.`dec'f ;
        _dasp_tab sep, top;
        _dasp_tab titles "Dimensions"      "  Absolute  " "  Relative  " ;
        _dasp_tab titles "         "      "Contribution" "Contribution" ;
        _dasp_tab sep, mid;
        local nalt = "ddd";
        forvalues i=1/`k2'{;
        
                     if ((`i'/2!=round(`i'/2)))     _dasp_tab row `Variable'[`i'] `ABSC`z''[`i'] `RELC`z''[`i']; 
                     };
                     
  _dasp_tab sep, mid;
_dasp_tab numcolor white yellow yellow    ;
_dasp_tab row  "Total"  `ABSC`z''[`ka'] `RELC`z''[`ka'];

	_dasp_tab sep,bot;



order level`z'*;

cap drop Source; qui gen Source="";
forvalues k=1/$indica {;
qui replace Source = "`k': ``k''"    in `k';



};



 tempname table;
        tempname AA;
		mkmat level`z'_1-level`z'_$indica in 1/$indica, matrix(`AA')  ;
		*dis " ici `cnam' " ;
		
		
		matrix colnames `AA' = `cnam' ;
		matrix rownames `AA' = `rnam' ;
		distable `AA', atit(Dimensions) dsmidl(-1) head1("Marginal contributions:");

};


if (`_gask') {;
tempname _gv; matrix `_gv' = J($indica, 4, 0); local _gn "";
forvalues k=1/$indica {;
local k1 = (`k'-1)*2+1;
forvalues z=1/4 {; matrix `_gv'[`k',`z'] = 100*`RELC`z''[`k1']; };
local _gn `"`_gn' "``k''""';
};
_dasp_gdec `=cond(`_gtype' == 4, "donut", "share")', values(`_gv') names(`_gn') bars("H0" "M0" "M1" "M2") ytitle("Share of each dimension (%)") sgra(`sgra') egra(`egra') gopts(`options');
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
qui mkmat	 `ABSC1'  `RELC1',	matrix(`zz00');

tempname zz0;
qui mkmat	`ABSC2'  `RELC2',	matrix(`zz0');

tempname zz1;
qui mkmat	`ABSC3'  `RELC3',	matrix(`zz1');

tempname zz2;
qui mkmat	 `ABSC4'  `RELC4',	matrix(`zz2');


                                 local index = "AF_Index";
             if ("`xlan'"=="fr") local index = "Indice AF";


local cnam;
			        

if ("`xtit1'"=="")    local xtit1 = "Table  ##: Decomposition of AF-H0 index by dimensions";
if ("`xtit1'"~="")    local xtit1 = "`xtit1'";

if ("`xtit2'"=="")    local xtit2 = "Table   ##: Decomposition of AF-M0 index by dimensions";
if ("`xtit2'"~="")    local xtit2 = "`xtit2'";

if ("`xtit3'"=="")    local xtit3 = "Table   ##: Decomposition of AF-M1 index by dimensions";
if ("`xtit3'"~="")    local xtit3 = "`xtit3'";

if ("`xtit4'"=="")    local xtit4 = "Table   ##: Decomposition of AF-M2 index by dimensions";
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
if ("`xlan'"~="fr")  local cnamn `cnamn' Absolute contribution @ ;
if ("`xlan'"~="fr")  local cnamn `cnamn' Relative contribution ;
global cnamn `cnamn';


tokenize "`xfil'" ,  parse(".");
local xfil = "`1'";

 mk_xls `1' ,  matn(`zz00') dec(`dec')   etitle(`xtit1') xlan(`xlan') dste(`dste')  fexcel(`xfil') esheet(Dec_H0) modrep(`modrep')  fcname(Dimensions)  dislink(0) perclast(0);
 mk_xls `1' ,  matn(`zz0')  dec(`dec')   etitle(`xtit2') xlan(`xlan') dste(`dste')  fexcel(`xfil') esheet(Dec_M0) modrep(modify)    fcname(Dimensions)  dislink(0) perclast(0);
 mk_xls `1' ,  matn(`zz1')  dec(`dec')   etitle(`xtit3') xlan(`xlan') dste(`dste')  fexcel(`xfil') esheet(Dec_M1) modrep(modify)    fcname(Dimensions)  dislink(0) perclast(0); 
 mk_xls `1' ,  matn(`zz2')  dec(`dec')   etitle(`xtit4') xlan(`xlan') dste(`dste')  fexcel(`xfil') esheet(Dec_M2) modrep(modify)    fcname(Dimensions)  dislink(1) perclast(0);
  

};


/* the estimates of the tables, in e() */
_dasp_epost dmdafs, tables title(`"The decomposition of the index of Alkire and Foster by dimensions"') cmdline(`"dmdafs `_full0'"');
end; 
