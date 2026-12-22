/*************************************************************************/
/*Optimal Group Trageting & Poverty Reduction                            */
/*************************************************************************/
/* Conceived and programmed by Dr. Araar Abdelkrim  02-2017              */
/* Vectorised in Mata: 05-2026; whole sequence in Mata, adaptive partition: 12-2026 (DASP 3.10) */
/* Universite Laval , Quebec, Canada                                     */
/* email : aabd@ecn.ulaval.ca                                            */
/* Phone : 1 418 656 7507                                                */
/*************************************************************************/
/* module  :   OGTPR                                                     */
/*************************************************************************/

set more off

#delim ;

/***************************************/
/*  perfect-reduc                      */
/***************************************/
capture program drop perfectred;
program define perfectred, rclass;
version 9.2;
syntax varlist(min=1 max=1) [, FWeight(string)  PLINE(string) ALpha(real 0) TRANS(real 100000)];
/* DASP 3.10: in Mata. For alpha above 1, the best use of the budget raises the poorest to a common level; the earlier
   version filled the whole gap of the poorest first, which reduces poverty less */
_dasp_kern;
tokenize `varlist';
tempvar fw;
tempname pr;
qui gen double `fw'=1;
if ("`fweight'"~="")    qui replace `fw'=`fweight';
cap drop ptrans;
qui gen double ptrans=0;
mata: _dk_ogt_perfect("`1'", "`fw'", `alpha', `pline', `trans', "ptrans", "`pr'");
return scalar pr = scalar(`pr');
end;



/***************************************/
/* pfgt                                 */
/***************************************/
capture program drop pfgt;
program define pfgt, rclass;
syntax varlist(min=1 max=1) [, FWeight(string) HGroup(string) GNumber(integer 1)  PLINE(string) ALpha(real 0) type(string)];
tokenize `varlist';
tempvar fw ga hy;
qui gen double `hy' = `1';
qui gen double `fw'=1;
if ("`fweight'"~="")    qui replace `fw'=`fw'*`fweight';
if ("`hgroup'" ~="")    qui replace `fw'=`fw'*(`hgroup'==`gnumber');
qui gen double `ga' = 0;
if (`alpha'==0) qui replace `ga' = (`pline'>`hy');
if (`alpha'~=0) qui replace `ga' = ((`pline'-`hy'))^`alpha' if (`pline'>`hy');
qui sum `ga' [aweight= `fw'];
local pfgt = r(mean);
if ("`type'" == "nor" & `alpha' !=0) local pfgt = `pfgt' /(`pline'^`alpha');
return scalar pfgt = `pfgt';
end;




capture program drop ogtpr;
program define ogtpr, rclass;
version 9.2;
/* the estimates of the user (e()) are put aside: given back at the end, unless the command leaves its own; the tables drawn are kept for e() */
local _full0 `"`0'"';
tempname _ue;
_estimates hold `_ue', restore nullok;
global dasp_hold "`_ue'";
_dasp_tab keep;
syntax varlist(min=1)[,  HSize(varname) HGroup(varname) ALpha(real 0)  PLine(real 100000)  TRANS(real 100000)  PART(int 0) PARTItion(string) DEC(int 3) ered(real 0)];
/* without partition(): adaptive, as in DAAP; a part() given asks for the grid */
if ("`partition'"=="" & `part'==0) local partition "adaptive";
if ("`partition'"=="" & `part'!=0) local partition "fixed";
if (`part'==0) local part = 400;
if !inlist("`partition'", "fixed", "adaptive") {;
 di as err "partition() must be fixed or adaptive"; exit 198;
};
if ("`partition'"=="adaptive" & `alpha'>0 & `alpha'<1) {;
 di as text "(partition(adaptive) is for alpha = 0 or alpha >= 1: the fixed partition is used)";
 local partition "fixed";
};
local _opt = lower(`"`0'"');
if ("`hgroup'"=="") {;
dis as error "give the groups that can receive a transfer: hgroup(varname)";
exit 198;
};
if (!regexm(`"`_opt'"', "[ ,)]pl(i|in|ine)? *[(]")) {;
dis as error "give the poverty line: pline(#)";
exit 198;
};
if (!regexm(`"`_opt'"', "[ ,)]trans *[(]")) {;
dis as error "give the budget, per head of the population: trans(#)";
exit 198;
};
if (`pline'<=0 | `trans'<=0) {;
dis as error "the poverty line and the budget must be above 0";
exit 198;
};
_dasp_kern;

_dasp_hgnum `hgroup';


if ("`hgroup'"!="") {;
preserve;
capture {;
local lvgroup:value label `hgroup';
if ("`lvgroup'"!="") {;
uselabel `lvgroup' , replace;
qui count;
forvalues i=1/`r(N)' {;
local tem=value[`i'];
local grlab`tem' = label[`i'];
};
};
};
restore;

qui tabulate `hgroup', matrow(gn);
cap drop gn1;
svmat long gn;
global indica=r(r);
tokenize `varlist';
};
if ("`hgroup'"=="") {;
tokenize `varlist';
_nargs    `varlist';

};

local hweight=""; 
_dasp_wvar; 

local hweight=`"`e(wvar)'"';
tempvar touse hs;
quietly {;
gen byte `touse' = `1'<. & `hgroup'<.;
gen double `hs' = 1;
if ("`hsize'"  ~="")      replace `hs' = `hsize';
replace `touse' = 0 if `hs'>=.;
if ("`hweight'"~="")      replace `touse' = 0 if `hweight'>=.;
replace `hs' = 0 if !`touse';
count if !`touse';
};
if (r(N)>0) dis as text "Warning : " as result r(N) as text " observations with missing values left out";
qui count if `touse' & `1'<`pline' & `hs'>0;
if (r(N)==0) {;
dis as error "nobody is poor with this poverty line";
exit 2000;
};
if ("`e(wvar)'"~="`hweight'") dis as txt in blue " Warning: sampling weight is initialized but not found.";
timer clear 1;
timer on 1;
qui count if `touse';
local nobser = `r(N)' ;
tempvar Variable  EST1 EST2 EST3 EST4;
qui gen `Variable'="";
qui gen `EST1'=0;
qui gen `EST2'=0;
qui gen `EST3'=0;
qui gen `EST4'=0;


tempvar fw;
local _cory  = "";
local label = "";
quietly{;
gen double `fw'=1;
if ("`hweight'"~="")      replace `fw'=`fw'*`hweight';
replace `fw'=cond(`touse', `fw'*`hs', 0);
};
local ll=20;
qui count;
qui sum `1';
if ("`min'"  =="")      local min =`r(min)';
if ("`max'"  =="")      local max =`r(max)';
if ("`type'"  =="")     local type ="yes";



forvalues k = 1/$indica {;
if ("`hgroup'"!="") {;
local kk = gn1[`k'];
local k1 = gn1[1];
local label`f'  : label (`hgroup') `kk';
local labelg1   : label (`hgroup') `k1';
if ( "`label1'" == "")   local labelg1    = "Group: `k1'";
if ( "`label`f''" == "") local label`f'   = "Group: `kk'";
local ll=max(`ll',length("`label`f''"));
qui replace `Variable' = "`label`f''" in `k';
pfgt `1', fweight(`fw') pline(`pline') alpha(`alpha') hgroup(`hgroup') gnumber(`kk') type(nor); 
qui replace `EST1'      = `r(pfgt)' in `k';
};
};




qui sum `fw'; 
local s2=r(sum);

forvalues k = 1/$indica {;
local f=`k';
local label`f'  =  "``k''";
qui sum `fw' if `hgroup' ==  gn1[`f']; 
local s1_`k' =r(sum);
local phi_`k' = `s1_`k'' / `s2' ;
qui replace `EST2'      = `phi_`k''*100 in `k';
};



tempvar ga phg opti;

forvalues k = 1/$indica {;
local gr_`k' = gn1[`k'];
local  cost_`k' =0;
local  ocost_`k' =0;
local  comp_`k' =1;
};






/* the transfers: cost_1, cost_2... per head of the population, and what remains of the budget (dcost) */
mata: _dk_ogt("`1'", "`fw'", "`hgroup'", "gn", `alpha', `pline', `trans', `part', "`partition'");
cap drop `1'_tr;
qui gen double `1'_tr = `1';
forvalues v=1/$indica {;
local gk = gn1[`v'] ;
qui replace `EST3'      = `cost_`v''/`phi_`v'' in `v' ;
qui replace `EST4'      = `cost_`v'' in `v' ;
qui replace `1'_tr = `1'_tr + `cost_`v''/`phi_`v''*(`hgroup'==`gk'); 
};

timer off 1;
qui timer list 1;
local ptime = `r(t1)';
tempname table;
	_dasp_tab new, col(5) group(`hgroup') level(`level');
	_dasp_tab width |`ll'|16 16 16 16|;
	
	_dasp_tab strcolor . . yellow .  .;
	_dasp_tab numcolor yellow yellow . yellow  yellow;
	_dasp_tab numfmt %16.0g  %16.`dec'f  %16.`dec'f %16.`dec'f  %16.`dec'f;
	
	di _n as text "{col 4} Optimal Targeting of Groups for Poverty Reduction";
     di as text  "{col 5}Number of observations    : " %12.0f `nobser'  ;
	 di as text  "{col 5}Time of computation       : " %12.2f `ptime'  " second(s)";
	   di as text     "{col 5}Per capita transfer       :  " %10.2f `trans';
	   di as text     "{col 5}Used per capita transfer  :  " %10.2f `trans'-`dcost';
       if ("`hsize'"!="")   di as text     "{col 5}Household size  :  `hsize'";
       if ("`hweight'"!="") di as text     "{col 5}Sampling weight :  `hweight'";
       if ("`hgroup'"!="")  di as text     "{col 5}Group variable  :  `hgroup'";
                            di  as text "{col 5}Parameter alpha : "  %5.2f `alpha'       ;
                            di  as text "{col 5}Partition       :  `partition'";
    
	_dasp_tab sep, top;
	_dasp_tab titles "Group  " "FGT index"  "Population "  "  Optimal G.P.C. "  " Optimal P.C."  ;
	_dasp_tab titles "       " "         "  "   Share   "   "Transfer"   "Transfer"  ;
	_dasp_tab sep, mid;
	
	local nalt = "ddd";
	forvalues i=1/$indica{;
            _dasp_tab numcolor white yellow yellow yellow yellow  ;
		  _dasp_tab row `Variable'[`i'] `EST1'[`i']  `EST2'[`i'] `EST3'[`i'] `EST4'[`i']  ;    
		  };
  _dasp_tab sep,bot;

*set trace on ;


tempvar trs ;
qui gen double `trs'= 0;
forvalues v=1/$indica {;
local kk = gn1[`v'];
qui replace `trs' = `cost_`v''/`phi_`v'' if   (`hgroup'==`kk');
};

if (`ered' == 1) {;
            capture findfile difgt.ado ;
            local filelist `"`r(fn)'"';
			if "`filelist'"=="" {;
            di in r "The DASP difgt.ado not found (to estimate the change in poverty): Install DASP package from: https://aabbdd12.github.io/SDASP3N";
            exit 198;

			};


cap drop `1'_tr;
qui gen double `1'_tr  = `1' + `trs' ;
di _n as text "{col 1} Total Poverty Reduction";
difgt  `1' `1'_tr , pline1(`pline')  pline2(`pline') hsize1(`hs') hsize2(`hs') alpha(`alpha') ;
cap drop matrix aa;
matrix aa=e(di);
//cap drop `1'_tr;

qui perfectred `1' , fweight(`fw')  pline(`pline') alpha(`alpha') trans(`trans');
if `alpha'==0 | `alpha'>=1 {;
dis _n _col(5) "- Reduction with imperfect targeting (in %)      :" _col(52) %9.3f (el(aa,1,1)*100)  ;
return scalar r1 = (el(aa,1,1)*100);
return scalar r2 = -(r(pr)*100);
return scalar r3 = `ptime' / 60;
dis _col(5)    "- Reduction with  perfect targeting (in %)      :" _col(52) %9.3f (r(pr)*100)  ;
dis _col(5)    "- The quality of the targeting indicator (in %):" _col(52) %9.3f abs((el(aa,1,1)/r(pr))*100)  ;
};
}; 

cap drop gn1;

*set trace on ;
*set tracedepth 1;
tempvar poor rtran;

gen `poor'   = (`1'<`pline');
gen  `rtran' = `trs'>0;

lab var `poor' "Poor";
lab var `rtran' "  Targeted";
cap label drop yn;
lab define yn 0 "No" 1 "Yes" ;
lab val `poor'  yn;
lab val `rtran' yn;
di _n as text "{col 1} Targeting by transfers and poverty status";
tab `poor' `rtran' [aw=`fw'], cell nofreq ;


/* the estimates of the tables, in e() */
_dasp_epost ogtpr, tables title(`"The optimal targeting of population groups for poverty reduction"') cmdline(`"ogtpr `_full0'"');
end;



