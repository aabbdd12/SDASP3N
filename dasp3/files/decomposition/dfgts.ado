
/*************************************************************************/
/* DASP  : Distributive Analysis Stata Package  (version 2.3)            */
/*************************************************************************/
/* Conceived and programmed by Dr. Araar Abdelkrim  (2006-2012)          */
/* Universite Laval, Quebec, Canada                                       */
/* email : aabd@ecn.ulaval.ca                                            */
/* Phone : 1 418 656 7507                                                */
/*************************************************************************/



#delim ;


capture program drop dfgts;
program define dfgts, eclass;
version 9.2;
/* the estimates of the user (e()) are put aside: given back at the end, unless the command leaves its own; the tables drawn are kept for e() */
local _full0 `"`0'"';
tempname _ue;
_estimates hold `_ue', restore nullok;
global dasp_hold "`_ue'";
_dasp_tab keep;
syntax varlist(min=1)[, HSize(varname)   PLine(string) ALpha(real 0)  CONF(string)
LEVEL(real 95) DEC(int 6) DSTE(int 1) 
XFIL(string) XSHE(string) XLAN(string) XTIT(string) MODREP(string)
DGRA(int 0) SGRA(string) EGRA(string) GVAL(string) *];/* options of earlier versions that did nothing: refused */
foreach _o in hgroup {;
	if regexm(lower(`" `options' "'), "[ ]`_o'([(]|[ ])") {;
		di as error "option `_o'() not allowed";
		exit 198;
	};
};

if (trim("`pline'")=="") {;
di as err "option pline() is required: the poverty line, a number or a variable";
exit 198;
};
if (`alpha'<0) {;
di as err "alpha() must be 0 or more";
exit 198;
};
_dasp_gask, dgra(`dgra') sgra(`sgra') egra(`egra') types(1 2 3 4 5) `options';
local _gask = r(ask); local _gtype = r(type);
if (!inlist("`gval'", "", "legend", "graph")) {;
di as err "gval() must be legend or graph: where the values are written";
exit 198;
};
/* the observations with a missing value are left out, with a warning; the command then runs on the others */
qui _dasp_left `varlist' `hsize' `pline' `hgroup', count;
if (r(N) > 0) {;
preserve;
_dasp_left `varlist' `hsize' `pline' `hgroup';
dfgts `0';
capture _estimates drop `_ue';
exit;
};
if ("`hgroup'"!="") _dasp_hgnum `hgroup';

timer clear 1;
timer on 1;
preserve;
if ("`conf'"=="")          local conf="ts";
local ll=0;

qui svyset ;
if ( "`r(settings)'"==", clear") qui svyset _n, vce(linearized);


 tokenize `varlist';
_nargs    `varlist';

local hweight=""; 
_dasp_wvar; 
cap local hweight=`"`e(wvar)'"';
cap ereturn clear; 
tempvar fw;
qui gen `fw'=1;
if ("`hweight'"~="") qui replace `fw'=`fw'*`hweight';
tempvar hs;
qui gen `hs'=1;
if ("`hsize'"~="")   qui replace `hs'=`hsize';

qui replace `fw'=`fw'*`hs';



shapar $indica;


tempvar tinco   ;

gen    `tinco'=0 ;
forvalues j=1/$indica {;
qui replace `tinco' = `tinco'+``j'';
};


