#delimit ;
capture program drop ineq;
program define ineq, eclass;
version 9.2;
_dasp_gpick `0';
syntax varlist (min=1) [, ETHIC(string) HSize(varname) HWeight(varname) RANK(varname) 
EPSIlon(real 0.5) THETA(real 1)  p1(real 0.1) p2(real -1) p3(real 0.8) p4(real 0.9) index(string) 
HGroup(varlist)  GNumber(int -1) CI(real 5)  CONF(string) LEVEL(real 95)  DEC(int -1) dec1(int 4)  dec2(int 4)  TYPE(string) INISAVE(string)
XFIL(string) XSHE(string)  XLAN(string) XTIT(string) MODREP(string)
];
/* the observations with a missing value are left out, with a warning; the command then runs on the others */
qui _dasp_left `varlist' `hsize' `hweight' `rank' `hgroup', count;
if (r(N) > 0) {;
preserve;
_dasp_left `varlist' `hsize' `hweight' `rank' `hgroup';
ineq `_full0';
exit;
};
_dasp_ethic "`ethic'" `0';
if (strpos(`"`0'"', ",") == 0) local 0 `"`0',"';
if ("`hgroup'"!="") _dasp_hgnum `hgroup'; local _typed `"`0'"'; if (`dec'>=0) local 0 `"`0' dec1(`dec') dec2(`dec')"';

 if "`index'" == ""  local index = "gini" ;
 if !inlist("`index'", "gini", "agini", "conc", "aconc", "atk", "entropy", "covar", "qr", "sr") {;
  di as err "index(`index') is not an index of ineq: write gini, agini, conc, aconc, atk, entropy, covar, qr or sr.";
  exit 198;
 };
 _dasp_ineqchk options, index(`index') rank(`rank') command(ineq) p1(`p1') p2(`p2') p3(`p3') p4(`p4') epsilon(`epsilon') conf(`conf');
 if ("`inisave'" ~="") {;
  qui asdbsave_dasp `_typed' ethic(`ethic') diabox(ineq);
  };
 
 

if (`"`_gind'"' != "") {;
 local _gn "Gini index";
 if ("`index'"=="agini")   local _gn "Absolute Gini index";
 if ("`index'"=="conc")    local _gn "Concentration index";
 if ("`index'"=="aconc")   local _gn "Absolute concentration index";
 if ("`index'"=="atk")     local _gn "Atkinson index (epsilon = `epsilon')";
 if ("`index'"=="entropy") local _gn "Generalised entropy index (theta = `theta')";
 if ("`index'"=="covar")   local _gn "Coefficient of variation";
 if ("`index'"=="qr")      local _gn "Quantile ratio";
 if ("`index'"=="sr")      local _gn "Share ratio";
 local _gp = cond(inlist("`index'", "conc", "aconc"), "", "positive");
 global dasp_gind `"iname(`"`_gn'"') `_gp' `_gind'"';
};
if "`index'" == "gini" | "`index'" == "agini" | "`index'" == "conc" | "`index'" == "aconc"  {;
if ("`index'" == "agini" | "`index'" == "aconc")  local type = "abs" ;
genjobgini   `0' type(`type');
};


if "`index'" == "atk" {;
genjobatk   `0';
};

if "`index'" == "entropy" {;
genjobent   `0';
};
  
if "`index'" == "covar" {;
genjobcvar   `0';
};

if "`index'" == "qr" | "`index'" == "sr" {;
genjobine  `0';
};
/* the results in e(): the estimates of the table */
local _isc = ("`rank'"!="" & !("`rank'"=="`: word 1 of `varlist''" & `: word count `varlist''==1));
local _ti = cond(`_isc', "Concentration index", "Gini index");
if ("`index'"=="agini") local _ti = cond(`_isc', "Absolute concentration index", "Absolute Gini index");
if ("`index'"=="conc") local _ti "Concentration index";
if ("`index'"=="aconc") local _ti "Absolute concentration index";
if ("`index'"=="atk") local _ti "Atkinson index";
if ("`index'"=="entropy") local _ti "Generalised entropy index";
if ("`index'"=="covar") local _ti "Coefficient of variation";
if ("`index'"=="qr") local _ti "Quantile ratio";
if ("`index'"=="sr") local _ti "Share ratio";
qui count;
_dasp_epost ineq, n(`r(N)') title(`"`_ti'"') index(`index');
ereturn local cmdline `"ineq `_full0'"';
  

end;
