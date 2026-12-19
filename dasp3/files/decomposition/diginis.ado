
#delimit ;
capture program drop diginis;
program define diginis, eclass;
version 9.2;
syntax varlist(min=1)[, HSize(varname)  HGroup(varname)  APPR(string) SAPPR(string) TYPE(string) CONF(string)
LEVEL(real 95) DEC(int 6) DSTE(int 1)  XFIL(string) XSHE(string) XLAN(string) XTIT(string) MODREP(string)];
/* the observations with a missing value are left out, with a warning; the command then runs on the others */
qui _dasp_left `varlist' `hsize' `hgroup', count;
if (r(N) > 0) {;
preserve;
_dasp_left `varlist' `hsize' `hgroup';
diginis `0';
exit;
};
if ("`hgroup'"!="") _dasp_hgnum `hgroup';

if ("`appr'"~="sha") {;
	diginisr `0';
};

if ("`appr'"=="sha") {;
	dsginis  `0';
};


end;