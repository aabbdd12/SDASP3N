
#delimit ;
capture program drop cnpe;
program define cnpe, rclass sortpreserve;
version 9.2;
syntax varlist(min=1)[, 
XVAR(varname) 
HWeight(varname) 
HSize(varname) 
HGroup(varname) 
BAND(real 0) 
TYPE(string)
APProach(string) 
MIN(string) 
MAX(string)
RTYPE(string)
XVAL(string)
CONF(string) LEVEL(real 95)  DCI(string) 
LRES(int 0)  SRES(string) VGEN(string) DGRA(int 1) SGRA(string) EGRA(string) *];
/* the observations with a missing value are left out, with a warning; the command then runs on the others */
qui _dasp_left `varlist' `hsize' `xvar' `hweight' `hgroup', count;
if (r(N) > 0 & `"`vgen'"'!="yes") {;
preserve;
_dasp_left `varlist' `hsize' `xvar' `hweight' `hgroup';
cnpe `0';
return add;
exit;
};
if ("`hgroup'"!="") _dasp_hgnum `hgroup';


 if  "`dci'" ~= "yes"  {;
cnpel   `0';
};

 if  "`dci'" == "yes" & "`type'" == "dnp" {;
dis as text "(dci(yes): the confidence band is that of E[Y|X], not of its derivative; the derivative is drawn without it)";
cnpel   `0';
};
 if  "`dci'" == "yes" & "`type'" != "dnp" {;
cnpeci   `0';
};
 


end;