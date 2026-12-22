
/********************************************/
/* By: Araar Abdelkrim : aabd@ecn.ulaval.ca */
/********************************************/



/***********************************************************************/
/* This routine serves to compute the number of arguments in varlist    */
/* this also corresponds to the number of periods                       */


capture program drop nargs
program define nargs, rclass
syntax varlist(min=0)
quietly {
tokenize `varlist'
local k = 1
mac shift
while "``k''" ~= "" { 
local k = `k'+1 
}
}
global nper=`k' // Number of periods
qui count
global obsa=`r(N)' // Number of observations
return scalar narg = `k'
end




/**********************************************************************************/
/* Computing average household living standards for these retained periods     */


capture program drop mhor
program define mhor, rclass

quietly {
syntax varlist(min=0)
nargs `varlist'
local n = `r(narg)' // number of periods
tokenize `varlist'
capture drop mh
qui gen mh = 0

forvalues i = 1/`n' {
			    qui replace mh = mh + ``i''
                    }

qui replace mh=mh/`n'
return local varm mh
}
end



/*****************************************/
/* This routine serves to compute the gap */


capture program drop gap
program define gap, rclass
args stl pline

quietly {
capture drop gap
qui gen gap=0
qui replace gap = (`pline'-`stl')/`pline' if (`pline'>`stl')
return local varg gap
}

end

/****************************************************/
/* This routine serve to compute the FGT index      */


capture program drop fgtaz
program define fgtaz, rclass
args we stl pline alpha  // Arguments are respectively : Final weight / Standard of living (income) / alpha / poverty line
quietly {
tempvar ga
qui gen `ga' = 0
if (`alpha'==0) qui replace `ga' = (`pline'>`stl')
if (`alpha'~=0) qui replace `ga' = ((`pline'-`stl')/`pline')^`alpha' if (`pline'>`stl')
sum `ga' [aweight= `we']
local fgt = r(mean)
return local fgt `fgt'
}
end



/************************************************************************/
/* This routine serves to draw randomly an integer in [1, $nrep]        */
/* where $nrep is the number of periods                                 */       

capture program drop alean
program define alean, rclass
local aa=uniform()
local aa=int(`aa'*$nper+1)
local pos=`aa'
return local pos `aa'
end



set more off
/*******************************************************************/
/* Performing the bootstrap approach to estimate the bias          */
/* The bias is linked to the small number of periods used          */
/* to compute chronic poverty.                                  */
/* See the theoretical part                                        */                                          

capture program drop biasjrv
program define biasjrv
syntax varlist(min=1) [, PLine(real 1) ALpha(real 1) NRep (int 100)]
/* DASP 3.10: in Mata; up to 8 periods, the mean over all the possible draws, with their probabilities */
_dasp_kern
capture drop sgap
qui gen double sgap = .
mata: _dk_tpboot("`varlist'", `pline', `alpha', `nrep', 1, "sgap")
end


/************************************************************************/
/*      Decomposing total poverty to transient & chronic components     */
/*              Jalan & Ravallion Approach 1998			      	*/
/************************************************************************/

set more off
capture program drop dtcrj 
program define dtcrj, rclass
version 9.2
syntax varlist(min=1) [, STrata(string) PSU(string) HSize(varname) PLine(real -1) ALpha(real -1) CBIas(string) NRep (int 100) Cens(string) DEC(int 3) ] 
preserve
tokenize `varlist'





qui _dasp_df 
if ( "`r(settings)'"==", clear") qui svyset _n, vce(linearized)
local hweight=""
_dasp_wvar
local hweight=`"`e(wvar)'"'
cap ereturn clear
tempvar pw si
qui gen `pw'=1 
if ("`hweight'"!="") qui replace `pw' = `hweight'

qui gen `si'=1
if ("`hsize'"!="") qui replace `si' = `hsize'


nargs `varlist' /* nombre de priode */
local np = `r(narg)'
if ("`cens'"=="yes") {
forvalues i = 1/`np'  {
			      qui replace ``i'' = min(``i'',`pline')

              	      }
                     }


if ("`pline'"=="-1") {
disp as error " You need to specify pline()"
exit
}
if ("`alpha'"=="-1") {
disp as error " You need to specify alpha()
exit
}





/*********************************************************/
/* Computing average household income : msdl 	 */


quietly{
tempvar msdl
mhor `varlist'
qui gen  `msdl' = `r(varm)'
}



/**********************************************************/
/* Computing total poverty  : tfgt                    */


quietly{
local tfgt = 0
nargs `varlist' /* nombre de priode */
local np = `r(narg)'
tempvar ga tga mtga si nsi var bias
qui gen `ga' = 0
qui gen `tga'= 0
qui gen `var'= 0
qui gen `bias'=0


qui gen `si' = 1.0
if ("`hsize'" != "") qui replace `si' =  `si'*`hsize'
forvalues i = 1/`np' {
			       qui replace `ga' = 0
		               if (`alpha'==0) qui replace `ga' = `si'*(`pline'> ``i'' )
                           if (`alpha'~=0) qui replace `ga' = `si'*((`pline'-``i'')/`pline')^`alpha' if (`pline'>``i'')
			       qui replace `tga' = `tga' + `ga' 
			       qui replace `var' = `var' + ((``i''-`msdl')/`pline')^2 
              	    }

}

qui gen `nsi' = `si'*`np'
qui svy: ratio `tga'/`nsi'

matrix cc= e(b)
local tfgt = el(cc,1,1)
matrix cc= e(V)
local stfgt = (el(cc,1,1))^0.5



/*********************************************************/
/* Computing chronic poverty :cftg                   */

tempvar cga
qui gen `cga' = 0
if (`alpha'==0) qui replace `cga' = `si'*(`pline'> `msdl' )
if (`alpha'~=0) qui replace `cga' = `si'*((`pline'-`msdl')/`pline')^`alpha' if (`pline'>`msdl')

qui svy: ratio `cga'/`si'
matrix cc= e(b)
local cfgt = el(cc,1,1)
matrix cc= e(V)
local scfgt = (el(cc,1,1))^0.5



/*********************************************************/
/* Computing transient poverty :cftg                   */

qui replace `tga'=`tga'-`np'*`cga'
qui svy: ratio `tga'/`nsi'
matrix cc= e(b)
local trfgt = el(cc,1,1)
matrix cc= e(V)
local strfgt = (el(cc,1,1))^0.5

//====

/*********************************************************/
/* Computing the bias if this option is selected         */


if ("`cbias'"=="anal") {
qui replace `var' = `var'/(`np'-1)
qui replace `bias' = `si'*(`alpha'*(1-`alpha'))/(2*`np')*`var'*((`pline'-`msdl')/`pline')^(`alpha'-2)  if (`pline'>`msdl')
qui svy: ratio `bias'/`si'
matrix cc= e(b)
local bia = el(cc,1,1)
matrix cc= e(V)
local sbias  = (el(cc,1,1))^0.5
local bcfgt  = max(0,`cfgt'+`bia')
local btrfgt = max(0,`tfgt'-`bcfgt')
* the bias shown: chronic poverty without correction minus with correction, as with cbias(boot) (DASP 3.10)
local bia = -`bia'
qui replace `tga' = `tga' - `np'*`bias'
qui replace `ga' = `cga' + `bias'
qui svy: ratio `tga'/`nsi'
qui matrix cc= e(V)
local sbtrfgt = (el(cc,1,1))^0.5
qui svy: ratio `ga'/`si'
qui matrix cc= e(V)
local sbcfgt = (el(cc,1,1))^0.5
}


if ("`cbias'"=="boot") {

biasjrv `varlist', pl(`pline') al(`alpha') nr(`nrep')

quietly{
/* the bias is the mean, over the persons, of sgap - the gap of the mean income: a ratio, with its standard error
   for the sampling design, as with cbias(anal) */
replace `bias' = `si'*sgap - `cga'
svy: ratio `bias'/`si'
matrix cc = e(b)
local bia = el(cc,1,1)
matrix cc = e(V)
local sbias = (el(cc,1,1))^0.5
local bcfgt  = `cfgt'-`bia'
local btrfgt = `tfgt'-`bcfgt'
replace `ga'  = `cga' - `bias'
replace `tga' = `tga' + `np'*`bias'
svy: ratio `tga'/`nsi'
matrix cc = e(V)
local sbtrfgt = (el(cc,1,1))^0.5
svy: ratio `ga'/`si'
matrix cc = e(V)
local sbcfgt = (el(cc,1,1))^0.5
}
/*********************************************************/

}



/*********************************************************/
/* Displaying all results                               */

    
   
    


#delim ;
      disp as result "     "_col(5)"- Decomposition of total poverty into transient and chronic components.     ";
      disp as result "     "_col(5)"- Jalan and Ravallion approach (1998).      ";
if ("`cbias'"=="") {;
 tempname table;
	_dasp_tab new, col(3) group(`hgroup') level(`level');
	_dasp_tab width  16|16 16  ;
	_dasp_tab strcolor . . yellow  ;
	_dasp_tab numcolor yellow yellow . ;
	_dasp_tab numfmt %16.0g  %16.`dec'f  %16.`dec'f ;
      disp as result " Poverty line      :" _col(25) in yellow %8.2f `pline';       				 
      disp as result " alpha             :" _col(25) in yellow %8.2f `alpha' ;
      disp as result " # of observations :" _col(25) in yellow %8.0f $obsa;
      disp as result " # of periods      :" _col(25) in yellow %8.0f `np';
      _dasp_tab sep, top;
	_dasp_tab titles "Components  " "Estimate"  "STE "  ;
      _dasp_tab sep, mid;
      _dasp_tab row "Transient" `trfgt'  `strfgt'; 
      _dasp_tab row "Chronic  " `cfgt'  `scfgt';
  _dasp_tab sep,mid;
  _dasp_tab numcolor white white   white;
  _dasp_tab row "Total    " `tfgt'  `stfgt';
  _dasp_tab sep,bot;

};

if ("`cbias'"=="anal" | "`cbias'"=="boot") {;
 tempname table;
	_dasp_tab new, col(5) group(`hgroup') level(`level');
	_dasp_tab width  16|16 16|16 16 ;
	_dasp_tab strcolor . . yellow yellow yellow  ;
	_dasp_tab numcolor yellow yellow . . . ;
	_dasp_tab numfmt %16.0g  %16.`dec'f  %16.`dec'f %16.`dec'f  %16.`dec'f ;
      disp as result " Poverty line      :" _col(25) in yellow %8.2f `pline';       				 
      disp as result " alpha             :" _col(25) in yellow %8.2f `alpha' ;
      disp as result " # of observations :" _col(25) in yellow %8.0f $obsa;
      disp as result " # of periods      :" _col(25) in yellow %8.0f `np';
      _dasp_tab sep, top;
      _dasp_tab over "" "With bias correction" 2 "Without bias correction" 2; 
      _dasp_tab width  16|16 16|16 16 ;
	_dasp_tab strcolor . . yellow yellow yellow  ;
	_dasp_tab numcolor yellow yellow . . . ;
	_dasp_tab numfmt %16.0g  %16.`dec'f  %16.`dec'f %16.`dec'f  %16.`dec'f ;
	_dasp_tab titles "Components  " "Estimate"  "STE " "Estimate"  "STE "  ;
      _dasp_tab sep, mid;
      _dasp_tab row "Bias" `bia'  `sbias' "---"  "---"; 
      _dasp_tab row "Transient" `btrfgt' `sbtrfgt' `trfgt'  `strfgt'; 
      _dasp_tab row "Chronic  " `bcfgt'  `sbcfgt' `cfgt'  `scfgt';
  _dasp_tab sep,mid;
  _dasp_tab numcolor white white   white white   white;
  _dasp_tab row "Total    " `tfgt'  `stfgt'   `tfgt'  `stfgt';
  _dasp_tab sep,bot;

};


#delim cr

/* results */
return scalar tfgt  = `tfgt'
return scalar cfgt  = `cfgt'
return scalar trfgt = `trfgt'
if ("`cbias'" != "") {
return scalar bias   = `bia'
return scalar btrfgt = `btrfgt'
return scalar bcfgt  = `bcfgt'
}

cap drop mh 
cap drop sgap
restore
end





/*******************************************************************/
/* Performing the bootstrap approach to estimate the bias          */
/* The bias if linked to the small number of periods used          */
/* to compute the chronic poverty.                                  */
/* See the theoretical part                                        */                                          
set more off
capture program drop biasda
program define biasda
syntax varlist(min=1) [, PLine(real 1) ALpha(real 1) NRep (int 100)]
/* DASP 3.10: in Mata; up to 8 periods, the mean over all the possible draws, with their probabilities */
_dasp_kern
capture drop sgap
qui gen double sgap = .
mata: _dk_tpboot("`varlist'", `pline', `alpha', `nrep', 2, "sgap")
end


/************************************************************************/
/*      Decomposing total poverty into transient & chronic components     */
/*              DAJ Approach 2005			      	            */
/************************************************************************/

set more off
capture program drop dtcda 
program define dtcda, rclass
version 9.2
syntax varlist(min=1) [,  HSize(varname) PLine(real -1) ALpha(real -1) CBIas(string) NRep (int 100) Cens(string) DEC(int 3)] 
preserve
quietly{
tokenize `varlist'
tempvar si

_dasp_wvar
if ( "`r(settings)'"==", clear") svyset _n, vce(linearized)

nargs `varlist' /* nombre de priode */
local np = `r(narg)'
if ("`cens'"=="yes") {
forvalues i = 1/`np'  {
			      qui replace ``i'' = min(``i'',`pline')
              	     }
                     }


if ("`pline'"=="-1") {
disp as error " You need to specify pline()"
exit
}
if ("`alpha'"=="-1" | `alpha'<0)  {
disp as error " You need to specify alpha() greater than -1"
exit
}


}


/*********************************************************/
/* Computing average household income : msdl 	   */


quietly{
tempvar msdl
mhor `varlist'
qui gen  `msdl' = `r(varm)'
}



/**********************************************************/
/* Computing total poverty  : tfgt                    */

quietly{
local tfgt = 0
nargs `varlist' /* nombre de priode */
local np = `r(narg)'
tempvar ga g1 tga tg1 mtga si nsi var bias
qui gen `ga' = 0
qui gen `tga'= 0
qui gen `g1' = 0
qui gen `tg1'= 0
qui gen `var'= 0
qui gen `bias'=0
qui gen `si' = 1.0
if ("`hsize'" != "") qui replace `si' =  `si'*`hsize'
forvalues i = 1/`np' {
			       qui replace  `ga' = 0
				 qui replace  `g1' = 0
		                if (`alpha'==0) qui replace `ga' = `si'*(`pline'> ``i'' )
                                if (`alpha'~=0) qui replace `ga' = `si'*((`pline'-``i'')/`pline')^`alpha' if (`pline'>``i'')
			       qui  qui replace `g1' = `si'*((`pline'-``i'')/`pline') if (`pline'>``i'')
			       qui replace `tga' = `tga' + `ga' 
			       qui replace `tg1' = `tg1' + `g1'
			       
              	    }

}

tempvar pag 
qui gen `pag'= `tga'/(`si'*`np')
forvalues i = 1/`np' { 

			       qui replace  `ga' = 0
		             if (`alpha'==0) qui replace `ga' = (`pline'> ``i'')
                         if (`alpha'~=0) qui replace `ga' = ((`pline'-``i'')/`pline')^`alpha' if (`pline'>``i'')
				 qui replace `var' = `var' + (1/(`np'-1))*(`ga' - `pag')^2           
 
                     }


/*********************************************************/
/* Computing the total poverty                           */


qui gen `nsi' = `si'*`np'

qui svy: ratio `tga'/`nsi'

matrix cc= e(b)
local tfgt = el(cc,1,1)^(1/`alpha')
matrix vv= e(V)
local stfgt = (el(vv,1,1))^0.5*(1/`alpha')*el(cc,1,1)^(1/`alpha'-1)



/*********************************************************/
/* Computing the transient poverty :cftg                 */

tempvar theta_i gam_i gaanal_i sgaanal_i

qui gen `gam_i'  = (`tga'/(`np'*`si'))^(1/`alpha')
qui gen `gaanal_i' = (`tg1'/(`np'*`si'))
qui gen `sgaanal_i' = `tg1'/`np'
qui gen `theta_i' = `si'*(`gam_i'-`gaanal_i')

qui svy: ratio `sgaanal_i'/`si'
matrix cc= e(b)
local gaanal = el(cc,1,1)
matrix cc= e(V)
local sgaanal = (el(cc,1,1))^0.5

qui svy: ratio `theta_i'/`si'
matrix cc= e(b)
local trfgt = el(cc,1,1)
matrix cc= e(V)
local strfgt = (el(cc,1,1))^0.5

/*********************************************************/
/* Computing the chronic poverty :cftg                   */


local cfgt = `tfgt'-`trfgt'
local scfgt = 0
local ccalpha=1
local calpha = `tfgt'-`trfgt'-`gaanal'

qui svy: mean `tga' `sgaanal_i' `theta_i' `nsi' `si' 
qui nlcom (_b[`tga']/_b[`nsi'])^(1/`alpha')-(_b[`theta_i']/_b[`si'])
matrix cc= r(V)
local scfgt = (el(cc,1,1))^0.5

qui nlcom (_b[`tga']/_b[`nsi'])^(1/`alpha')-(_b[`theta_i']/_b[`si'])  - (_b[`sgaanal_i']/_b[`si'])
matrix cc= r(V)
local scalpha = (el(cc,1,1))^0.5

//nlcom (_b[`theta_i']/_b[`si'])
//nlcom (_b[`sgaanal_i']/_b[`si'])


/*********************************************************/
/* Computing the bias if this option is selected         */

if ("`cbias'"=="anal") {

local ctfgt = `tfgt'
local sctfgt = `stfgt'

tempvar cbiaso scgam_i cgam_i ctheta_i the
qui gen `cbiaso'=0
qui replace `cbiaso' = (`alpha'-1)/(2*`np'*`alpha'^2)*`var'*`pag'^((1-2*`alpha')/`alpha') if (`gam_i'>0)
qui gen `cgam_i' = max(0,`gam_i'+`cbiaso')
qui gen `ctheta_i' = max(0,`si'*(`cgam_i'-`gaanal_i'))

qui svy: ratio `ctheta_i'/`si'
matrix cc= e(b)
local  ctrfgt = el(cc,1,1)
matrix cc= e(V)
local  sctrfgt = (el(cc,1,1))^0.5
local ccalpha = max(0,`ctfgt'-`ctrfgt'-`gaanal')
local sccalpha = 0
local ccfgt = max(0,`ctfgt'-`ctrfgt')
local sccfgt = 0

cap drop _Gga
qui gen _Gga=`si'*`cgam_i'^`alpha'
qui svy: ratio _Gga/`si'
matrix cc= e(b)
local  test1 = el(cc,1,1)
local test1 = `test1'^(1/`alpha')
cap drop _Gg1
qui gen _Gg1=`si'*`cgam_i'
qui svy: ratio _Gg1/`si'
matrix cc= e(b)
local  test2 = el(cc,1,1)
local calgal=`test1'-`test2'
local calgal=`ctfgt'-`test2'


qui svy: mean `tga' `cgam_i' `sgaanal_i' `ctheta_i' `nsi' `si' 
qui nlcom (_b[`tga']/_b[`nsi'])^(1/`alpha')-(_b[`ctheta_i']/_b[`si'])
matrix cc= r(V)
local sccfgt = (el(cc,1,1))^0.5

qui nlcom (_b[`tga']/_b[`nsi'])^(1/`alpha')-(_b[`ctheta_i']/_b[`si'])  - (_b[`sgaanal_i']/_b[`si'])
matrix cc= r(V)
local sccalpha = (el(cc,1,1))^0.5


}





if ("`cbias'"=="boot") {
biasda `varlist', pl(`pline') al(`alpha') nr(`nrep')
quietly{
tempvar finw biaso cgi scgi ctheta_i
qui gen `biaso' = sgap - `gam_i'
qui gen `cgi' = `si'*( `gam_i' - `biaso')^(`alpha')
qui svy: ratio `cgi'/`si'
matrix cc= e(b)
local pctfgt = el(cc,1,1)^(1/`alpha')
local psctfgt = (el(vv,1,1))^0.5*(1/`alpha')*el(cc,1,1)^(1/`alpha'-1)
local ctfgt = `tfgt'
local sctfgt = `stfgt'
qui gen `scgi'=(`cgi'/`si')^(1/`alpha')
qui gen `ctheta_i' = max(0,`si'*(`scgi'-`gaanal_i'))
qui svy: ratio `ctheta_i'/`si'
matrix cc= e(b)
local  ctrfgt = el(cc,1,1)
matrix cc= e(V)
local  sctrfgt = (el(cc,1,1))^0.5
local ccalpha = `ctfgt'-`ctrfgt'-`gaanal'
local sccalpha = 0
local ccfgt = `ctfgt'-`ctrfgt'
local sccfgt = 0

qui svy: mean `tga' `cgam_i' `sgaanal_i' `ctheta_i' `nsi' `si' 
qui nlcom (_b[`tga']/_b[`nsi'])^(1/`alpha')-(_b[`ctheta_i']/_b[`si'])
matrix cc= r(V)
local sccfgt = (el(cc,1,1))^0.5

qui nlcom (_b[`tga']/_b[`nsi'])^(1/`alpha')-(_b[`ctheta_i']/_b[`si'])  - (_b[`sgaanal_i']/_b[`si'])
matrix cc= r(V)
local sccalpha = (el(cc,1,1))^0.5

}


/*********************************************************/

}



/*********************************************************/
/* Displaying all results                               */


#delim ;
      disp as result "     "_col(5)"- Decomposition of total poverty into transient and chronic components.     ";
      disp as result "     "_col(5)"- Duclos, Araar and Giles (2010) approach.      ";
if ("`cbias'"=="") {;
 tempname table;
	_dasp_tab new, col(3) group(`hgroup') level(`level');
	_dasp_tab width  16|16 16  ;
	_dasp_tab strcolor . . yellow  ;
	_dasp_tab numcolor yellow yellow . ;
	_dasp_tab numfmt %16.0g  %16.`dec'f  %16.`dec'f ;
      disp as result " Poverty line      :" _col(25) in yellow %8.2f `pline';       				 
      disp as result " alpha             :" _col(25) in yellow %8.2f `alpha' ;
      disp as result " # of observations :" _col(25) in yellow %8.0f $obsa;
      disp as result " # of periods      :" _col(25) in yellow %8.0f `np';
      _dasp_tab sep, top;
	_dasp_tab titles "Components  " "Estimate"  "STE "  ;
      _dasp_tab sep, mid;
      _dasp_tab row "Gamma_1  " `gaanal'   `sgaanal'; 
      _dasp_tab row "C_alpha  " `calpha'   `scalpha';
      _dasp_tab sep,mid;
      _dasp_tab row "Transient" `trfgt'  `strfgt'; 
      _dasp_tab row "Chronic  " `cfgt'  `scfgt';
  _dasp_tab sep,mid;
  _dasp_tab numcolor white white   white;
  _dasp_tab row "Total    " `tfgt'  `stfgt';
  _dasp_tab sep,bot;

};

if ("`cbias'"=="anal" | "`cbias'"=="boot") {;
 tempname table;
	_dasp_tab new, col(5) group(`hgroup') level(`level');
	_dasp_tab width  16|16 16|16 16 ;
	_dasp_tab strcolor . . yellow yellow yellow  ;
	_dasp_tab numcolor yellow yellow . . . ;
	_dasp_tab numfmt %16.0g  %16.`dec'f  %16.`dec'f %16.`dec'f  %16.`dec'f ;
      disp as result " Poverty line      :" _col(25) in yellow %8.2f `pline';       				 
      disp as result " alpha             :" _col(25) in yellow %8.2f `alpha' ;
      disp as result " # of observations :" _col(25) in yellow %8.0f $obsa;
      disp as result " # of periods      :" _col(25) in yellow %8.0f `np';
      _dasp_tab sep, top;
      _dasp_tab over "" "With bias correction" 2 "Without bias correction" 2; 
      _dasp_tab width  16|16 16|16 16 ;
	_dasp_tab strcolor . . yellow yellow yellow  ;
	_dasp_tab numcolor yellow yellow . . . ;
	_dasp_tab numfmt %16.0g  %16.`dec'f  %16.`dec'f %16.`dec'f  %16.`dec'f ;
	_dasp_tab titles "Components  " "Estimate"  "STE " "Estimate"  "STE "  ;
      _dasp_tab sep, mid; 
      _dasp_tab row "Gamma_1  " `gaanal'    `sgaanal'    `gaanal'    `sgaanal'; 
      _dasp_tab row "C_alpha  "    `ccalpha'    `sccalpha'  `calpha'    `scalpha';
      _dasp_tab sep,mid;
      _dasp_tab row "Transient"   `ctrfgt'  `sctrfgt'  `trfgt'  `strfgt'; 
      _dasp_tab row "Chronic  " `ccfgt'   `sccfgt' `cfgt'   `scfgt'   ;
  _dasp_tab sep,mid;
  _dasp_tab numcolor white white   white white   white;
  _dasp_tab row "Total    " `tfgt'  `stfgt'   `tfgt'  `stfgt';
  _dasp_tab sep,bot;

};


#delim cr


return scalar tfgt  = `tfgt'
return scalar gaanal = `gaanal'
return scalar calpha =`calpha'
return scalar cfgt  = `cfgt'
return scalar trfgt = `trfgt'
if ("`cbias'"=="anal" | "`cbias'"=="boot") {
return scalar bias   = `cfgt'-`ccfgt'
return scalar ctfgt = `ctfgt'
return scalar ccfgt  = `ccfgt'
return scalar ctrfgt = `ctrfgt'
return scalar ccalpha =`ccalpha'
}
cap drop mh 
cap drop sgap

end


#delim ;
set more off;
capture program drop dtcpov ;
program define dtcpov, rclass;
version 9.2;
/* the estimates of the user (e()) are put aside: given back at the end, unless the command leaves its own; the tables drawn are kept for e() */
local _full0 `"`0'"';
tempname _ue;
_estimates hold `_ue', restore nullok;
global dasp_hold "`_ue'";
_dasp_tab keep;
syntax varlist(min=1) [,  HSize(varname) PLine(real -1) ALpha(real -1) APPRoach(string) CBIas(string) NRep (int 100) Cens(string) DEC(int 3)] ;
if (`pline'==-1) {; di as error "pline() is needed: the poverty line."; exit 198; };
if (`alpha'==-1) {; di as error "alpha() is needed: the parameter of the FGT index (2, for example)."; exit 198; };
if (`alpha'<0) {; di as error "alpha() must be 0 or more."; exit 198; };
if (!inlist("`approach'", "", "jr", "dag")) {; di as error "approach(): jr (Jalan and Ravallion, the default) or dag (Duclos, Araar and Giles)."; exit 198; };
if (!inlist("`cbias'", "", "anal", "boot")) {; di as error "cbias(): anal (analytic) or boot (bootstrap)."; exit 198; };
if (!inlist("`cens'", "", "yes", "no")) {; di as error "cens(): yes or no."; exit 198; };
if (wordcount("`varlist'")<2) {; di as error "At least two periods are needed: one variable of the living standard for each period."; exit 198; };
if ("`approach'"=="dag" & `alpha'<1) {; di as error "With approach(dag), alpha() must be 1 or more: the transient part is the mean of order alpha of the gaps of a person minus their simple mean."; exit 198; };
/* the observations with a missing value are left out, with a warning; the command then runs on the others */
qui _dasp_left `varlist' `hsize', count;
if (r(N) > 0) {;
preserve;
_dasp_left `varlist' `hsize';
dtcpov `0';
capture _estimates drop `_ue';
return add;
exit;
};
preserve;


if ("`approach'"=="jr" | "`approach'"=="") {;
dtcrj `varlist', hsize(`hsize') pline(`pline') alpha(`alpha') cbias(`cbias') nrep(`nrep') cens(`cens') dec(`dec'); 
return scalar tfgt  = r(tfgt);
return scalar cfgt  = r(cfgt);
return scalar trfgt = r(trfgt);
if ("`cbias'" != "") {;
return scalar bias   = r(bias);
return scalar btrfgt = r(btrfgt);
return scalar bcfgt  = r(bcfgt);
};

};

if ("`approach'"=="dag") {;
dtcda `varlist', hsize(`hsize') pline(`pline') alpha(`alpha') cbias(`cbias') nrep(`nrep') cens(`cens')  dec(`dec'); 

return scalar tfgt  = r(tfgt);
return scalar gaanal = r(gaanal);
return scalar calpha =r(calpha);
return scalar cfgt  = r(cfgt);
return scalar trfgt = r(trfgt);
if ("`cbias'"!="") {;
return scalar bias   = r(bias);
return scalar ctfgt = r(ctfgt);
return scalar ccfgt  = r(ccfgt);
return scalar ctrfgt = r(ctrfgt);
return scalar ccalpha =r(ccalpha);
};
};

/* the estimates of the tables, in e() */
_dasp_epost dtcpov, tables title(`"Chronic and transient poverty"') cmdline(`"dtcpov `_full0'"');
end;





