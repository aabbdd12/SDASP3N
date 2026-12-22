#delimit ;
capture program drop ipola;
program define ipola, eclass;
version 9.2;
/* the estimates of the user (e()) are put aside: given back at the end, unless the command leaves its own; the tables drawn are kept for e() */
local _full0 `"`0'"';
tempname _ue;
_estimates hold `_ue', restore nullok;
global dasp_hold "`_ue'";
_dasp_tab keep;
_dasp_gpick `0';
syntax varlist (min=1) [, 
HSize(varname)  HGroup(varname)
CONF(string) LEVEL(real 95) DEC(int 6)
INDEX(string)
BAND(string) INISAVE(string) *
ALpha(string) FAST(int 0) /* der, ip */
NG(int 4) Beta(real 1) NITR(int 16) PRCS(real 0.000001)  GNumber(string) /* egr */
];
/* the observations with a missing value are left out, with a warning; the command then runs on the others */
qui _dasp_left `varlist' `hsize' `hgroup', count;
if (r(N) > 0) {;
preserve;
_dasp_left `varlist' `hsize' `hgroup';
ipola `_full0';
exit;
};
if ("`hgroup'"!="") _dasp_hgnum `hgroup';

 if "`index'" == ""  local index = "der" ;
 if "`index'" == "in" local index = "ip" ;
 if !inlist("`index'", "der", "fw", "egr", "ip") {;
  di as err "index(`index') is not an index of ipola: write der, fw, egr or ip";
  exit 198;
 };
 if ("`alpha'" != "") {;
  cap confirm number `alpha';
  if (_rc != 0) {;
   di as err "alpha(`alpha'): the parameter alpha is a number, 0 or more";
   exit 198;
  };
  if (`alpha' < 0) {;
   di as err "alpha(`alpha'): the parameter alpha is a number, 0 or more";
   exit 198;
  };
 };
 if (`:word count `varlist'' > 1 & (inlist("`index'", "egr", "ip") | "`hgroup'" != "")) {;
  if inlist("`index'", "egr", "ip") di as err "index(`index') takes one variable";
  else                              di as err "with hgroup(), write one variable";
  exit 103;
 };
 if ("`index'" == "ip" & "`hgroup'" == "") {;
  di as err "index(ip): write the variable of the groups, hgroup()";
  exit 198;
 };
 if ("`inisave'" ~="") {;
  qui asdbsave_dasp `0' diabox(ipola);
  };

if (`"`_gind'"' != "") {;
 if !inlist("`index'", "der", "fw") {;
  di as err "dgra(): the graph is for index(der) and index(fw)";
  exit 198;
 };
 global dasp_gind `"`_gind'"';
};
if "`index'" == "der"  {;
ipolder   `0' ;
};

if "`index'" == "fw" {;
ipolfw   `0';
};

if "`index'" == "egr" {;
/* with hgroup(): each group, then the population; with gnumber(): this group only */
local com ng(`ng') beta(`beta') nitr(`nitr') prcs(`prcs') hsize(`hsize');
if ("`alpha'" != "") local com `com' alpha(`alpha');
if ("`hgroup'" != "") {;
 if ("`gnumber'" == "") qui levelsof `hgroup', local(gnumber);
 local all = !strpos(lower(`"`0'"'), "gn");
 foreach g of local gnumber {;
  ipoegr `varlist', `com' hgroup(`hgroup') gnumber(`g');
 };
};
if ("`hgroup'" == "") ipoegr `varlist', `com';
else if (`all') ipoegr `varlist', `com';
};
  
if "`index'" == "ip" {;
dspol   `0';
};

/* the estimates of the tables, in e() */
_dasp_epost ipola, tables title(`"Polarization indices"') cmdline(`"ipola `_full0'"');
end;