cap drop `num';
tempvar num; 

qui gen  `num'=0;
if (`dste'~=1) {;
if (`alpha' == 0)           qui replace    `num'= (`pline'> `tinco');
if (`alpha' ~= 0)           qui replace    `num'= ((`pline'-`tinco')/`pline')^`alpha'  if (`pline'>`tinco');
qui sum `num' [aw=`fw'], meanonly;
local     tfgt = `r(mean)';
qui sum `tinco' [aw=`fw']; 
local mu_inc = `r(mean)';
};
                                                 
if (`dste'==1) {;
if (`alpha' == 0)           qui replace    `num' = `hs'*(`pline'> `tinco');
if (`alpha' ~= 0)           qui replace    `num' = `hs'*((`pline'-`tinco')/`pline')^`alpha'  if (`pline'>`tinco');
qui gen _tvega = `num';;
tempvar  wtinco;
qui gen `wtinco'=`hs'*`tinco';
};



tempvar tinco   ;

cap drop _shav;
qui gen  _shav=0;

tempvar Variable INCS  ABSC  RELC;
qui gen `Variable'="";
qui gen `INCS'=0;
qui gen `ABSC'=0;
qui gen `RELC'=0;





if (`dste'==1) {;
forvalues j=1/$indica {;
cap drop _vega`j';
qui gen  _vega`j'=0;
};
};



_dasp_kern;
local _cmp "";
forvalues j=1/$indica {; local _cmp `_cmp' ``j''; };
tempvar _plv;
qui gen double `_plv' = `pline';
mata: _dk_shvfgt("`_cmp'", "`fw'", "`hs'", `alpha', "`_plv'", (`dste'==1));


/******************/

if (`dste'~=1) {;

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
};

/******************/



forvalues k=1/$indica {;
local k1= (`k'-1)*2+1;
local k2= (`k'-1)*2+2;

qui replace `Variable' = "`k': ``k''"    in `k1';

if (`dste'~=1) {;

tempvar  wcomk;
qui sum ``k'' [aw=`fw']; 

qui replace `INCS'         = `r(mean)'/`mu_inc'  in `k1';
tempvar shav; qui gen `shav'=0;
qui replace `shav'         =  _shav*_shapwe`k';
qui sum `shav';
qui replace `ABSC'         = `r(sum)'               in `k1';

qui replace `RELC'         = `r(sum)'/(`tfgt'-1)    in `k1';
};

if (`dste'==1) {;

tempvar  wcomk;
qui gen `wcomk'=`hs'*``k'';
qui svy: ratio `wcomk'/`wtinco';
cap drop matrix _aa; matrix _aa=e(b);
cap drop matrix _vv; matrix _vv=e(V);
qui replace `INCS'         = el(_aa,1,1)        in `k1';
qui replace `INCS'         = el(_vv,1,1)^0.5    in `k2';

qui svy: ratio _vega`k' / `hs' ;
cap drop matrix _aa; matrix _aa=e(b);
cap drop matrix _vv; matrix _vv=e(V);
qui replace `ABSC'         = el(_aa,1,1)        in `k1';
qui replace `ABSC'         = el(_vv,1,1)^0.5    in `k2';


tempvar  rela;
qui gen double `rela'=_tvega-`hs';
qui svy: ratio _vega`k' / `rela' ;
cap drop matrix _aa; matrix _aa=e(b);
cap drop matrix _vv; matrix _vv=e(V);
qui replace `RELC'         = el(_aa,1,1)        in `k1';
qui replace `RELC'         = el(_vv,1,1)^0.5    in `k2';

};
};







local ka=`k1'+2;
local kb=`k1'+3;
qui replace `Variable'     = "Total" in `ka';
qui replace `INCS'         = 1      in `ka';
qui replace `INCS'         = 0      in `kb';

if (`dste'~=1) {;
qui replace `ABSC'         = `tfgt'-1  in `ka';
};

if (`dste'==1) {;
qui svy: ratio _tvega / `hs' ;
cap drop matrix _aa; matrix _aa=e(b);
cap drop matrix _vv; matrix _vv=e(V);
cap drop matrix _aa; matrix _aa=e(b);
cap drop matrix _vv; matrix _vv=e(V);
qui replace `ABSC'         = el(_aa,1,1)-1        in `ka';
qui replace `ABSC'         = el(_vv,1,1)^0.5      in `kb';
local tfgt  = el(_aa,1,1);
};

qui replace `RELC'         = 1.0    in `ka';
qui replace `RELC'         = 0.0    in `kb';








timer off 1;
qui timer list 1;
local ptime = `r(t1)';
/****TO DISPLAY RESULTS *****/
set more off;
local ll = 20;
        tempname table;
        _dasp_tab new, col(4) group(`hgroup') level(`level');
        _dasp_tab width |`ll'|16 16 16 |;
        _dasp_tab strcolor . . yellow .  ;
        _dasp_tab numcolor yellow yellow . yellow ;
        _dasp_tab numfmt %16.0g  %16.`dec'f  %16.`dec'f %16.`dec'f ;
           di _n as text "{col 4} Decomposition of the FGT index by income components (using the Shapley value).";
           di as text  "{col 5}Execution  time :    "  %10.2f `ptime' " second(s)";
           di  as text "{col 5}Parameter alpha :    "  %10.2f `alpha'       ;
	     cap confirm number `pline'; if (_rc==0) di  as text "{col 5}Poverty line    :    "  %10.2f `pline'       ; else di  as text "{col 5}Poverty line    :  `pline'";
           di  as text "{col 5}FGT index       :    "  %10.6f `tfgt'       ;
       if ("`hsize'"!="")   di as text     "{col 5}Household size  :  `hsize'";
       if ("`hweight'"!="") di as text     "{col 5}Sampling weight :  `hweight'";
        _dasp_tab sep, top;
        _dasp_tab titles "Sources  "  "Income   "     "  Absolute  " "  Relative  " ;
        _dasp_tab titles "         "  " Share   "     "Contribution" "Contribution" ;
        _dasp_tab sep, mid;
        local nalt = "ddd";
        forvalues i=1/`k2'{;
        
             if (`i'/2!=round(`i'/2)) _dasp_tab numcolor  white yellow yellow   yellow ;
             if !(`i'/2!=round(`i'/2)) _dasp_tab numcolor white green    green   green  ;
             if (`dste'==1 | (`i'/2!=round(`i'/2))) _dasp_tab row `Variable'[`i'] `INCS'[`i']  `ABSC'[`i'] `RELC'[`i']; 
                    };
                     
  _dasp_tab sep, mid;
_dasp_tab numcolor white yellow yellow   yellow  ;
_dasp_tab row  "Total" `INCS'[`ka']  `ABSC'[`ka'] `RELC'[`ka'];
if (`dste'==1 ){;
_dasp_tab numcolor white green   green green  ;
_dasp_tab row " "  `INCS'[`kb']  `ABSC'[`kb'] `RELC'[`kb'];
};
	_dasp_tab sep,bot;


if (`dste'~=1 ) {;
cap drop Source; qui gen Source="";
forvalues k=1/$indica {;
qui replace Source = "`k': ``k''"    in `k';
};

di _n as text "{col 5}Marginal contributions";
_dasp_tab vars level_1-level_$indica, names(Source) first("Sources") rows($indica) fmt(%18.6f);

}; 


if (`_gask') {;
tempname _gv; matrix `_gv' = J(1, $indica, 0); local _gn "";
forvalues k=1/$indica {;
matrix `_gv'[1,`k'] = 100*`ABSC'[(`k'-1)*2+1];
local _gn `"`_gn' "``k''""';
};
_dasp_gfgt `alpha';
tempname _gd; matrix `_gd' = -`_gv''*(100/(100 - 100*`tfgt')); local _gc = subinstr("`r(name)'", " (%)", "", 1); local _gy `"`r(name)'"';
local _gc `""`_gc'" "from 100%" "to `=strtrim(string(100*`tfgt', "%5.1f"))'%""';
if (`_gtype' == 1) _dasp_gdec hbar, values(`_gd') names(`_gn') unit("%") vfmt("%5.1f") xtitle("Share of the fall (total = 100%)") sgra(`sgra') egra(`egra') gopts(`options');
if (`_gtype' == 2) _dasp_gdec square, gval(`gval') values(`_gd') names(`_gn') ltitle("Share of the fall" "(total = 100%)") sgra(`sgra') egra(`egra') gopts(`options');
if (`_gtype' == 3) _dasp_gdec donut, pie gval(`gval') values(`_gd') names(`_gn') ltitle("Share of the fall" "(total = 100%)") sgra(`sgra') egra(`egra') gopts(`options');
if (`_gtype' == 4) _dasp_gdec donut, gval(`gval') values(`_gd') names(`_gn') ltitle("Share of the fall" "(total = 100%)") center(`_gc') sgra(`sgra') egra(`egra') gopts(`options');
if (`_gtype' == 5) _dasp_gdec fall, values(`_gv') names(`_gn') start(100) end(`=100*`tfgt'') first("No income") last("All sources") sort ytitle(`"`_gy'"') sgra(`sgra') egra(`egra') gopts(`options');
};
tempname  Variableo;
qui gen  `Variableo'=`Variable';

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



local lng = ($indica*2+2);
qui keep in 1/`lng';
if (`dste'==0 ) {;
local bf=`lng'/2+1;
forvalues j=2(1)`bf'{;
qui drop in `j';
};
};



tempname zz;


 mkmat	`INCS'  `ABSC' `RELC',	matrix(`zz');



local cnam;

if ( "`xlan'"~="fr")   local cnam `"`cnam' "Income share""';
if ( "`xlan'"=="fr")   local cnam `"`cnam' "Proportion du revenu total""';
if ("`xlan'"~="fr")  local cnam `"`cnam' "Absolute contribution""';
if ("`xlan'"=="fr")  local cnam `"`cnam' "Contribution absolue""';
if ("`xlan'"~="fr")  local cnam `"`cnam' "Relative contribution""';
if ("`xlan'"=="fr")  local cnam `"`cnam' "Contribution relative""';
global cnam `"`cnam'"';

if ("`xtit'"=="")    local xtit = "Table ##: Decomposition of the FGT index by income sources";
if ("`xtit'"~="")    local xtit = "`xtit'";

 			   local note2 = "[-] Decomposition with the Shapley value.";
if ( "`xlan'"=="fr") local note2 = "[-] Décomposition selon la valeur de Shapley.";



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


tokenize "`xfil'" ,  parse(".");
local xfil = "`1'";
 mk_xls `1' ,  matn(`zz') dec(`dec')   etitle(`xtit') xlan(`xlan') dste(`dste')  fexcel(`xfil') esheet(`xshe') modrep(`modrep') note2(`note2') fcname(Income source);
 
};


/* the estimates of the tables, in e() */
_dasp_epost dfgts, tables title(`"The decomposition of the FGT index by sources of income"') cmdline(`"dfgts `_full0'"');
end;  

