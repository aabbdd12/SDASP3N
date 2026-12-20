/*************************************************************************/
/* DASP  : Distributive Analysis Stata Package  (version 2.3  )          */
/*************************************************************************/
/* Conceived and programmed by Dr. Araar Abdelkrim   (2006-2012)          */
/* Universite Laval, Quebec, Canada                                      */
/* email : aabd@ecn.ulaval.ca                                            */
/* Phone : 1 418 656 7507                                                */
/*************************************************************************/
/* module  : cdensity                                                    */
/*************************************************************************/

#delim ;


capture program drop borderrec;
program define borderrec, rclass;
/* DASP 3.10: the renormalisation is computed in Mata (_dk_renor in _dasp_kern.mata), with exact integrals */
end;




capture program drop cdensity2;
program define cdensity2, rclass;
version 9.2;
args www yyy min max band type border bcor  popb gr ng ;
/* DASP 3.10: the curve in one pass of Mata (_dasp_kern). popb(2): the denominator is the weight of the whole
   population (it was the running sum of the weights at the last observation of the group) */
_dasp_kern;
preserve;
cap drop if `yyy'>=.;
cap drop if `www'>=.;
qui sum `www', meanonly;
local wtot = r(sum);
if ("`gr'" ~="") qui keep if (`gr'==gn1[`ng']);
if (`popb'==1) {;
qui sum `www', meanonly;
local wtot = r(sum);
};
qui sum `yyy'; local ll=`r(min)' ; local ul =`r(max)';
local posa = `r(N)' ;
qui su `yyy' [aw=`www'], detail;
local tmp = (`r(p75)'-`r(p25)')/1.34;
local tmp = (`tmp'<`r(sd)')*`tmp'+(`tmp'>=`r(sd)')*`r(sd)';
local h   = 0.9*`tmp'*`posa'^(-1.0/5.0);
if (`band'==0) local band=`h';
mata: _dk_dcurve("`yyy'", "`www'", `min', `max', `band', "`type'", "`bcor'", `border', `ll', `ul', `wtot', "_xx");
restore;
end;





capture program drop borderrec1;
program define borderrec1, rclass;
/* DASP 3.10: the renormalisation is computed in Mata (_dk_renor in _dasp_kern.mata), with exact integrals */
end;



capture program drop cdensity21;
program define cdensity21, rclass;
version 9.2;
args www yyy xval band type border bcor popb gr ng;
/* DASP 3.10: in Mata (_dasp_kern) */
tempname den;
_dasp_kern;
preserve;
cap drop if `yyy'>=.;
cap drop if `www'>=.;
qui sum `www', meanonly;
local wtot = r(sum);
if ("`gr'" ~="") qui keep if (`gr'==gn1[`ng']);
if (`popb'==1) {;
qui sum `www', meanonly;
local wtot = r(sum);
};
qui sum `yyy'; local ll=`r(min)' ; local ul =`r(max)';
local posa = `r(N)' ;
qui su `yyy' [aw=`www'], detail;
local tmp = (`r(p75)'-`r(p25)')/1.34;
local tmp = (`tmp'<`r(sd)')*`tmp'+(`tmp'>=`r(sd)')*`r(sd)';
local h   = 0.9*`tmp'*`posa'^(-1.0/5.0);
if (`band'==0) local band=`h';
mata: _dk_dpoint("`yyy'", "`www'", `xval', `band', "`type'", "`bcor'", `border', `ll', `ul', `wtot', "`den'");
return scalar density = scalar(`den');
restore;
end;


capture program drop cdensity;
program define cdensity, rclass;
version 9.2;
syntax varlist(min=1)[, HSize(varname) HGroup(varname) TYPE(string) BAND(real 0) border(int 1) bcor(string)
  LRES(int 0) SRES(string) XVAL(real 10000) POPB(int 1) MIN(string) MAX(string) DGRA(int 1) SGRA(string) EGRA(string) DEC(int 12) *];
/* the observations with a missing value are left out, with a warning; the command then runs on the others */
qui _dasp_left `varlist' `hsize' `hgroup', count;
if (r(N) > 0) {;
preserve;
_dasp_left `varlist' `hsize' `hgroup';
cdensity `0';
return add;
exit;
};
if ("`hgroup'"!="") _dasp_hgnum `hgroup';
if ("`dif'"=="no") local dif="";

_get_gropts , graphopts(`options') ;
	local options `"`s(graphopts)'"';

if ("`type'" =="") local type = "den";
if ("`bcor'" =="") local bcor = "no";
if ("`hgroup'"!="") {;
preserve;
capture {;
local lvgroup:value label `hgroup';
if ("`lvgroup'"!="") {;
uselabel `lvgroup' , clear;
qui count;
forvalues i=1/`r(N)' {;
local grlab`i' = label[`i'];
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


qui svyset ;
if ( "`r(settings)'"==", clear") qui svyset _n, vce(linearized);
local hweight=""; 
_dasp_wvar; 
cap local hweight=`"`e(wvar)'"';
cap ereturn clear; 

tempvar fw;
local _cory  = "";
local label = "";


local dgr = "no";

if ("`max'" ~= "" ) local dgr = "yes";





quietly{;
gen double `fw'=1;


if ($indica>1) local tits="s";
			    local ftitle = "Density curve`tits'";
if ("`type'" =="dde") local ftitle = "Derivative of density Curve`tits'";
				local ytitle = "f(y)";
if ("`type'" =="dde")   local ytitle = "df(y)/dy";
local xtitle = "y";
if ("`cytitle'"  ~="") local ytitle ="`cytitle'";
if ("`cxtitle'"  ~="") local xtitle ="`cxtitle'";

if ("`ctitle'"  ~="")     local ftitle ="`ctitle'";
if ("`hsize'"  ~="")      replace `fw'=`fw'*`hsize';
if ("`hweight'"~="")      replace `fw'=`fw'*`hweight';
};

qui count;
qui sum `1';
if ("`min'"  =="")     local min =`r(min)';
if ("`max'"  =="")     local max =`r(max)';
if ("`type'"  =="")     local type ="yes";


forvalues k = 1/$indica {;

local _cory  = "`_cory'" + " _cory`k'";
local f=`k';
if ("`hgroup'"=="") {;
local label`f'  =  "``k''";

if ("`dgr'" == "yes" ) {;
cdensity2  `fw' ``k'' `min'   `max' `band' `type' `border' `bcor' `popb';
};
if ("`dgr'" == "no"  ) {;
cdensity21 `fw' ``k'' `xval' `band' `type' `border' `bcor' `popb';
local den`k' =r(density); 
};
};

if ("`hgroup'"!="") {;
local kk = gn1[`k'];
local label`f'  : label (`hgroup') `kk';
if ( "`label`f''" == "") local label`f'   = "Group: `kk'";

if ("`dgr'" == "yes" ) cdensity2  `fw' `1' `min'   `max' `band' `type' `border' `bcor' `popb' `hgroup' `k' ;
if ("`dgr'" == "no" ) {;
                       cdensity21 `fw' `1' `xval'  `band' `type' `border' `bcor' `popb' `hgroup' `k' ;
local den`k' =r(density); 
};
};
if ("`dgr'" == "yes" ) {;
svmat double _xx;
cap matrix drop _xx;
rename _xx1 _cory`k';
};
};

if ("`dgr'" == "yes" ) {;
qui count;
if (`r(N)'<101) set obs 101;

qui keep in 1/101;
gen _corx=0;
local m5  = (`max'-`min')/5;
local pas = (`max'-`min')/100;
forvalues j=1/101 {;
qui replace _corx=`min'+(`j'-1)*`pas' in `j';
};

if( `lres' == 1) {;
set more off;
list _corx _cory*;
};

if (`dgra'!=0) {;  
line `_cory'  _corx, 
legend(
label(1 `label1')
label(2 `label2')
label(3 `label3')
label(4 `label4')
label(5 `label5')
label(6 `label6')
label(7 `label7')
label(8 `label8')
label(9 `label9')
label(10 `label10')
label(11 `label11')
label(12 `label12')
)
title(`ftitle')
subtitle(`cstitle')
ytitle(`ytitle')
xtitle(`xtitle') 
xscale(range(`min' `max'))
xlabel(`min'(`m5')`max', labsize(small))
ylabel(, labsize(small))
plotregion(margin(zero))
legend(size(small))
graphregion(fcolor(white)) 
 xlabel(, nogrid)
 ylabel(, nogrid)
graphregion(margin(medlarge))
`options'

`options'
;

;
};
cap matrix drop _xx;
if( "`sres'" ~= "") {;
keep _corx _cory*;
save `"`sres'"', replace;
};

if( "`sgra'" ~= "") {;
graph save `"`sgra'"', replace;
};

if( "`egra'" ~= "") {;
graph export `"`egra'"', replace;
};
restore;
};


if ("`dgr'" == "no" ) {;
local ll = 20;

tempvar Variable EST;
qui gen `Variable' = "";
qui gen `EST'=.;
forvalues k = 1/$indica {;

if ("`hgroup'"=="") {;
qui replace `EST'      = `den`k'' in `k';
local label`f'  =  "``k''";
qui replace `Variable' = "`label`f''" in `k';
local ll=max(`ll',length("`label`f''"));
};

if ("`hgroup'"!="") {;
qui replace `EST'      = `den`k'' in `k';
qui replace `Variable' = "`label`k''" in `k';
local ll=max(`ll',length("`label`k''"));
};

};




local comp = "Variable(s)";
if ("`hgroup'"!="") local comp = "Groups(s)";
      tempname table;
	_dasp_tab new, col(2) group(`hgroup') level(`level');
	_dasp_tab width |`ll'|20 |;
	_dasp_tab strcolor . .   ;
	_dasp_tab numcolor yellow yellow  ;
	_dasp_tab numfmt %16.0g  %20.`dec'f  ;
  
       if ("`hsize'"!="")   di as text     "{col 4}Household size     :  `hsize'"  ;
       if ("`hweight'"!="") di as text     "{col 4}Sampling weight    :  `hweight'";
       if ("`hgroup'"!="")  di as text     "{col 4}Group variable     :  `hgroup'" ;
  						  		
	_dasp_tab sep, top;
	_dasp_tab titles "`comp' " "Estimated value"    ;

	_dasp_tab sep, mid;
	local nalt = "ddd";
	forvalues i=1/$indica{;
             _dasp_tab numcolor white yellow   ;
		     _dasp_tab row `Variable'[`i'] `EST'[`i']  ; 	        
             };
  if ("`hgroup'"=="") {;			 
  _dasp_tab sep,bot;
  };
  if ("`hgroup'"!="") {;
  /*
  _dasp_tab sep, mid;
    local i = $indica+1;
  _dasp_tab numcolor white yellow   ;
  _dasp_tab row `Variable'[`i'] `EST'[`i']  ; 
  */
  _dasp_tab sep,bot;
  };
  
  };
  
end;




