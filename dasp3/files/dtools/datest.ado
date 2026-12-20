*! datest: the test of an estimate, from its value and its standard error (DASP 3.10)
*! Conceived and programmed by Dr. Araar Abdelkrim, Universite Laval, Quebec, Canada (2006-2026)
capture program drop datest
program define datest, rclass
version 15
syntax [anything] [, EST(string) STE(string) SLEVEL(real 5) DF(string) DIST(string) CONF(string) DGR(int 0) DGRA(int 0) SGRA(string) EGRA(string) *]
foreach o in est ste {
	if ("``o''" == "") {
		di as err "`o'() is required: `=cond("`o'" == "est", "the estimate", "its standard error")'"
		exit 198
	}
	capture local `o' = ``o''
	capture confirm number ``o''
	if (_rc) {
		di as err "`o'() must be a number"
		exit 198
	}
}
if (`ste' <= 0) {
	di as err "ste() must be greater than 0"
	exit 198
}
if (!inrange(`slevel', .01, 50)) {
	di as err "slevel() must be between 0.01 and 50: the level of significance, in percent"
	exit 198
}
if ("`dist'" == "") local dist = cond("`df'" != "", "tstud", "norm")
if (!inlist("`dist'", "norm", "tstud")) {
	di as err "dist(`dist') is not possible: write norm (normal) or tstud (Student)"
	exit 198
}
if ("`conf'" == "") local conf ts
if (!inlist("`conf'", "ts", "lb", "ub")) {
	di as err "conf(`conf') is not possible: write ts (two-sided), lb (lower bound) or ub (upper bound)"
	exit 198
}
local stud = ("`dist'" == "tstud")
if (`stud') {
	if ("`df'" == "") local df 100
	capture confirm number `df'
	if (!_rc) capture assert `df' > 0
	if (_rc) {
		di as err "df() must be a number greater than 0: the degrees of freedom"
		exit 198
	}
}
local test ""
if (`"`anything'"' != "") {
	capture local test = `anything'
	capture confirm number `test'
	if (_rc) {
		di as err `"`anything': the value to test must be a number"'
		exit 198
	}
}
local z = cond(`stud', "t", "z")
local Z = cond(`stud', "T", "Z")
local level = 100 - `slevel'
local law "normal distribution"
if (`stud') local law = "degrees of freedom: " + strofreal(`df')
local a = `slevel'/100/cond("`conf'" == "ts", 2, 1)
local c = cond(`stud', invttail(`=cond(`stud', "`df'", "1")', `a'), invnormal(1 - `a'))
local lb = cond("`conf'" == "ub", ., `est' - `c'*`ste')
local ub = cond("`conf'" == "lb", ., `est' + `c'*`ste')
local z0 = `est'/`ste'
local p0 = cond(`stud', 2*ttail(`=cond(`stud', "`df'", "1")', abs(`z0')), 2*normal(-abs(`z0')))
di as text _n "{hline 13}{c TT}{hline 70}"
di as text _col(14) "{c |}" _col(19) "Estimate" _col(31) "Std. err." _col(48) "`z'" _col(52) "P>|`z'|" _col(62) "[`=strofreal(`level')'% conf. interval]"
di as text "{hline 13}{c +}{hline 70}"
* the decimals: three significant digits, at least, for the standard error
local d = max(0, min(10, 3 - floor(log10(`ste'))))
foreach o in est ste lb ub {
	local s`o' = strtrim(string(``o'', "%20.`d'fc"))
}
if (`lb' >= .) local slb "-infinity"
if (`ub' >= .) local sub "+infinity"
di as text "    Estimate" _col(14) "{c |}" as res _col(15) %12s "`sest'" _col(28) %12s "`sste'" _col(41) %8.4f `z0' _col(51) %6.4f `p0' _col(58) %13s "`slb'" _col(72) %13s "`sub'"
di as text "{hline 13}{c BT}{hline 70}"
return scalar est = `est'
return scalar ste = `ste'
return scalar lb = `lb'
return scalar ub = `ub'
if ("`test'" != "") {
	local t = (`est' - `test')/`ste'
	local pl = cond(`stud', 1 - ttail(`=cond(`stud', "`df'", "1")', `t'), normal(`t'))
	local pu = cond(`stud', ttail(`=cond(`stud', "`df'", "1")', `t'), normal(-`t'))
	local p = min(1, 2*min(`pl', `pu'))
	local s = strtrim(string(`test', "%10.0g"))
	if (substr("`s'", 1, 1) == ".") local s "0`s'"
	if (substr("`s'", 1, 2) == "-.") local s = "-0" + substr("`s'", 2, .)
	di as text " `z' = (estimate - `s')/std. err. = " as res strtrim(string(`t', "%9.4f")) as text "     `law'" "     level of significance: `=strofreal(`slevel')'%"
	di
	_ttest center2 "H0: estimate <= `s'" "H0: estimate = `s'" "H0: estimate >= `s'"
	_ttest center2 "H1: estimate > `s'" "H1: estimate != `s'" "H1: estimate < `s'"
	foreach q in pu p pl {
		local f`q' : di %6.4f ``q''
		local d`q' = cond(``q'' > `slevel'/100, "H0 is not rejected", "H0 is rejected")
	}
	_ttest center2 "Pr(`Z' > `z') = @`fpu'@" "Pr(|`Z'| > |`z'|) = @`fp'@" "Pr(`Z' < `z') = @`fpl'@"
	_ttest center2 "`dpu'" "`dp'" "`dpl'"
	di as text "{hline 84}"
	return scalar test = `test'
	return scalar `z' = `t'
	return scalar p = `p'
	return scalar p_l = `pl'
	return scalar p_u = `pu'
}
if (`dgr' != 1 & `dgra' != 1 & `"`sgra'`egra'"' == "") exit
* ------------------------------------------------------------------------------------------------ the graph: the distribution of the estimate, the part outside the interval
preserve
quietly {
	drop _all
	set obs 2001
	local k = cond(`stud', min(8, max(4, invttail(`=cond(`stud', "`df'", "1")', .0005))), 4)
	if ("`test'" != "") local k = max(`k', min(12, abs(`est' - `test')/`ste' + .5))
	gen double x = `est' + `ste'*(-`k' + 2*`k'*(_n - 1)/2000)
	gen double f = `=cond(`stud', "tden(`df', (x - `est')/`ste')", "normalden((x - `est')/`ste')")'/`ste'
	gen double lo = f if x <= `lb' & `lb' < .
	gen double up = f if x >= `ub' & `ub' < .
}
local xl "xline(`est', lcolor(gs8) lwidth(thin))"
if ("`test'" != "") local xl `"`xl' xline(`test', lcolor(cranberry) lpattern(dash))"'
local g ""
if (`lb' < .) local g "(area lo x, fcolor(navy%35) lcolor(%0) lwidth(none))"
if (`ub' < .) local g "`g' (area up x, fcolor(navy%35) lcolor(%0) lwidth(none))"
twoway `g' (line f x, lcolor(navy)), `xl' xtitle("Level of the estimate") ytitle("Density") title("The estimate and its confidence interval (`=strofreal(`level')'%)") ///
	legend(order(`=1 + (`lb' < .) + (`ub' < .)' "Distribution of the estimate" 1 "Outside the interval") size(small)) ///
	note(`"`=cond("`test'" != "", "Dashed line: the value tested (`s')", "")'"') xlabel(#6, labsize(small) nogrid) ylabel(, labsize(small) angle(horizontal) nogrid) ///
	plotregion(margin(zero)) graphregion(fcolor(white) margin(medlarge)) `options'
if (`"`sgra'"' != "") graph save `"`sgra'"', replace
if (`"`egra'"' != "") {
	qui graph export `"`egra'"', replace
	di as text `"(graph exported: `egra')"'
}
restore
end
