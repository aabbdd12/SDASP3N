/*************************************************************************/
/* DASP  : Distributive Analysis Stata Package  (version 2.3)            */
/*************************************************************************/
/* Conceived and programmed by Dr. Araar Abdelkrim   (2006-2012)          */
/* Universite Laval, Quebec, Canada                                      */
/* email : aabd@ecn.ulaval.ca                                            */
/* Phone : 1 418 656 7507                                                */
/*************************************************************************/
/* module  : cfgts2d                                                     */
/*************************************************************************/

#delim ;
set more off;
capture program drop sdom2d;
program define sdom2d, rclass;
version 9.2;
syntax namelist [,  HSize1(string) HSize2(string) 
AL1(real 0)  AL2(real 0) 
MIN1(real 0) MAX1(real 10000) PAR1(int 20)
MIN2(real 0) MAX2(real 10000) PAR2(int 20) 
LEVEL(real 95) CONF(string) DIF(int 1) LB(int 0) UB(int 0) TGR(int 1)];

tokenize `namelist';


gen  _td1=`min1'+(_n-1)*(`max1'-`min1')/`par1';
gen  _td2=`min2'+(_n-1)*(`max2'-`min2')/`par2';




tempvar num1 num2; 

gen  __xx =0;
gen  __yy =0;
gen  __zz =0;
gen  __st =0;
gen  __lb =0;
gen  __ub =0;

qui _dasp_df;
local fr=`r(N_units)'-`r(N_strata)';
local lvl=(100-`level')/100;
if ("`conf'"=="ts") local lvl=`lvl'/2;
local tt=invttail(`fr',`lvl');
 
gen  _xx =" ";
gen  _yy =" ";
gen  _zz =" ";
gen  _lb =" ";
gen  _ub =" ";

local pos=1;
local opos=1;
local part1=`par1'+1;
local part2=`par2'+1;

local minob=(`part1'+1)*(`part2'+1);
qui count;
if (`r(N)'<`minob') set obs `minob';


/* dis `band1' "  "`band2'; */

local pas1=((`part1' * `part2')/100);
local pas2=(`part1' * `part2')/10;

local prog1=`pas1';
local prog2=`pas2';

local comp=1;
local com2=10;
dis "ESTIMATION IN PROGRESS";


_dasp_dbd `1' `2' `3' `4', mode(two) part1(`part1') part2(`part2') h1(`hsize1') h2(`hsize2') al1(`al1') al2(`al2') tt(`tt') tgr(`tgr');
if (r(ok)==0) {;
forvalues i=1/`part1' {; 
forvalues j=1/`part2' {;
local pl1 = _td1[`i'];
local pl2 = _td2[`j'];


cap drop `num1';
cap drop `num2';

qui gen  double `num1'=0;
qui gen  double `num2'=0;



if (`al1' == 0 & `al2' == 0)   qui replace   `num1' =        (`pl1'> `1')*(`pl2'> `2'); 
if (`al1' ~= 0 | `al2' ~= 0)   qui replace   `num1' =        ((`pl1'-`1')/`pl1')^`al1'*((`pl2'-`2')/`pl2')^`al2' if  (`pl1'>`1') & (`pl2'>`2');

if (`al1' == 0 & `al2' == 0)   qui replace    `num2' =        (`pl1'>`3')*(`pl2'>`4');
if (`al1' ~= 0 | `al2' ~= 0)   qui replace    `num2' =        ((`pl1'-`3')/`pl1')^`al1'*((`pl2'-`4')/`pl2')^`al2' if  (`pl1'>`3') & (`pl2'>`4');

qui replace   `num1' = `num1'*`hsize1';
qui replace   `num2' = `num2'*`hsize2';



qui svy: ratio (eq1: `num1'/`hsize1') (eq2:  `num2'/`hsize2'); 


qui nlcom (_b[eq2])-(_b[eq1]);

cap matrix drop _aa;
matrix _aa=r(b);
local  est = el(_aa,1,1);
matrix _vv=r(V);
local std = el(_vv,1,1)^0.5;
local llb = `est' - `tt'*`std';
local lub = `est' + `tt'*`std';

local dif = `est';

qui replace __xx = `pl1' in `opos';
qui replace __yy = `pl2' in `opos';
qui replace __zz = `est' in `opos';
qui replace __st = `std' in `opos';
qui replace __lb = `llb'  in `opos';
qui replace __ub = `lub'  in `opos';


if(`tgr'==1) {;
local ldif = round(`dif' ,0.0000000000001); 
local lub  = round(`lub' ,0.0000000000001); 
local llb  = round(`llb' ,0.0000000000001);
};

if(`tgr'==2) {;
local ldif = -1*(`dif'<0)+1*(`dif'>=0)  ;
local llb  = -1*(`llb'<0)+1*(`llb'>=0)  ;
local lub  = -1*(`lub'<0)+1*(`lub'>=0)  ;
};


qui replace _zz= "`ldif'" in `pos';
qui replace _lb= "`llb'"  in `pos';
qui replace _ub= "`lub'"  in `pos';

qui replace _xx=string(`pl1')     in `pos';
qui replace _yy=string(`pl2')     in `pos';


local pos=`pos'+1;
local opos=`opos'+1;
local comp=`comp'+1;
if( `comp' >=`prog1' ) {;
dis ".", _continue;
if( `comp' >=`prog2') {;
    dis "`com2':100";
    local prog2=`prog2'+`pas2'; 
    local com2=`com2'+10;
  };
 local prog1=`prog1'+`pas1';
};


};
local pos=`pos'+1;


};
};




end;




#delim ;
set more off;
capture program drop sdom2;
program define sdom2, rclass;
version 9.2;
syntax namelist [,  HSize(string)  
AL1(real 0)  AL2(real 0)   
MIN1(real 0) MAX1(real 10000) PAR1(int 20)
MIN2(real 0) MAX2(real 10000) PAR2(int 20) 
LEVEL(real 95) CONF(string) PROCESS(int 1) TGR(int 1)];

tokenize `namelist';


gen  _td1=`min1'+(_n-1)*(`max1'-`min1')/`par1';
gen  _td2=`min2'+(_n-1)*(`max2'-`min2')/`par2';




tempvar num1 num2; 



qui _dasp_df;
local fr=`r(N_units)'-`r(N_strata)';
local lvl=(100-`level')/100;
if ("`conf'"=="ts") local lvl=`lvl'/2;
local tt=invttail(`fr',`lvl');
 
gen  _xx =" ";
gen  _yy =" ";
gen  _zz =" ";
gen  _st =" ";
gen  _lb =" ";
gen  _ub =" ";

gen __xx=0;
gen __yy=0;
gen __zz=0;
gen __st=0;
gen __lb=0;
gen __ub=0;

gen ___va=0;
gen ___zz=0;

local pos=1;
local opos=1;
local part1=`par1'+1;
local part2=`par2'+1;

local minob=(`part1'+1)*(`part2'+1);
qui count;
if (`r(N)'<`minob') set obs `minob';


/* dis `band1' "  "`band2'; */

local pas1=((`part1' * `part2')/100);
local pas2=(`part1' * `part2')/10;

local prog1=`pas1';
local prog2=`pas2';

local comp=1;
local com2=10;
dis "ESTIMATION IN PROGRESS: Distribution `process'";


_dasp_dbd `1' `2', mode(one) part1(`part1') part2(`part2') h1(`hsize') al1(`al1') al2(`al2');
if (r(ok)==0) {;
forvalues i=1/`part1' {; 
forvalues j=1/`part2' {;
local pl1 = _td1[`i'];
local pl2 = _td2[`j'];

qui replace _xx=string(`pl1')     in `pos';
qui replace _yy=string(`pl2')     in `pos';

qui replace __xx = `pl1' in  `opos';
qui replace __yy = `pl2' in  `opos';

cap drop `num1' `num2';
qui gen  `num1'=0;
qui gen  `num2'=0;

if (`al1' == 0 & `al2' == 0  )   qui replace   `num1' =        (`pl1'> `1')*(`pl2'> `2');
if (`al1' ~= 0 | `al2' ~= 0  )   qui replace   `num1' =        ((`pl1'-`1')/`pl1')^`al1'*((`pl2'-`2')/`pl2')^`al2'  if (`pl1'>`1') & (`pl2'>`2');




qui replace   `num1' = `num1'*`hsize';


qui svy: ratio  `num1'/`hsize';

cap matrix drop _aa;
matrix _aa=e(b);
local est = el(_aa,1,1);
matrix _vv=e(V);
local var = el(_vv,1,1);



qui replace ___zz = `est'  in `pos';
qui replace ___va = `var'  in `pos';




local pos=`pos'+1;
local opos=`opos'+1;
local comp=`comp'+1;
if( `comp' >=`prog1' ) {;
dis ".", _continue;
if( `comp' >=`prog2') {;
    dis "`com2':100";
    local prog2=`prog2'+`pas2'; 
    local com2=`com2'+10;
  };
 local prog1=`prog1'+`pas1';
};


};
local pos=`pos'+1;


};
};


local kk=(`par1'+1)*(`par2'+2);

if (`process'==1){;
preserve;
keep __xx __yy ___zz ___va;
rename __xx __xx1; 
rename __yy __yy1;
rename ___zz ___zz1;
rename ___va ___va1;
qui keep in 1/`kk'; 
qui save `"`c(tmpdir)'/__dasp_sdom2.dta"', replace;
restore;
};


if (`process'==2){;
qui merge using `"`c(tmpdir)'/__dasp_sdom2.dta"';
cap erase `"`c(tmpdir)'/__dasp_sdom2.dta"';

local zzz=invnorm(`lvl');
/* the difference P2 - P1, as when the two distributions are in the same data (DASP 3.10; it was P1 - P2) */
_dasp_dbd, mode(diff) part1(`part1') part2(`part2') zzz(`zzz') tgr(`tgr');




};







end;








capture program drop dombdpov;
program define dombdpov, rclass;
version 9.2;

syntax  namelist(min=4 max=4) [, 
FILE1(string) FILE2(string) 
HSize1(string) HSize2(string) 
ALPHA1(real 0)  ALPHA2(real 0)
COND1(string)   COND2(string) 
LAB1(string)    LAB2(string) 
LEVEL(real 95) CONF(string)
DIF(int 1) LB(int 0) UB(int 0)
LRES(int  0) SRES(string) SRESG(string) 
MIN1(real 0) MAX1(real 10000) PAR1(int 20)
MIN2(real 0) MAX2(real 10000) PAR2(int 20) 
TITLE(string)
SGEMF(string)
TGR(int 1)
GIFTIT(int 1)
WIRE WIREframe MESH DGRA(int 1) DEC(int 6) SGRA(string) CUT(string)
];
/* One file only: the other distribution is the data in memory, kept in a temporary file before any use of the
   file given (DASP 3.10; before, with file1() alone, the data in memory were replaced by file1 and the command
   compared file1 with itself). */
tempfile _dasp_mem;
if ((`"`file1'"'=="") + (`"`file2'"'=="") == 1) {;
 cap qui save `_dasp_mem';
 if _rc {; di as err "One distribution is the data in memory, but they cannot be kept (no data in memory?)."; exit 459; };
 if (`"`file1'"'=="") local file1 `"`_dasp_mem'"';
 if (`"`file2'"'=="") local file2 `"`_dasp_mem'"';
};


preserve;
if ("`conf'"=="")  local conf="ts";

qui count;
local minobs=(`par1'+2)*(`par2'+1); 

if (`r(N)'<`minobs') qui set obs `minobs';
	
tokenize `namelist';



if ( (`"`file1'"'=="" & `"`file2'"'=="") | (`"`file1'"'==`"`file2'"')  ) {;
if (`"`file1'"'~="") use `"`file1'"', replace;


tempvar cd1;
cap drop _ths1;
qui gen _ths1=1;
if ( "`hsize1'"!="") qui replace _ths1=`hsize1';
if ( "`cond1'"!="") {;
gen `cd1'=`cond1';
qui replace _ths1=_ths1*`cd1';
qui sum `cd1';
if (`r(sum)'==0) {;
dis as error " With the condition(s) of distribution_1, the number of observations is 0.";
exit;
};
};

tempvar cd2;
cap drop _ths2;
qui gen _ths2=1;
if ( "`hsize2'"!="") qui replace _ths2=`hsize2';
if ( "`cond2'"!="") {;
gen `cd2'=`cond2';
qui replace _ths2=_ths2*`cd2';
qui sum `cd2';
if (`r(sum)'==0) {;
dis as error " With the condition(s) of distribution_2, the number of observations is 0.";
exit;
};
};


_dasp_wvar;
if ( "`r(settings)'"==", clear") qui svyset _n, vce(linearized);

sdom2d `namelist'  ,  hsize1(_ths1) hsize2(_ths2) 
min1(`min1') max1(`max1') par1(`par1')
min2(`min2') max2(`max2') par2(`par2')
al1(`alpha1') al2(`alpha2') 
level(`level') conf(`conf') tgr(`tgr');





};


// second stage

if !( (`"`file1'"'=="" & `"`file2'"'=="") | (`"`file1'"'==`"`file2'"')  ) {;

if ("`file1'" !="") use `"`file1'"', replace;
tempvar cd1;
cap drop _ths1;
qui gen _ths1=1;

if ( "`hsize1'"!="") qui replace _ths1=`hsize1';
global counter=0;
if ( "`cond1'"!="") {;
gen `cd1'=`cond1';
qui replace _ths1=_ths1*`cd1';
qui sum `cd1';
if (`r(sum)'==0) {;
dis as error " With the condition(s) of distribution_1, the number of observations is 0.";
exit;
};
};


_dasp_wvar;
if ( "`r(settings)'"==", clear") qui svyset _n, vce(linearized);

sdom2 `1' `2' ,  hsize(_ths1) 
min1(`min1') max1(`max1') par1(`par1')
min2(`min2') max2(`max2') par2(`par2')
al1(`alpha1') al2(`alpha2') 
level(`level') conf(`conf') process(1) tgr(`tgr');



if ("`file2'" !="") use `"`file2'"', replace;
global counter=50;
tempvar cd2;
cap drop _ths2;
qui gen _ths2=1;
if ( "`hsize2'"!="") qui replace _ths2=`hsize2';
if ( "`cond2'"!="") {;
gen `cd2'=`cond2';
qui replace _ths2=_ths2*`cd2';
qui sum `cd2';
if (`r(sum)'==0) {;
dis as error " With the condition(s) of distribution_2, the number of observations is 0.";
exit;
};
};
_dasp_wvar;
if ( "`r(settings)'"==", clear") qui svyset _n, vce(linearized);
sdom2 `3' `4' ,  hsize(_ths2) 
min1(`min1') max1(`max1') par1(`par1')
min2(`min2') max2(`max2') par2(`par2')
al1(`alpha1') al2(`alpha2') 
level(`level') conf(`conf') process(2) tgr(`tgr');





};

dis "END: WAIT FOR THE GRAPH...";

local kk=(`par1'+1)*(`par2'+2);
qui keep in 1/`kk'; 



local mylist = "__xx __yy __zz __st  __lb  __ub";
if( "`sresg'" ~= "") {;
outfile _xx _yy _lb _zz _ub  using `"`sresg'"',  noquote replace;
};
local kk=(`par1'+1)*(`par2'+1);
/* sres(): the points of the grid only (before, the file had (par1+1) more lines, all at zero) */
if( "`sres'" ~= "") {;
tempfile _sall;
qui save `_sall';
qui keep in 1/`kk';
qui keep `mylist';
save `"`sres'"', replace;
qui use `_sall', clear;
};
/* DASP 3.10: the figures are drawn by the web browser, as in DAAP (_dasp_3d) */
if ("`sgemf'"~="" & `"`sgra'"'=="") {;
 local sgra `"`sgemf'"';
 dis as txt "(sgemf(): the EMF or GIF picture is no longer produced; the page of the figure is saved instead.)";
};
if (`dgra'==1 | `"`sgra'"'~="") {;
 if ("`lab1'"=="") local  lab1 = "Dimension 1";
 if ("`lab2'"=="") local  lab2 = "Dimension 2";
 if ("`title'"=="") local title = "Bi-dimensional poverty dominance";
 local wire = cond("`wire'`wireframe'"~="", "wire", "");
 local mesh = cond("`mesh'"~="", "mesh", "");
 /* the page holds the three surfaces: the 3-D views show first those of dif(), lb(), ub() (the others are in
    the legend), the 2-D view shows the three maps one after the other; the cut at zero is ready (cut(#) shows it) */
 local shw "`=(`dif'==1)' `=(`lb'==1)' `=(`ub'==1)'";
 if ("`shw'"=="0 0 0") local shw "1 0 0";
 local cutopt "cut(0) cutoff";
 if (`"`cut'"'~="") local cutopt "cut(`cut')";
 _dasp_3d __xx __yy __zz __lb __ub in 1/`kk', names("Difference (P2 - P1)|Lower bound|Upper bound") title(`"`title'"')
  xtitle(`"`lab1'"') ytitle(`"`lab2'"') ztitle("P2 - P1") tgr(`tgr') `wire' `mesh' diverging show(`shw') `cutopt'
  colors(black red blue) saving(`"`sgra'"') cmd(dombdpov) view(`dgra');
};
   

     

/************************/


if( `lres' == 1) {;
set more off;
local kk=(`par1'+1)*(`par2'+1);
qui keep in 1/`kk';
local sep = `par1'+1;
format __zz __st __lb __ub %12.`dec'f;
list `mylist', separator(`sep') ;
};


restore;

end;



