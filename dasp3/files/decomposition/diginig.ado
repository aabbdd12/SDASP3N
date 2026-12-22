/*************************************************************************/
/* DASP  : Distributive Analysis Stata Package  (version 2.3)            */
/*************************************************************************/
/* Conceived and programmed by Dr. Araar Abdelkrim  (2006-2012)          */
/* Universite Laval, Quebec, Canada                                      */
/* email : aabd@ecn.ulaval.ca                                            */
/* Phone : 1 418 656 7507                                                */
/*************************************************************************/


capture program drop nargs
program define nargs, rclass
version 9.2
syntax varlist(min=0)
quietly {
tokenize `varlist'
local k = 1
mac shift
while "``k''" ~= "" { 
local k = `k'+1 
}
}
global indica=`k'
end



#delim ;
cap program drop digini2;  
program define digini2, rclass ;    
version 9.2;         
syntax varlist (min=1 max=1) [, HSize(varname) HWeight(varname) HGroup(varname)  GNumber(int -1) TYPE(string)];
preserve;
tokenize `varlist';
                     qui drop if `1'>=. ;
if ("`hsize'"!="")   qui drop if `hsize'>=.;
if ("`hweight'"!="") qui drop if `hweight'>=.;

tempvar  hs0 hs fw fw0  sw sw0;


gen `hs0'=1;
if ("`hsize'"!="")      qui replace `hs0'  = `hsize';
gen `fw0'= `hs0';
if ("`hweight'"!= "")   qui replace `fw0'  = `fw0'*`hweight';

gen `hs'=`hs0';
gen `fw'=`fw0';

