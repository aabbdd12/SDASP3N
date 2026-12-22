*! imbi: marginal benefit incidence (DASP 3.10)
*! Conceived and programmed by Dr. Araar Abdelkrim, Universite Laval, Quebec, Canada (2010-2026)
*  appr(aq): the nonlinear regression of Ajwad and Wodon (2002); appr(dlle): the derivative of a local linear regression (cnpe).
*  The quintiles are made in each region (_dk_xtileby); the rates of the cells by _dk_imbi (_dasp_kern.mata).

#delim ;
capture program drop imbi;
program define imbi, eclass;
version 15;
syntax varlist(min=2 max=2)[,
HRegion(varname)
WELfare(varname)
APPR(string)
dec(int 6)
BAND(real 0.1)
MIN(real 0)
MAX(real 1)
drr(int 0) DSTE(int 0) LEVEL(real 95) DGRA(numlist int >=1 <=2) DCI(string) SGRA(string) EGRA(string) * ];
if ("`appr'" == "") local appr aq;
if (!inlist("`appr'", "aq", "dlle")) {;
	di as err "appr(`appr') is not possible: write aq or dlle";
	exit 198;
};
if (!inlist("`dci'", "", "yes", "no")) {;
	di as err "dci(`dci') is not possible: write yes or no";
	exit 198;
};
preserve;
_dasp_left `varlist' `welfare' `hregion';
tokenize `varlist';
tempvar sw reg;
local hweight="";
_dasp_wvar;
local hweight=`"`e(wvar)'"';
cap ereturn clear;
qui gen `sw'=1;
if ("`hweight'"~="")       qui replace `sw'=`sw'*`hweight';
/* the regions, numbered 1 to nreg */
qui egen `reg' = group(`hregion');
qui sum `reg', meanonly;
local nreg = r(max);
cap drop quin;
gen quin=0;
cap drop hs;
cap drop qt;
gen hs=1;
qui gen qt=.;
_dasp_kern;
mata: _dk_xtileby("`welfare'", "`sw'", "`reg'", `nreg', 5, "qt");
qui replace quin = qt if inrange(`reg',1,`nreg');
cap label drop lequin;
label define lequin 1 "Quintile 1" 2 "Quintile 2" 3 "Quintile 3" 4 "Quintile 4" 5 "Quintile 5";
label val quin lequin;
/* the average incidence: the rate of the quintile over the rate of the population */
tempvar wu we;
qui gen double `wu' = `sw'*`1';
qui gen double `we' = `sw'*`2';
qui sum `wu', meanonly; local U = r(sum);
qui sum `we', meanonly; local E = r(sum);
forvalues j=1/5 {;
	qui sum `wu' if quin==`j', meanonly; local u`j' = r(sum);
	qui sum `we' if quin==`j', meanonly;
	local avi`j' = (`u`j''/r(sum))/(`U'/`E');
};
if ("`appr'"=="aq") {;
cap drop avr_`hregion'_q;
gen avr_`hregion'_q=0;
cap drop _ww;
gen _ww=0;
forvalues j=1/5 {;
cap drop avr_`hregion'_l`j';
gen  avr_`hregion'_l`j'=0;
cap drop alpha`j';
gen alpha`j'=0;
local b = (`j'-1)*`nreg'+1;
local e = `j'*`nreg';
qui replace alpha`j'=1 in `b'/`e';
};
mata: _dk_imbi("`1'", "`2'", "`sw'", "`reg'", "quin", `nreg', "avr_`hregion'_q", tokens("avr_`hregion'_l1 avr_`hregion'_l2 avr_`hregion'_l3 avr_`hregion'_l4 avr_`hregion'_l5"), "_ww");
local dr;
if (`drr'==0) local dr = "qui";
local kp = 5*`nreg';
qui keep in 1/`kp';
`dr' regress  avr_`hregion'_q  alpha1 alpha2 alpha3 alpha4 alpha5
avr_`hregion'_l1 avr_`hregion'_l2 avr_`hregion'_l3 avr_`hregion'_l4 avr_`hregion'_l5 [aw=_ww], nocons
;
`dr' nl (avr_`hregion'_q =
{a1}*alpha1+{a2}*alpha2+{a3}*alpha3+{a4}*alpha4+{a5}*alpha5+
{b1}*avr_`hregion'_l1 +{b2}*avr_`hregion'_l2+{b3}*avr_`hregion'_l3+{b4}*avr_`hregion'_l4
+
(
( 4*(  1 - {b1}/(4+{b1}) -{b2}/(4+{b2}) -{b3}/(4+{b3}) -{b4}/(4+{b4})  ) )
/
( {b1}/(4+{b1})+{b2}/(4+{b2})+{b3}/(4+{b3})+{b4}/(4+{b4}) )
)*avr_`hregion'_l5
) [aw=_ww],
initial(a1 _b[alpha1] a2 _b[alpha2] a3 _b[alpha3]  a4 _b[alpha4] a5 _b[alpha5]
b1 _b[avr_`hregion'_l1] b2 _b[avr_`hregion'_l2]  b3 _b[avr_`hregion'_l3]  b4 _b[avr_`hregion'_l4]
 );
 cap matrix drop aa;
 matrix aa = e(b);
 local temp = 0;
 forvalues i=1/4 {;
 local j = `i'+5;
 local b`i' = el(aa,1,`j');
 local temp = `temp' + `b`i''/(4+`b`i'');
 };
local b5 = 4*(1-`temp')/`temp';
/* the standard errors (delta method on the estimates of nl): alpha, beta and the marginal benefit 5 b/(4 + b) of each quintile;
   the marginal benefits add up to 5, so the one of quintile 5 is 5 minus the others */
local T "(_b[/b1]/(4+_b[/b1]) + _b[/b2]/(4+_b[/b2]) + _b[/b3]/(4+_b[/b3]) + _b[/b4]/(4+_b[/b4]))";
qui nlcom (a1: _b[/a1]) (a2: _b[/a2]) (a3: _b[/a3]) (a4: _b[/a4]) (a5: _b[/a5])
	(b1: _b[/b1]) (b2: _b[/b2]) (b3: _b[/b3]) (b4: _b[/b4]) (b5: 4*(1-`T')/`T')
	(m1: 5*_b[/b1]/(4+_b[/b1])) (m2: 5*_b[/b2]/(4+_b[/b2])) (m3: 5*_b[/b3]/(4+_b[/b3])) (m4: 5*_b[/b4]/(4+_b[/b4])) (m5: 5 - 5*`T');
tempname NB NV;
matrix `NB' = r(b);
matrix `NV' = r(V);
cap drop marginBen;
qui gen marginBen = 0;
cap drop alpha;
qui gen alpha = 0;
cap drop beta;
qui gen beta = 0;
cap drop Group;
qui gen Group = "";
tempname MB SM AI;
matrix `MB' = J(5, 1, .);
matrix `SM' = J(5, 1, .);
matrix `AI' = J(5, 1, .);
 forvalues i=1/5 {;
 qui replace Group = "Quintile `i'" in `i';
 qui replace alpha = el(aa,1,`i') in `i';
 qui replace beta = `b`i'' in `i';
 qui replace marginBen = 5*`b`i''/(4+`b`i'') in `i';
 matrix `MB'[`i', 1] = 5*`b`i''/(4+`b`i'');
 matrix `SM'[`i', 1] = sqrt(`NV'[10+`i', 10+`i']);
 matrix `AI'[`i', 1] = `avi`i'';
 };
 disp in green "{hline 70}";
       if ("`hweight'"!="") di as text     "{col 5}Sampling weight    :  `hweight'";
       if ("`hregion'"!="")  di as text     "{col 5}Regional variable  :  `hregion'";
	   if ("`hregion'"!="")  di as text     "{col 5}Number of regions  :  `nreg'";
disp in green "{hline 70}";
dis "Marginal Benefit Incidence";
dis  "Estimated with the Ajwad & Wodon approach";
_dasp_tab new, col(5) level(`level');
_dasp_tab width 20| 16 16 16 16;
_dasp_tab numfmt %16.0g %16.`dec'f %16.`dec'f %16.`dec'f %16.`dec'f;
_dasp_tab sep, top;
_dasp_tab titles "Group" "alpha" "beta" "Marginal benefit" "Average benefit";
_dasp_tab sep, mid;
forvalues i=1/5 {;
	_dasp_tab numcolor white yellow yellow yellow yellow;
	_dasp_tab row "Quintile `i'" alpha[`i'] beta[`i'] marginBen[`i'] `avi`i'';
	if (`dste' == 1) {;
		_dasp_tab numcolor white green green green;
		_dasp_tab row "" sqrt(`NV'[`i',`i']) sqrt(`NV'[5+`i',5+`i']) sqrt(`NV'[10+`i',10+`i']) "";
	};
};
_dasp_tab sep, bot;
di as text "{col 5}Average benefit: the rate of participation of the quintile over the one of the population.";
ereturn matrix mbi = `MB';
ereturn matrix se_mbi = `SM';
ereturn matrix abi = `AI';
if ("`dgra'" != "") {;
	tempname AL BE;
	matrix `AL' = `NB'[1, 1..5];
	matrix `BE' = `NB'[1, 6..10];
	local nf : word count `dgra';
	foreach f of local dgra {;
		local sv ""; local ev "";
		if (`"`sgra'"' != "") local sv = cond(`nf' > 1, subinstr(`"`sgra'"', ".gph", "", .) + "_`f'.gph", `"`sgra'"');
		if (`"`egra'"' != "") {;
			local ev `"`egra'"';
			if (`nf' > 1) {;
				local ext = substr(`"`egra'"', strrpos(`"`egra'"', "."), .);
				local ev = substr(`"`egra'"', 1, strrpos(`"`egra'"', ".") - 1) + "_`f'" + "`ext'";
			};
		};
		_imbi_fig, fig(`f') mb(e(mbi)) se(e(se_mbi)) ai(e(abi)) al(`AL') be(`BE') hregion(`hregion') nreg(`nreg')
			dci(`dci') level(`level') sgra(`sv') egra(`ev') `options';
	};
};
};
if ("`appr'"=="dlle") {;
tempvar u_sta  e_sta ;
gen `u_sta' =  `sw'*`1';
gen `e_sta' =  `sw'*`2';
qui sum `u_sta' ;
local s1=r(sum);
qui sum `e_sta' ;
local s2=r(sum);
local ave_rate = `s1'/`s2';
tempvar s1 s2;
by `hregion', sort : egen float `s1' = sum(`u_sta') ;
by `hregion', sort : egen float `s2' = sum(`e_sta') ;
tempvar av_pr_regi;
gen    `av_pr_regi' = `s1'/`s2';
cap drop `s1' `s2';
tempvar s1 s2;
by `hregion' quin, sort : egen float `s1' = sum(`u_sta');
by `hregion' quin, sort : egen float `s2' = sum(`e_sta');
tempvar av_pr_regi_quin;
gen    `av_pr_regi_quin' = `s1'/`s2';
cnpe `av_pr_regi_quin', xvar(`av_pr_regi') hgroup(quin) type(dnp)
min(`min') max(`max')  band(`band')
xline(`ave_rate')
yline(1)
title("Marginal benefit incidence:")
subtitle("Quintiles are defined at regional level")
xtitle("Average Benefit")
ytitle("MBI")
;
};
end;
#delim cr

* the figures of imbi: 1 = the average and the marginal incidence of the quintiles; 2 = the rate of a quintile against the one of the other
* quintiles of its region (quintiles 1 and 5: a dot by region), with the lines of the model of Ajwad and Wodon
capture program drop _imbi_fig
program define _imbi_fig
version 15
syntax [, FIG(int 1) MB(string) SE(string) AI(string) AL(string) BE(string) HREGION(string) NREG(int 1) DCI(string) LEVEL(real 95) ///
	SGRA(string) EGRA(string) *]
tempname M S A L B
matrix `M' = `mb'
matrix `S' = `se'
matrix `A' = `ai'
matrix `L' = `al'
matrix `B' = `be'
_dasp_gcol vivid
local c1 "`r(c1)'"
local c2 "`r(c2)'"
local z = invnormal(1 - (1 - `level'/100)/2)
if (`fig' == 1) {
	preserve
	quietly {
		drop _all
		set obs 5
		gen q = _n
		gen double xa = q - 0.2
		gen double xm = q + 0.2
		gen double a = .
		gen double m = .
		gen double lb = .
		gen double ub = .
		forvalues i = 1/5 {
			replace a = `A'[`i', 1] in `i'
			replace m = `M'[`i', 1] in `i'
			replace lb = `M'[`i', 1] - `z'*`S'[`i', 1] in `i'
			replace ub = `M'[`i', 1] + `z'*`S'[`i', 1] in `i'
		}
	}
	local ci ""
	if ("`dci'" == "yes") local ci "(rcap ub lb xm, lcolor(gs5) lwidth(thin))"
	twoway (bar a xa, barwidth(0.37) color("`c1'") lwidth(none)) (bar m xm, barwidth(0.37) color("`c2'") lwidth(none)) `ci', ///
		yline(1, lpattern(dash) lcolor(gs8)) legend(order(1 "Average incidence" 2 "Marginal incidence") rows(1)) ///
		title("Average and marginal benefit incidence") ytitle("Relative to the population (1)", margin(r=2)) ///
		xtitle("Quintiles in each region (poorest to richest)") xlabel(1(1)5, noticks) ylabel(#5, angle(horizontal)) yscale(range(0)) ///
		plotregion(margin(b=0)) graphregion(fcolor(white) margin(medlarge)) `options'
}
else {
	preserve
	quietly {
		local k = 5*`nreg'
		keep in 1/`k'
		gen q = int((_n - 1)/`nreg') + 1
		gen double y = avr_`hregion'_q
		gen double x = .
		forvalues j = 1/5 {
			replace x = avr_`hregion'_l`j' if q == `j'
		}
	}
	local a1 = `L'[1, 1]
	local b1 = `B'[1, 1]
	local a5 = `L'[1, 5]
	local b5 = `B'[1, 5]
	twoway (scatter y x if q == 1, mcolor("`c1'%70") msize(small)) (function y = `a1' + `b1'*x, range(`=max(0, -`a1'/`b1')' `=min(1, (1 - `a1')/`b1')') lcolor("`c1'")) ///
		(scatter y x if q == 5, mcolor("`c2'%70") msize(small)) (function y = `a5' + `b5'*x, range(`=max(0, -`a5'/`b5')' `=min(1, (1 - `a5')/`b5')') lcolor("`c2'")) ///
		(function y = x, range(0 1) lcolor(gs8) lpattern(dash)), ///
		legend(order(2 "Quintile 1" 4 "Quintile 5" 5 "45-degree line") rows(1)) ///
		title("The rate of a quintile and the one of its region") xtitle("Rate of participation of the other quintiles of the region") ///
		ytitle("Rate of participation of the quintile", margin(r=2)) xlabel(0(.2)1) ylabel(0(.2)1, angle(horizontal)) ///
		graphregion(fcolor(white) margin(medlarge)) `options'
}
if (`"`sgra'"' != "") graph save `"`sgra'"', replace
if (`"`egra'"' != "") {
	qui graph export `"`egra'"', replace
	di as text `"(graph exported: `egra')"'
}
restore
end
