
#delimit ;
capture program drop diginis;
program define diginis, eclass;
version 9.2;
/* the estimates of the user (e()) are put aside: given back at the end, unless the command leaves its own; the tables drawn are kept for e() */
local _full0 `"`0'"';
tempname _ue;
_estimates hold `_ue', restore nullok;
global dasp_hold "`_ue'";
_dasp_tab keep;
syntax varlist(min=1)[, ETHIC(string) HSize(varname)    APPR(string) SAPPR(string) TYPE(string) CONF(string)
LEVEL(real 95) DEC(int 6) DSTE(int 1)  XFIL(string) XSHE(string) XLAN(string) XTIT(string) MODREP(string) DGRA(int 0) SGRA(string) EGRA(string) GVAL(string) *];/* options of earlier versions that did nothing: refused */
foreach _o in hgroup {;
	if regexm(lower(`" `options' "'), "[ ]`_o'([(]|[ ])") {;
		di as error "option `_o'() not allowed";
		exit 198;
	};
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
diginis `0';
capture _estimates drop `_ue';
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


/* the estimates of the tables, in e() */
_dasp_epost diginis, tables title(`"The decomposition of the Gini index by sources of income"') cmdline(`"diginis `_full0'"');
end;