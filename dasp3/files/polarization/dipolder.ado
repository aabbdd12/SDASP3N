/*************************************************************************/
/* DASP  : Distributive Analysis Stata Package  (version 2.3)            */
/*************************************************************************/
/* Conceived and programmed by Dr. Araar Abdelkrim   (2006-2012)          */
/* Universite Laval, Quebec, Canada                                      */
/* email : aabd@ecn.ulaval.ca                                            */
/* Phone : 1 418 656 7507                                                */
/*************************************************************************/
/* module  : dipolder                                                     */
/*************************************************************************/


#delim cr;

cap program drop opth                    
program define opth, rclass 
version 9.2
preserve             
args fw x                        
qui su `x' [aw=`fw'], detail            
local tmp = (`r(p75)'-`r(p25)')/1.34                           
local tmp = (`tmp'<`r(sd)')*`tmp'+(`tmp'>=`r(sd)')*`r(sd)'     
local h   = 0.9*`tmp'*_N^(-1.0/5.0)                            
return scalar h =  `h' 
restore 
end

cap program drop oph                    
program define oph, rclass  
version 9.2
args w y m alpha                     
qui su `y' [aw=`w'], detail  
 if (`r(skewness)'>6) local m = 2     
local h  = 0 
      if (`m'==1)  local h = 4.7*_N^-0.5*`r(sd)'*`alpha'^(0.1) // is equal to25
else if  (`m'==2) {
local inter=(`r(p75)'-`r(p25)')
tempvar ly
gen `ly'=ln(`y')
qui sum `ly' [aw=`w']
local ls=`r(sd)'
local h = _N^-0.5 * `inter' * (3.76 + 14.7 *`ls')/((1+1.09*0.0001*`ls')^(7268+15323*`alpha'))
} // is equal to26                 
return scalar h = `h'
end


cap program drop fkerv
program define fkerv, rclass
args w y h alpha dname
cap drop _fker
qui gen double _fker = 1
if (`alpha'>0) {
_dasp_kern
mata: _dk_fker("`y'", "`w'", `h', `alpha', "_fker")
}
end




#delim ;
cap program drop dipolder2;  
program define dipolder2, rclass sortpreserve;     
version 9.2;         
syntax varlist (min=1 max=1) [, HSize(varname) HWeight(varname) 
HGroup(varname) ALpha(real 0.5) FAST(int 0)  BAND(string)
GNumber(int -1) dname(string) CI(real 5)  CONF(string) LEVEL(real 95) VAB(real 0) ];
tokenize `varlist';
sort `1', stable;

                       qui drop if `1'>=. ;
if ("`hsize'"  !="")   qui drop if `hsize'>=.;
if ("`hweight'"!="")   qui drop if `hweight'>=.;
tempvar  hs sw fw ;
gen `sw'=1;
gen `hs'=1;

if ("`hsize'"!="")     qui replace `hs' = `hsize';
tempvar _in;
if ("`hgroup'" != "")  qui gen    `_in' = (`hgroup' == `gnumber');
if ("`hgroup'" != "")  qui replace `hs' = `hs' * `_in';
if ("`hweight'"!="")   qui replace `sw'=`hweight';

gen `fw'=`hs'*`sw';
tempvar smw smwy l1smwy aa ca;
gen `smw'  =sum(`fw');
gen `smwy' =sum(`1'*`fw');
gen `l1smwy'=0;
local mu=`smwy'[_N]/`smw'[_N];
local suma=`smw'[_N];
qui count;
qui replace `l1smwy' = `smwy'[_n-1] if _n >= 2;

qui gen `aa'=`mu'+`1'*((1.0/`smw'[_N])*(2.0*`smw'-`fw')-1.0) - (1.0/`smw'[_N])*(2.0*`l1smwy'+`fw'*`1'); 


oph `fw' `1' 1 `alpha';
local h = `r(h)';
if ("`band'"!="")  local h = `band';
fkerv `fw' `1' `h' `alpha' "`dname'";
gen `ca' = _fker*`aa';  

 qui sum `ca' [aw=`fw'], meanonly; 
local polder=`r(mean)'/(2.0*`mu'^(1.0-`alpha'));
local tempo = r(mean);


tempvar vec_a vec_b vec_c theta v1 v2 sv1 sv2;
qui count;

            local mfx=0;
            local fx=0;
           
            gen `v1'=`fw'*_fker*`1';
            gen `v2'=`fw'*_fker;
            gen `sv1'=sum(`v1');
            gen `sv2'=sum(`v2') ;
            qui replace `v1'=`sv1'[`r(N)']   in 1;
		qui replace `v2'=`sv2'[`r(N)']   in 1;
            qui replace `v1' = `sv1'[`r(N)']-`sv1'[_n-1] if _n >= 2;
qui replace `v2' = `sv2'[`r(N)']-`sv2'[_n-1] if _n >= 2; 
           
                gen `theta'=`v1'-`v2'*`1';
                qui replace `theta' = `theta'*(2.0/`suma') in 1/l;
tempvar _cum;
qui gen double `_cum' = sum(`fw'*_fker);
local mfx = `mfx' + `_cum'[_N];
tempvar _cum;
qui gen double `_cum' = sum(`fw'*`1'*_fker);
local fx = `fx' + `_cum'[_N];

            
            local mfx=`mfx'/`suma';
            local fx=`fx'/`suma';   
            gen `vec_a'= `hs'*((1.0+`alpha')*`ca'+(`1'*`mfx'-`fx')+`theta'-(1.0+`alpha')*(`tempo'));
            gen `vec_b'= `hs'*`1'   ;                                                                    
            gen `vec_c'= `hs' ;  
               



local est = `polder';

qui svy:mean `vec_a' `vec_b' `vec_c';
matrix res=e(b);
local s1=el(res,1,1);
local s2=el(res,1,2);
local s3=el(res,1,3);

local v1=1/(`s2'^(1.0-`alpha')*`s3'^`alpha');
local v2=`s1'*(`alpha'-1.0)/(`s2'^(2.0-`alpha')*(`s3'^`alpha') );
local v3=-(`alpha')*`s1'/(`s2'^(1.0-`alpha')*`s3'^(`alpha'+1.0));

