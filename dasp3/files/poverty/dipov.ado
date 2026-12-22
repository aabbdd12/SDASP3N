#delimit ;
capture program drop dipov;
program define dipov, eclass;
version 9.2;
_dasp_gpick `0';
syntax  namelist(min=2 max=2) [, FILE1(string) FILE2(string) HSize1(string) HSize2(string)
ALpha(real 0)  COND1(string) COND2(string) HGroup(string)
PLINE1(string) OPL1(string) PROP1(real 50) PERC1(real 0.4)
PLINE2(string) OPL2(string) PROP2(real 50) PERC2(real 0.4)
type(string) LEVEL(real 95) CONF(string) DEC(int -1) BOOT(string) NREP(string) TEST(string)
INISAVE(string) index(string)
XFIL(string) XSHE(string)  XLAN(string) XTIT(string) MODREP(string)
dec1(int 4)
dec2(int 4)
];
if ("`hgroup'"!="") _dasp_hgnum `hgroup'; local _typed `"`0'"'; if (`dec'>=0) local 0 `"`0' dec1(`dec') dec2(`dec')"';


 if ("`inisave'" ~="") {;
  qui asdbsave_di_dasp `_typed' diabox(dipov);
  };
  
local indlist fgt ede watts sst ;
if "`index'" ~= "" {;
local fal = 1 ;
foreach name of local indlist {;
	if "`name'" == "`index'" local fal = 0;
};
if `fal' == 1 {;
	dis as error "index(`index') is not an index of dipov: fgt, ede, watts or sst";
	exit 198;
};
};

if ("`pline1'" == "" & "`opl1'"  == "" ) {;
dis as error "give the poverty line of the first distribution: pline1(...) or opl1(...)";
exit 198;
};

if ("`pline2'" == ""  & "`opl2'"  == "") {;
dis as error "give the poverty line of the second distribution: pline2(...) or opl2(...)";
exit 198;
};
if ("`index'" == "ede" & `alpha' <= 0) {;
dis as error "with index(ede), alpha() must be greater than 0";
exit 198;
};
if (inlist("`index'","watts","sst") & ("`opl1'" != "" | "`opl2'" != "")) {;
dis as error "opl1() and opl2() are for the indices fgt and ede";
exit 198;
};
/*
if "`index'" == "fgt" {;
difgt `0';


};

if "`index'" == "watts" {;
diwatts `0';
};

if "`index'" == "sst" {;
disst `0';
};
*/
/*set trace on ;*/
set tracedepth 3;
if (`"`_gind'"' != "") {;
 local _gn = "Difference in the " + cond("`index'"=="ede", "EDE index", cond("`index'"=="watts", "Watts index", "Sen-Shorrocks-Thon index")); local _gf 1;
 if (inlist("`index'", "", "fgt")) {; _dasp_gfgt `alpha'; local _gn = subinstr(`"`r(change)'"', "Change", "Difference", 1); local _gf 100;
  if ("`type'"=="not" & `alpha'!=0) {; local _gn "Difference in the not normalised index"; local _gf 1; }; };
 global dasp_gind `"iname(`"`_gn'"') fac(`_gf') `_gind'"';
};
gen_pov_2d `0';
/* the results in e(): the estimates of the table */
local _ti = cond("`index'"=="ede", "EDE-FGT index", cond("`index'"=="watts", "Watts index", cond("`index'"=="sst", "Sen-Shorrocks-Thon index", "FGT index")));
_dasp_epost dipov, title(`"Difference between two distributions: `_ti'"') index(`=cond("`index'"=="", "fgt", "`index'")');
if inlist("`index'", "", "fgt", "ede") ereturn scalar alpha = `alpha';
ereturn local cmdline `"dipov `_full0'"';

end;