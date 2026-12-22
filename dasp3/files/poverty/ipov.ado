#delimit ;
capture program drop ipov;
program define ipov, eclass;
version 9.2;
_dasp_gpick `0';
syntax varlist(min=1)[, HSize(varname) HGroup(varlist) ALpha(real 0) PLine(string) 
OPL(string) PROP(real 50) PERC(real 0.4) REL(string) type(string) INDex(string) CONF(string) LEVEL(real 95)  INISAVE(string)
 DEC(int -1) dec1(int 4)  dec2(int 4)  XFIL(string) XSHE(string)  XLAN(string) XTIT(string) MODREP(string)
];
/* the observations with a missing value are left out, with a warning; the command then runs on the others */
qui _dasp_left `varlist' `hsize' `pline' `hgroup', count;
if (r(N) > 0) {;
preserve;
_dasp_left `varlist' `hsize' `pline' `hgroup';
ipov `_full0';
exit;
};
if ("`hgroup'"!="") _dasp_hgnum `hgroup'; local _typed `"`0'"'; if (`dec'>=0) local 0 `"`0' dec1(`dec') dec2(`dec')"';

 if "`index'" == ""  local index = "fgt" ; if !inlist("`index'", "fgt", "ede", "watts", "sst") {; di as err "index(`index') is not an index of ipov: write fgt, ede, watts or sst."; exit 198; }; if ("`pline'"=="" & "`opl'"=="") {; di as err "give the poverty line: pline(a value or a variable), or opl(mean), opl(median) or opl(quantile)."; exit 198; }; if !inlist("`opl'", "", "mean", "median", "quantile") {; di as err "opl(`opl'): write mean, median or quantile."; exit 198; }; if ("`opl'"!="" & inlist("`index'", "watts", "sst")) {; di as err "opl() is for the indices fgt and ede; with index(`index'), give the poverty line with pline()."; exit 198; }; if (`alpha'<0) {; di as err "alpha() cannot be negative."; exit 198; }; if (`alpha'==0 & "`index'"=="ede") {; di as err "with index(ede), alpha() must be greater than 0."; exit 198; }; if ("`index'"=="watts") {; tokenize `varlist'; qui count if `1'<=0; if (r(N)>0) di as txt "note: " r(N) " observation(s) with `1' of zero or less left out (no logarithm)."; }; 
 if ("`inisave'" ~="") {;
  qui asdbsave_dasp `_typed' diabox(ipov);
  };
 
 
if (`"`_gind'"' != "") {;
 local _gn = cond("`index'"=="ede", "EDE index", cond("`index'"=="watts", "Watts index", "Sen-Shorrocks-Thon index")); local _gf 1;
 if ("`index'"=="fgt") {; _dasp_gfgt `alpha'; local _gn `"`r(name)'"'; local _gf 100;
  if ("`type'"=="not" & `alpha'!=0) {; local _gn = "Not normalised " + lower(subinstr(`"`_gn'"', " (%)", "", 1)); local _gf 1; }; };
 global dasp_gind `"iname(`"`_gn'"') fac(`_gf') positive `_gind'"';
};
genjobpova   `0';
/* the results in e(): the estimates of the table, with their poverty lines */
local _ti = cond("`index'"=="ede", "EDE-FGT index", cond("`index'"=="watts", "Watts index", cond("`index'"=="sst", "Sen-Shorrocks-Thon index", "FGT index")));
qui count;
_dasp_epost ipov, n(`r(N)') title(`"`_ti'"') index(`index');
if inlist("`index'", "fgt", "ede") ereturn scalar alpha = `alpha';
ereturn local cmdline `"ipov `_full0'"';

end;