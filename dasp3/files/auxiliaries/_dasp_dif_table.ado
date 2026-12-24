*! _dasp_dif_table: the table of a difference between two estimates (dimean, dipola, ogtpr), drawn by _dasp_tab, and its test (DASP 3.10)
#delim ;
capture program drop _dasp_dif_table;
program define _dasp_dif_table, rclass;
version 15;
syntax varlist(min=2 max=2)[,
NAME1(string) NAME2(string)
M1(real 1)  M2(real 1)
S1(real 1)  S2(real 1)
DF1(int 1)   DF2(int 1)
DIF(real 0) SDIF(real 1)
LEVEL(real 95) INDEP(int 0)
CONF(string)
TEST(string)
PL1(string) PL2(string)
DEC(int -1)
];
if ("`conf'"=="") local conf="ts";
if (!inlist("`conf'", "ts", "lb", "ub")) {;
display as err "conf(`conf') is not a type of confidence interval: write ts, lb or ub";
exit 198;
};
local a = (100-`level')/100;
if ("`conf'"=="ts") local a = (100-`level')/200;
local df  = `df1';
if (`indep' == 0) local df  = `df1'+`df2' ;
local dec = min(`dec', 8);
local f = cond(`dec' < 0, "%9.0g", "%18.`dec'f");
local pl = ("`pl1'" != "");
_dasp_tab new, col(`=5+`pl'') level(`level');
_dasp_tab numfmt . `f' `f' `f' `f' %12.0g;
_dasp_tab titles " " "Estimate" "STE" "LB" "UB" "P.Line";
forvalues i=1/3 {;
local m = cond(`i'==1, `m1', cond(`i'==2, `m2', `dif'));
local s = cond(`i'==1, `s1', cond(`i'==2, `s2', `sdif'));
local d = cond(`i'==1, `df1', cond(`i'==2, `df2', `df'));
local lb = cond("`conf'"=="ub", ., `m' - invttail(`d', `a')*`s');
local ub = cond("`conf'"=="lb", ., `m' + invttail(`d', `a')*`s');
local nm = cond(`i'==1, `"`name1'"', cond(`i'==2, `"`name2'"', "Difference"));
local z = cond(`i'==1, "`pl1'", cond(`i'==2, "`pl2'", `""---""'));
if (`i'==3) _dasp_tab sep, mid;
_dasp_tab row `"`nm'"' `m' `s' `lb' `ub' `z';
};
_dasp_tab sep, bot;
/* the row of the table, kept for the results in e() (_dasp_epost): the difference, its bounds, then the two estimates */
local _lb = cond("`conf'"=="ub", ., `dif' - invttail(`df', `a')*`sdif');
local _ub = cond("`conf'"=="lb", ., `dif' + invttail(`df', `a')*`sdif');
matrix _dasp_tb = (`dif', `sdif', `_lb', `_ub', ., `m1', `s1', `m2', `s2');
global dasp_tb_names "Population";
global dasp_tb_kind "two";
global dasp_tb_df "`df'";
global dasp_tb_df1 "`df1'";
global dasp_tb_df2 "`df2'";
global dasp_tb_level "`level'";
global dasp_tb_conf "`conf'";
return scalar pv = tprob(`df', `dif'/`sdif');

if ("`test'" ~= "") {;

/* the test of the difference, by _dasp_test */
_dasp_test, est(`dif') se(`sdif') value(`test') df(`df') slevel(`=100-`level'') conf(`conf') what(`"diff = `name2' - `name1'"');
return scalar pvl = r(p_l);
return scalar pvu = r(p_u);
};
end;
