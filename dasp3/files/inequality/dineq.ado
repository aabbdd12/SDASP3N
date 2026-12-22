#delimit ;
capture program drop dineq;
program define dineq, eclass;
_dasp_gpick `0';
syntax  namelist(min=2 max=2) [, ETHIC(string) FILE1(string) FILE2(string) 
RANK1(string)  RANK2(string)
HSize1(string) HSize2(string)
COND1(string)  COND2(string)  
HGROUP(string)
TYPE(string) LEVEL(real 95) CONF(string) TEST(string) 
EPSIlon(real 0.5)  THETA(real 1) p1(real 0.1) p2(real -1) p3(real 0.8) p4(real 0.9)
INISAVE(string) index(string) BOOT(string) NREP(string) TEST(string)
XFIL(string) XSHE(string)  XLAN(string) XTIT(string) MODREP(string)
DEC(int -1)
dec1(int 4)
dec2(int 4)
];
_dasp_ethic "`ethic'" `0';
if ("`hgroup'"!="") _dasp_hgnum `hgroup';
local _typed `"`0'"'; if (`dec'>=0) local 0 `"`0' dec1(`dec') dec2(`dec')"';


 if "`index'" == ""  local index = "gini" ;
 if ("`inisave'" ~="") {;
  qui asdbsave_di_dasp `_typed' ethic(`ethic') diabox(dineq);
  };

  /*
 if "`index'" == "gini"  dis "Index :  Gini index";
 if "`index'" == "agini" dis "Index :  Absolute Gini index";
 if "`index'" == "conc"  dis "Index :  Concentration index";
 if "`index'" == "aconc" dis "Index :  Absolute concentration index";
 
 if "`index'" == "atk"     dis "Index :  Atkinson index";
 if "`index'" == "entropy" dis "Index :  Generalised entropy index";
 if "`index'" == "covar"   dis "Index :  Coefficient of variation index";
 if "`index'" == "qr"   dis "Index :    Quantile ratio index ";
 if "`index'" == "sr"   dis "Index :    Share ratio index ";
*/

local indlist gini agini conc aconc atk entropy covar qr sr ;
if "`index'" ~= "" {;
local fal = 1 ;
foreach name of local indlist {;
	if "`name'" == "`index'" local fal = 0;
};
if `fal' == 1 {;
	dis as error "index(`index') is not an index of dineq: `indlist'";
	exit 198;
};
};
_dasp_ineqchk options, index(`index') rank(`rank1'`rank2') command(dineq) p1(`p1') p2(`p2') p3(`p3') p4(`p4') epsilon(`epsilon') conf(`conf');
 if ("`index'" == "agini" | "`index'" == "aconc")  local type = "abs" ;
if (`"`_gind'"' != "") {;
 local _gn = "Difference in the " + cond("`index'"=="agini", "absolute Gini index", cond("`index'"=="conc", "concentration index", cond("`index'"=="aconc", "absolute concentration index", cond("`index'"=="atk", "Atkinson index",
   cond("`index'"=="entropy", "generalised entropy index", cond("`index'"=="covar", "coefficient of variation", cond("`index'"=="qr", "quantile ratio", cond("`index'"=="sr", "share ratio", "Gini index"))))))));
 global dasp_gind `"iname(`"`_gn'"') `_gind'"';
};
gen_ineq_2d  `0' ;
/* the results in e(): the estimates of the table */
local _ix = cond("`index'"=="", "gini", "`index'");
local _ti = cond("`_ix'"=="agini", "Absolute Gini index", cond("`_ix'"=="conc", "Concentration index", cond("`_ix'"=="aconc", "Absolute concentration index",
 cond("`_ix'"=="atk", "Atkinson index", cond("`_ix'"=="entropy", "Generalised entropy index", cond("`_ix'"=="covar", "Coefficient of variation",
 cond("`_ix'"=="qr", "Quantile ratio", cond("`_ix'"=="sr", "Share ratio", "Gini index"))))))));
_dasp_epost dineq, title(`"Difference between two distributions: `_ti'"') index(`_ix');
ereturn local cmdline `"dineq `_full0'"';

end;
