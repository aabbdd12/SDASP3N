
#delimit ;
capture program drop diginis;
program define diginis, eclass;
version 9.2;
syntax varlist(min=1)[, ETHIC(string) HSize(varname)  HGroup(varname)  APPR(string) SAPPR(string) TYPE(string) CONF(string)
LEVEL(real 95) DEC(int 6) DSTE(int 1)  XFIL(string) XSHE(string) XLAN(string) XTIT(string) MODREP(string)];
/* the observations with a missing value are left out, with a warning; the command then runs on the others */
qui _dasp_left `varlist' `hsize' `hgroup', count;
if (r(N) > 0) {;
preserve;
_dasp_left `varlist' `hsize' `hgroup';
diginis `0';
exit;
};
_dasp_ethic "`ethic'" `0';
if ("`hgroup'"!="") _dasp_hgnum `hgroup';

if (!inlist("`appr'", "", "rao", "lay", "ara", "sha")) {;
dis as error "appr(`appr') is not an approach: write rao, lay, ara or sha";
exit 198;
};
if ("`appr'"~="sha") {;
	diginisr `0';
};

if ("`appr'"=="sha") {;
	dsginis  `0';
};


end;