tempvar _in;
if ("`hgroup' "!= "")  {;
 qui replace `hs' = `hs' * (`hgroup' == `gnumber');
 qui replace `fw' = `fw' * (`hgroup' == `gnumber');
};


//=================
if ("`rank'"=="") sort `1', stable;
if ("`rank'"!="") sort `rank' , stable;


tempvar smw smwy l1smwy ca;
gen `smw'  =sum(`fw');
gen `smwy' =sum(`1'*`fw');
gen `l1smwy'=0;
local mu=`smwy'[_N]/`smw'[_N];
local suma=`smw'[_N];
qui count;
qui replace `l1smwy'=`smwy'[_n-1]  in 2/`r(N)';

gen `ca'=`mu'+`1'*((1.0/`smw'[_N])*(2.0*`smw'-`fw')-1.0) - (1.0/`smw'[_N])*(2.0*`l1smwy'+`fw'*`1'); 
qui sum `ca' [aw=`fw'], meanonly; 
local gini=`r(mean)'/(2.0*`mu');
if  ("`type'" == "abs") local gini=`r(mean)'/(2.0);
local xi = `r(mean)';
tempvar vec_a vec_b theta v1 v2 sv1 sv2;
qui count;

         
            local fx=0;
            gen `v1'=`fw'*`1';
            gen `v2'=`fw';
            gen `sv1'=sum(`v1');
            gen `sv2'=sum(`v2') ;
            qui replace `v1'=`sv1'[`r(N)']   in 1;
		    qui replace `v2'=`sv2'[`r(N)']   in 1;
            qui replace `v1'=`sv1'[`r(N)']-`sv1'[_n-1]       in 2/`r(N)';
		    qui replace `v2'=`sv2'[`r(N)']-`sv2'[_n-1]       in 2/`r(N)';
           
            gen `theta'=`v1'-`v2'*`1';
            qui replace `theta'=`theta'*(2.0/`suma')  in 1/`=_N'; 
            tempvar fxvar;
            qui gen `fxvar'=sum(`fw'*`1');
            local fx = `fxvar'[`=_N']/`suma';
            qui  gen `vec_a' = `hs'*((1.0)*`ca'+(`1'-`fx')+`theta'-(1.0)*(`xi'));
            qui  gen `vec_b' =  2*`hs'*`1';

if  ("`type'" == "abs") qui replace `vec_b' =  2*`hs';

tempvar smw smwy l1smwy ca;
gen `smw'  =sum(`fw0');
gen `smwy' =sum(`1'*`fw0');
gen `l1smwy'=0;
local mu=`smwy'[_N]/`smw'[_N];
local suma=`smw'[_N];
qui count;
qui replace `l1smwy'=`smwy'[_n-1]  in 2/`r(N)';


gen `ca'=`mu'+`1'*((1.0/`smw'[_N])*(2.0*`smw'-`fw0')-1.0) - (1.0/`smw'[_N])*(2.0*`l1smwy'+`fw0'*`1'); 
qui sum `ca' [aw=`fw0'], meanonly; 
local gini0=`r(mean)'/(2.0*`mu');
local xi0 = `r(mean)';
tempvar vec_c vec_d theta v1 v2 sv1 sv2;
qui count;

         
            local fx=0;
            gen `v1'=`fw0'*`1';
            gen `v2'=`fw0';
            gen `sv1'=sum(`v1');
            gen `sv2'=sum(`v2') ;
            qui replace `v1'=`sv1'[`r(N)']   in 1;
		qui replace `v2'=`sv2'[`r(N)']   in 1;

            qui replace `v1'=`sv1'[`r(N)']-`sv1'[_n-1]       in 2/`r(N)';
		    qui replace `v2'=`sv2'[`r(N)']-`sv2'[_n-1]       in 2/`r(N)';
            gen `theta'=`v1'-`v2'*`1';

           qui replace `theta'=`theta'*(2.0/`suma')  in 1/`=_N';            
            tempvar fxvar;
            qui gen `fxvar'=sum(`fw0'*`1');
            local fx = `fxvar'[`=_N']/`suma';
            gen `vec_c' = `hs0'*((1.0)*`ca'+(`1'-`fx')+`theta'-(1.0)*(`xi0'));
            if ("`type'"=="")     gen `vec_d' =  2*`hs0'*`1';
	      if ("`type'"=="abs")  gen `vec_d' =  2*`hs0';

qui svy: ratio `vec_c'/`vec_d';
cap drop matrix _aa;
matrix _aa=e(b);
return scalar gini =el(_aa,1,1);
cap drop matrix _vv;
matrix _vv=e(V);
return scalar stdg =el(_vv,1,1)^0.5;
cap drop matrix _vv;


//=================

tempvar vec_aa vec_bb vec_cc vec_dd;

gen   `vec_aa' = `hs0';           
gen   `vec_bb' = `hs0'*`1';  
gen   `vec_cc' = `hs';
gen   `vec_dd' = `hs'*`1';



qui svy: mean `vec_a' `vec_b' `vec_c' `vec_d' `vec_aa' `vec_bb' `vec_cc' `vec_dd'  ;
cap drop matrix _aa;
matrix _aa=e(b);
global ws1=el(_aa,1,1);
global ws2=el(_aa,1,2);
global ws3=el(_aa,1,3);
global ws4=el(_aa,1,4);
global ws5=el(_aa,1,5);
global ws6=el(_aa,1,6);
global ws7=el(_aa,1,7);
global ws8=el(_aa,1,8);

///Gini index

local est1= $ws1/$ws2;
cap drop matrix mat;
matrix mat=e(V);
cap drop matrix gra;
matrix gra=
(
1/$ws2\
-$ws1/$ws2^2\
0\
0\
0\
0\
0\
0
);
cap matrix drop _zz;
matrix _zz=gra'*mat*gra;
local std1= el(_zz,1,1)^0.5; 

return scalar est1 = `est1';
return scalar std1 = `std1';


/// Pop. Share

local est2= $ws7/$ws5;
cap drop matrix gra;
matrix gra=
(
0\
0\
0\
0\
-$ws7/$ws5^2\
0\
1/$ws5\
0
);
cap matrix drop _zz;
matrix _zz=gra'*mat*gra;
local std2= el(_zz,1,1)^0.5;  

return scalar est2 = `est2';
return scalar std2 = `std2';


/// Inc. Share

local est3= $ws8/$ws6;
cap drop matrix gra;
matrix gra=
(
0\
0\
0\
0\
0\
-$ws8/$ws6^2\
0\
1/$ws6
);
cap matrix drop _zz;
matrix _zz=gra'*mat*gra;
local std3= el(_zz,1,1)^0.5;  

return scalar est3 = `est3';
return scalar std3 = `std3';




if ("`type'"=="") {;
/// Abs. Cont
local est4= 0.5*(($ws1*$ws7)/($ws5*$ws6));
cap drop matrix gra;
matrix gra=
(
($ws7)/($ws5*$ws6)\
0\
0\
0\
-($ws1*$ws7)/($ws5^2*$ws6)\
-($ws1*$ws7)/($ws6^2*$ws5)\
($ws1)/($ws5*$ws6)\
0
);
cap matrix drop _zz;
matrix _zz=gra'*mat*gra;
local std4= 0.5*el(_zz,1,1)^0.5;  

return scalar est4 = `est4';
return scalar std4 = `std4';


/// Rel. Cont

local est5= ($ws1*$ws7)/($ws5*$ws3);
cap drop matrix gra;
matrix gra=
(
$ws7/($ws5*$ws3)\
0\
-($ws1*$ws7)/($ws3^2*$ws5)\
0\
-($ws1*$ws7)/($ws5^2*$ws3)\
0\
($ws1)/($ws5*$ws3)\
0
);

cap matrix drop _zz;
matrix _zz=gra'*mat*gra;
local std5= el(_zz,1,1)^0.5;  

return scalar est5 = `est5';
return scalar std5 = `std5';


};


if ("`type'"=="abs") {;
/// Abs. Cont
local est4= (($ws1*$ws7^2)/($ws5^2*$ws2));
cap drop matrix gra;
matrix gra=
(
($ws7^2)/($ws5^2*$ws2)\
-($ws1*$ws7^2)/($ws2^2*$ws5^2)\
0\
0\
-(2*$ws1*$ws7^2)/($ws5^3*$ws2)\
0\
(2*$ws7*$ws1)/($ws5^2*$ws2)\
0
);
cap matrix drop _zz;
matrix _zz=gra'*mat*gra;
local std4= el(_zz,1,1)^0.5;  

return scalar est4 = `est4';
return scalar std4 = `std4';


/// Rel. Cont

local est5= ($ws1*$ws7)/($ws5*$ws3);
cap drop matrix gra;
matrix gra=
(
$ws7/($ws5*$ws3)\
0\
-($ws1*$ws7)/($ws3^2*$ws5)\
0\
-($ws1*$ws7)/($ws5^2*$ws3)\
0\
($ws1)/($ws5*$ws3)\
0
);

cap matrix drop _zz;
matrix _zz=gra'*mat*gra;
local std5= el(_zz,1,1)^0.5;  

return scalar est5 = `est5';
return scalar std5 = `std5';


};




return scalar mug   = $ws8/$ws7;

end;     








cap program drop diginig;
program define diginig, rclass;
/* the estimates of the user (e()) are put aside: given back at the end, unless the command leaves its own; the tables drawn are kept for e() */
local _full0 `"`0'"';
tempname _ue;
_estimates hold `_ue', restore nullok;
global dasp_hold "`_ue'";
_dasp_tab keep;
syntax varlist (min=1 max=1) [, 
HGroup(varname) HSize(varname)  STE(string) dec(int 4)
LEVEL(real 95) DSTE(int 1) TYPE(string)
XFIL(string) XSHE(string) XLAN(string) XTIT(string) MODREP(string) DGRA(int 0) SGRA(string) EGRA(string) GVAL(string) *];
local _full0 `"`0'"';
if ("`hgroup'"=="") {;
di as err "option hgroup() is required: the variable of the groups";
exit 198;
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
diginig `_full0';
return add;
exit;
};
if ("`hgroup'"!="") _dasp_hgnum `hgroup';
if (!inlist("`type'", "", "nor", "abs")) {;
di as err "type(`type') is not an index of diginig: write nor (the Gini index) or abs (the absolute Gini index)";
exit 198;
};
if ("`type'" == "nor") local type "";

#delim cr;
version 9.2

cap drop if `1'==.;
cap drop if `hgroup'==.;


if ("`hgroup'"!="") {
preserve
capture {
local lvgroup:value label `hgroup'
if ("`lvgroup'"!="") {
uselabel `lvgroup' , replace
qui count
forvalues i=1/`r(N)' {
local tem=value[`i']
local grlab`tem' = label[`i']
}
}
}
restore
preserve
qui tabulate `hgroup', matrow(gn)
svmat long gn
global indica=r(r)
tokenize `varlist'
}
if ("`hgroup'"=="") {
tokenize `varlist'
_nargs    `varlist'
preserve
}


global indica=r(r)

_dasp_wvar
if ( "`r(settings)'"==", clear") qui svyset _n, vce(linearized)
local ll=length("`1': `grlab`1''")

local hweight=""
_dasp_wvar
local hweight=`"`e(wvar)'"'
cap ereturn clear
tempvar fw
quietly{
gen `fw'=1
if ("`hsize'"  ~="")     replace `fw'=`fw'*`hsize'
if ("`hweight'"~="")     replace `fw'=`fw'*`hweight'
}


tempvar _muk
qui gen `_muk'=0

qui count

qui sum `fw'
local suma = `r(sum)'

cap drop component Pop_Share Rel_Contr Abs_Contr Total
#delim ;
tempvar Variable EST EST1 EST2 EST3 EST4 EST5 STE STE1 STE2 STE3 STE4 STE5;
qui gen `Variable'="";
qui gen `EST'=.;
qui gen `STE'=.;

qui gen `EST2'=.;
qui gen `STE2'=.;

qui gen `EST3'=.;
qui gen `STE3'=.;

qui gen `EST4'=.;
qui gen `STE4'=.;

qui gen `EST5'=.;
qui gen `STE5'=.;

local t1=0;
local t2=0;
local t3=0;
local t4=0;
local t5=0;
local acon=0;
local rcon=0;

#delim cr;
local nobsa=$indica+1
forvalues k = 1/$indica {
local kk = gn1[`k']
local ttt=gn1[`k']

local k1= (`k'-1)*2+1
local k2= (`k'-1)*2+2
local kk1 = `k2'+1
local kk2 = `k2'+2
local kk3 = `k2'+3
local kk4 = `k2'+4
local kk5 = `k2'+5
local kk6 = `k2'+6
local kk7 = `k2'+7
local kk8 = `k2'+8
qui count
if `r(N)' < `kk8' qui set obs `kk8' 
digini2 `1', hw(`hweight') hs(`hsize') hgroup(`hgroup') gnumber(`ttt') type(`type')

#delim ;
local t1=`t1'+`r(est3)';
qui replace `_muk'=`r(mug)'     if (`hgroup'==gn1[`k']);
local k1= (`k'-1)*2+1;
local k2= (`k'-1)*2+2;
qui replace `EST'      = `r(est1)' in `k1';
qui replace `EST'      = `r(std1)' in `k2';

qui replace `EST2'      = `r(est2)' in `k1';
qui replace `EST2'      = `r(std2)' in `k2';

qui replace `EST3'      = `r(est3)' in `k1';
qui replace `EST3'      = `r(std3)' in `k2';

qui replace `EST4'      = `r(est4)' in `k1';
qui replace `EST4'      = `r(std4)' in `k2';

qui replace `EST5'      = `r(est5)'      in `k1';
qui replace `EST5'      = `r(std5)'      in `k2';

local acon= `acon'+ `r(est4)';
local rcon= `rcon'+ `r(est5)';
if ( "`grlab`kk''" == "") local grlab`kk' = "Group_`kk'";
qui replace `Variable' = "`kk': `grlab`kk''" in `k1';
local ll=max(`ll',length("`kk': `grlab`kk''"));

local gini = `r(gini)';
local stdg = `r(stdg)';

};

local ll=`ll'+2;




qui replace `Variable' = "Within"  in `kk1';


qui replace `EST4'      = `acon' in `kk1';


qui replace `EST5'      = `acon'/`gini' in `kk1';




qui digini2 `_muk', hw(`hweight') hs(`hsize') hgroup(`hgroup') gnumber(`=gn1[1]') type(`type');
local betw=`r(gini)';

qui replace `Variable' = "Between"  in `kk3';


qui replace `EST4'      = `betw' 	in `kk3';


qui replace `EST5'      = `betw'/`gini' 	in `kk3';



qui replace `Variable' = "Overlap"  in `kk5';


local residue = `gini' - `betw' - `acon' ;
qui replace `EST4'      = `residue' 	in `kk5';


qui replace `EST5'      = `residue'/`gini' 	  in `kk5';


 
qui replace `Variable' = "Population"  in `kk7';
qui replace `EST'      = `gini'  in `kk7';
qui replace `EST'      = `stdg'  in `kk8';

qui replace `EST2'      = 1 in `kk7';
qui replace `EST2'      = 0 in `kk8';

qui replace `EST3'      = 1 in `kk7';
qui replace `EST3'      = 0 in `kk8';

qui replace `EST4'      = `gini' in `kk7';
qui replace `EST4'      = `stdg' in `kk8';

qui replace `EST5'      = 1 in `kk7';
qui replace `EST5'      = 0 in `kk8';


                       local tind ="";
if ("`type'"=="abs")   local tind ="Absolute ";
	tempname table;
	_dasp_tab new, col(6) group(`hgroup') level(`level');
	_dasp_tab width |`ll'|12 12 12 12 12|;
	_dasp_tab strcolor . . . yellow . . ;
	_dasp_tab numcolor yellow yellow yellow . yellow yellow ;
	_dasp_tab numfmt %12.0g  %12.`dec'f  %12.`dec'f %12.`dec'f %12.`dec'f %12.`dec'f;
	di _n as text "{col 4} Decomposition of the `tind'Gini Index by Groups";
       if ("`hsize'"!="")   di as text     "{col 5}Household size  :  `hsize'";
       if ("`hweight'"!="") di as text     "{col 5}Sampling weight :  `hweight'";
       if ("`hgroup'"!="")  di as text     "{col 5}Group variable  :  `hgroup'";
     
	_dasp_tab sep, top;
	_dasp_tab titles "            " "Gini     "  "Population" "Income " "Absolute  " "Relative  " ;
	_dasp_tab titles "Group       " "index    "  "Share     " "Share  " "Contrib.  " "Contrib.  " ;
	_dasp_tab sep, mid;
	local nalt = "ddd";
	forvalues i=1/`k2'{;
        
             if (`i'/2!=round(`i'/2))  _dasp_tab numcolor white yellow yellow  yellow yellow yellow ;
             if !(`i'/2!=round(`i'/2)) _dasp_tab numcolor white green green  green  green green ;
		  if (`dste'==1 | (`i'/2!=round(`i'/2))) _dasp_tab row `Variable'[`i'] `EST'[`i']  `EST2'[`i'] `EST3'[`i'] `EST4'[`i'] `EST5'[`i'];	        
              };
                
                
 _dasp_tab sep, mid;

_dasp_tab numcolor white yellow yellow  yellow yellow yellow ;
_dasp_tab row `Variable'[`kk1'] "---"  "---" "---" `EST4'[`kk1'] `EST5'[`kk1'];




_dasp_tab numcolor white yellow yellow  yellow yellow yellow ;
_dasp_tab row `Variable'[`kk3'] "---"  "---" "---" `EST4'[`kk3'] `EST5'[`kk3'];

_dasp_tab numcolor white yellow yellow  yellow yellow yellow ;
_dasp_tab row `Variable'[`kk5'] "---"  "---" "---" `EST4'[`kk5'] `EST5'[`kk5'];

              
  _dasp_tab sep, mid;
_dasp_tab numcolor white yellow yellow  yellow yellow yellow ;
_dasp_tab row `Variable'[`kk7'] `EST'[`kk7']  `EST2'[`kk7'] `EST3'[`kk7'] `EST4'[`kk7'] `EST5'[`kk7'];
if (`dste'==1){;
_dasp_tab numcolor white green   green green green green ;
_dasp_tab row `Variable'[`kk8'] `EST'[`kk8']  `EST2'[`kk8']  `EST3'[`kk8'] `EST4'[`kk8'] `EST5'[`kk8'];
};


	_dasp_tab sep,bot;
if (`_gask') {;
tempname _gd _g2; matrix `_gd' = J($indica+2, 1, 0); matrix `_g2' = J($indica+2, 1, .); local _gn "";
forvalues k=1/$indica {;
 matrix `_gd'[`k',1] = 100*`EST5'[(`k'-1)*2+1]; matrix `_g2'[`k',1] = 100*`EST2'[(`k'-1)*2+1];
 local _gn `"`_gn' "`=regexr(`Variable'[(`k'-1)*2+1], "^[0-9]+: ", "")'""';
};
matrix `_gd'[$indica+1,1] = 100*`EST5'[`kk3']; matrix `_gd'[$indica+2,1] = 100*`EST5'[`kk5']; local _gn `"`_gn' "Between the groups" "Overlap""'; matrix `_g2' = `_gd', `_g2';
local _gc `""`=cond("`type'"=="abs", "Absolute Gini", "Gini index")'" "`=strtrim(string(`gini', cond("`type'"=="abs", "%12.1fc", "%6.3f")))'""';
if (`_gtype' == 1) _dasp_gdec hbar, values(`_g2') names(`_gn') bars("Contribution to the index" "Share of the population") unit("%") vfmt("%5.1f") xtitle("% (the total of each series is 100%)") sgra(`sgra') egra(`egra') gopts(`options');
if (`_gtype' == 2) _dasp_gdec square, gval(`gval') values(`_gd') names(`_gn') ltitle("Contribution" "(total = 100%)") sgra(`sgra') egra(`egra') gopts(`options');
if (`_gtype' == 3) _dasp_gdec donut, pie gval(`gval') values(`_gd') names(`_gn') ltitle("Contribution" "(total = 100%)") sgra(`sgra') egra(`egra') gopts(`options');
if (`_gtype' == 4) _dasp_gdec donut, gval(`gval') values(`_gd') names(`_gn') ltitle("Contribution" "(total = 100%)") center(`_gc') sgra(`sgra') egra(`egra') gopts(`options');
};


//===============


tempname  Variableo;
qui gen  `Variableo'=`Variable';


cap drop __compa;
qui gen __compna=`Variable';

local lng = ($indica*2+8);
qui keep in 1/`lng';

if ("`xlan'"=="fr") {;
local k1=$indica*2+1;
local k2=$indica*2+3;
local k3=$indica*2+5;
qui replace __compna = "Intra-groupes" in `k1';
qui replace __compna = "Inter-groupes" in `k2';
qui replace __compna = "Résidu"        in `k3';
};
forvalues i=1(2)`lng'  {;
local temn=__compna[`i'];
               local rnam `"`rnam' "`temn'""';
if (`dste'~=0) local rnam `"`rnam' " ""';
};

if (`dste'==0) {;
local bf=`lng'/2+1;
forvalues j=2(1)`bf'{;
qui drop in `j';
};
};



global rnam `"`rnam'"';

tempname zz;

qui mkmat	 `EST'  `EST2' `EST3' `EST4' `EST5',	matrix(`zz');




local lnb= 2*$indica;


                    local index = "Gini index"; 
if ("`xlan'"=="fr") local index = "Indice de Gini";

local cnam;
local cnam `"`cnam' "`index'""';
if ("`xlan'"~="fr")  local cnam `"`cnam' "Population share""';
if ("`xlan'"=="fr")  local cnam `"`cnam' "Proportion de la population""';
if ("`xlan'"~="fr")  local cnam `"`cnam' "Income share""'; 
if ("`xlan'"=="fr")  local cnam `"`cnam' "Proportion du revenu total""';
if ("`xlan'"~="fr")  local cnam `"`cnam' "Absolute contribution""';
if ("`xlan'"=="fr")  local cnam `"`cnam' "Contribution absolue""';
if ("`xlan'"~="fr")  local cnam `"`cnam' "Relative contribution""';
if ("`xlan'"=="fr")  local cnam `"`cnam' "Contribution relative""';
global cnam `"`cnam'"';

if ("`xtit'"=="")    local xtit = "Table ##: Decomposition of the Gini index by population groups (`hgroup')";
if ("`xtit'"~="")    local xtit = "`xtit'";



if ("`xfil'" ~="") {;

local rnamn ="";
local lng1 = `lng'-1;
local pass = 2 ;
if `dste'~=1 local pass = 1 ;
forvalues i=1(`pass')`lng'  {;
local temn=`Variableo'[`i'];
if (`i'!=`lng1' & `dste'==1)                local rnamn `rnamn'  `temn' @ @  ;
if (`i'!=`lng1' & `dste'!=1)                local rnamn `rnamn'  `temn' @  ;
if (`i'==`lng1' | `i'==`lng')               local rnamn `rnamn'  `temn'       ;

};

global rnamn `"`rnamn'"';

local cnamn `index' @ ; 
if ("`xlan'"~="fr")  local cnamn `cnamn' Population share @;
if ("`xlan'"~="fr")  local cnamn `cnamn' Income share @;
if ("`xlan'"~="fr")  local cnamn `cnamn' Absolute contribution @ ;
if ("`xlan'"~="fr")  local cnamn `cnamn' Relative contribution ;
global cnamn `cnamn';


tokenize "`xfil'" ,  parse(".");
local xfil = "`1'";
 mk_xls `1' ,  matn(`zz') dec(`dec')   etitle(`xtit') xlan(`xlan') dste(`dste')  fexcel(`xfil') esheet(`xshe') modrep(`modrep') fcname(Population groups) ;
 
};

return scalar total   = `gini';
return scalar within  = `acon';
return scalar between = `betw';
return scalar overlap = `residue';
//===============

/* the estimates of the tables, in e() */
_dasp_epost diginig, tables title(`"The decomposition of the Gini index by groups"') cmdline(`"diginig `_full0'"');
end;