matrix grad = (`v1',`v2',`v3');
matrix vv=grad*e(V)*grad';
local std= el(vv,1,1)^0.5/2.0 ;


qui _dasp_df;
local fr=`r(N_units)'-`r(N_strata)';
local lvl=(100-`level')/100;
if ("`conf'"=="ts") local lvl=`lvl'/2;
local tt=invttail(`fr',`lvl');


return scalar est  = `est';
return scalar std  = `std';
return scalar lb   = `est' - `tt'*`std';
return scalar ub   = `est' + `tt'*`std';
return scalar df   = `fr';

if (`vab'==1) {;
qui gen __va=`vec_a';
qui gen __vb=`vec_b';
qui gen __vc=`vec_c';
return scalar gr1  = `v1';
return scalar gr2  = `v2';
return scalar gr3  = `v3';
};

end;     





capture program drop dipolder;
program define dipolder, eclass;
version 9.2;
syntax  namelist(min=2 max=2) [, 
FILE1(string) FILE2(string) 
HSize1(string) HSize2(string)
COND1(string)  COND2(string)
ALpha(real 0.5) FAST(int 0)  
LEVEL(real 95) CONF(string) TEST(string) DEC(int 6) BAND(string) *];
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


global indica=3;
tokenize `namelist';
if ("`conf'"=="")          local conf="ts";

preserve;
local indep = ( (`"`file1'"'=="" & `"`file2'"'=="") | (`"`file1'"'==`"`file2'"')  );
local vab=0;
if ( (`"`file1'"'=="" & `"`file2'"'=="") | (`"`file1'"'==`"`file2'"')  ) local vab=1;
if ("`file1'" !="") use `"`file1'"', replace;
tempvar cd1;
tempvar ths1;
qui gen `ths1'=1;

if ( "`hsize1'"!="") qui replace `ths1'=`hsize1';

if ( "`cond1'"!="") {;
gen `cd1'=`cond1';
qui replace `ths1'=`ths1'*`cd1';
qui sum `cd1';
if (`r(sum)'==0) {;
dis as error " With the condition(s) of distribution_1, the number of observations is 0.";
exit;
};
};

qui svyset ;
if ( "`r(settings)'"==", clear") qui svyset _n, vce(linearized);

local hweight1=""; 
_dasp_wvar; 
local hweight1=`"`e(wvar)'"';
cap ereturn clear; 

dipolder2 `1' , hweight(`hweight1') hsize(`ths1') alpha(`alpha') fast(`fast') conf(`conf') level(`level') vab(`vab') dname("Distribution 1") band(`band') ;

if (`vab'==1) {;
tempvar va vb vc;
qui gen `va'=__va;
qui gen `vb'=__vb;
qui gen `vc'=__vc;
qui drop __va __vb __vc;
global v1 = `r(gr1)';
global v2 = `r(gr2)';
global v3 = `r(gr3)';
};
matrix _res_d1  =(`r(est)',`r(std)',`r(lb)',`r(ub)', `r(df)') ;


if ("`file2'" !="" & `vab'!=1) use `"`file2'"', replace;
tempvar cd2 ths2;
qui gen `ths2'=1;
if ( "`hsize2'"!="") qui replace `ths2'=`hsize2';
if ( "`cond2'"!="") {;
gen `cd2'=`cond2';
qui replace `ths2'=`ths2'*`cd2';
qui sum `cd2';
if (`r(sum)'==0) {;
dis as error " With the condition(s) of distribution_2, the number of observations is 0.";
exit;
};
};
qui svyset ;
if ( "`r(settings)'"==", clear") qui svyset _n, vce(linearized);
local hweight2=""; 
_dasp_wvar; 
local hweight2=`"`e(wvar)'"';
cap ereturn clear; 



dipolder2 `2' , hweight(`hweight2') hsize(`ths2') alpha(`alpha') fast(`fast') conf(`conf') level(`level') vab(`vab') dname("Distribution 2") band(`band');
if (`vab'==1) {;
tempvar vd ve vf;
qui gen `vd'=__va;
qui gen `ve'=__vb;
qui gen `vf'=__vc;
qui drop __va __vb __vc;
global v4 = -`r(gr1)';
global v5 = -`r(gr2)';
global v6 = -`r(gr3)';
};



matrix _res_d2 =(`r(est)',`r(std)',`r(lb)',`r(ub)', `r(df)' );
local dif = el(_res_d2,1,1)-el(_res_d1,1,1);
local std = (el(_res_d1,1,2)^2+el(_res_d2,1,2)^2)^0.5;
if (`vab'==1) {;
qui svy: mean `va' `vb' `vc' `vd' `ve' `vf' ;
matrix grad = ($v1,$v2,$v3,$v4,$v5,$v6);
matrix vv=grad*e(V)*grad';
local std= el(vv,1,1)^0.5/2.0 ;
}; 
local sdif=`std';

local index = "Duclos, Esteban and Ray index of polarization (2004) (DER)";
local tyind1="DER_Dis1";
local tyind2="DER_Dis2";

dis  "dec = `dec'";
      tempname table;
	.`table'  = ._tab.new, col(5);
	.`table'.width  24|16 16 16 16 ;
	.`table'.strcolor . . yellow . . ;
	.`table'.numcolor yellow yellow . yellow yellow;
	.`table'.numfmt %16.0g  %16.`dec'f  %16.`dec'f %16.`dec'f %16.`dec'f ;
      di _n as text in white "{col 5}Index            :  `index' index";
      di as text     "{col 5}Paremeter alpha  :  `alpha'";
       
local est1=el(_res_d1,1,1);
local est2=el(_res_d2,1,1);

local std1=el(_res_d1,1,2);
local std2=el(_res_d2,1,2);

local df1=el(_res_d1,1,5);
local df2=el(_res_d2,1,5);
     




_dasp_dif_table `2' `2', 
name1("`tyind1'")          name2("`tyind2'")
m1(`est1')            m2(`est2')
s1(`std1')            s2(`std2')
df1(`df1')            df2(`df2')
dif(`dif') sdif(`sdif')
level(`level') conf(`conf') indep(`indep') test(`test');


restore;
ereturn clear;
ereturn matrix d1 = _res_d1;
ereturn matrix d2 = _res_d2;


cap matrix drop _res_d1;
cap matrix drop _res_d2;

end;



