*! datest: the test of an estimate, from its value and its standard error (DASP 3.10)
*! Conceived and programmed by Dr. Araar Abdelkrim, Universite Laval, Quebec, Canada (2006-2026)
capture program drop datest
program define datest, rclass
version 15
syntax [anything] [, EST(string) STE(string) SLEVEL(real 5) DF(string) DIST(string) CONF(string) H1(string) DGR(int 0) DGRA(int 0) SGRA(string) EGRA(string) *]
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
* H1, what the user wants to show, and the interval that goes with it: one gives the other
local side = subinstr(`"`h1'"', " ", "", .)
if (`"`side'"' != "") {
	local side = cond(inlist(`"`side'"', "!=", "~=", "ne"), "ne", cond(inlist(`"`side'"', ">", "gt"), "gt", cond(inlist(`"`side'"', "<", "lt"), "lt", "")))
	if ("`side'" == "") {
		di as err `"h1(`h1') is not possible: write h1(!=), h1(>) or h1(<)"'
		exit 198
	}
	if ("`conf'" == "") local conf = cond("`side'" == "gt", "lb", cond("`side'" == "lt", "ub", "ts"))
}
if ("`conf'" == "") local conf ts
if ("`side'" == "") local side = cond("`conf'" == "lb", "gt", cond("`conf'" == "ub", "lt", "ne"))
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
di as text _col(14) "{c |}" _col(15) %12s "Value" _col(28) %12s "Std. err." _col(42) %9s "`z'" _col(53) %7s "P>|`z'|" %24s "[`=strofreal(`level')'% conf. interval]"
di as text "{hline 13}{c +}{hline 70}"
* the numbers as Stata writes them, with the 0 before the point
local slb "-infinity"
local sub "+infinity"
foreach o in est ste lb ub {
	if (``o'' < .) {
		local s`o' = strtrim(string(``o'', "%9.0g"))
		if (substr("`s`o''", 1, 1) == ".") local s`o' "0`s`o''"
		if (substr("`s`o''", 1, 2) == "-.") local s`o' = "-0" + substr("`s`o''", 2, .)
	}
}
di as text "    Estimate" _col(14) "{c |}" as res _col(15) %12s "`sest'" _col(28) %12s "`sste'" _col(42) %9.4f `z0' _col(53) %7.4f `p0' _col(60) %12s "`slb'" _col(73) %12s "`sub'"
di as text "{hline 13}{c BT}{hline 70}"
return scalar est = `est'
return scalar ste = `ste'
return scalar lb = `lb'
return scalar ub = `ub'
if ("`test'" != "") {
	_dasp_test, est(`est') se(`ste') value(`test') df(`=cond(`stud', "`df'", "")') slevel(`slevel') h1(`side') what("Estimate = `sest'") name("true value") subject("the true value")
	foreach o in t p p_l p_u {
		local `o' = r(`o')
	}
	foreach o in tail h0 h1 judge1 judge2 value {
		local `o' "`r(`o')'"
	}
	return scalar test = `test'
	return scalar `z' = `t'
	return scalar p = `p'
	return scalar p_l = `p_l'
	return scalar p_u = `p_u'
}
if (`dgr' != 1 & `dgra' != 1 & `"`sgra'`egra'"' == "") exit
* ------------------------------------------------------------------------------------------------ the graph: the distribution of the estimate, its confidence interval, and the
* part outside it. With a value to test, the interval is the one of H1: H0 is rejected when the value tested is outside. The area beyond this value is the p-value
preserve
local gc = cond("`test'" == "", "`conf'", cond("`side'" == "gt", "lb", cond("`side'" == "lt", "ub", "ts")))
local a = `slevel'/100/cond("`gc'" == "ts", 2, 1)
local c = cond(`stud', invttail(`=cond(`stud', "`df'", "1")', `a'), invnormal(1 - `a'))
foreach u in l u {
	local g`u' = `est' + cond("`u'" == "l", -1, 1)*`c'*`ste'
	local t`u' = strtrim(string(`g`u'', "%9.0g"))
	if (substr("`t`u''", 1, 1) == ".") local t`u' "0`t`u''"
	if (substr("`t`u''", 1, 2) == "-.") local t`u' = "-0" + substr("`t`u''", 2, .)
}
if ("`gc'" == "lb") local tu "+infinity"
if ("`gc'" == "ub") local tl "-infinity"
local lev = strofreal(`level')
quietly {
	drop _all
	set obs 2003
	local w = max(4, 1.4*`c')*`ste'
	local lo = `est' - `w'
	local hi = `est' + `w'
	if ("`test'" != "") {
		local lo = min(`lo', `test' - .4*`ste')
		local hi = max(`hi', `test' + .4*`ste')
	}
	gen double x = `lo' + (`hi' - `lo')*(_n - 1)/2000 in 1/2001
	replace x = `gl' in 2002
	replace x = `gu' in 2003
	sort x
	gen double f = `=cond(`stud', "tden(`df', (x - `est')/`ste')", "normalden((x - `est')/`ste')")'/`ste'
	sum f, meanonly
	local top = 1.05*r(max)
	sum f if x >= `gu', meanonly
	local edge = r(max) + .05*`top'
	* the part outside the interval in light blue, the interval under an arrow
	local layers ""
	local words ""
	local lay 0
	foreach u in l u {
		if ("`gc'" == cond("`u'" == "l", "ub", "lb")) continue
		local s = cond("`u'" == "l", -1, 1)
		gen double f`u' = f if `s'*(x - `est') >= `c'*`ste'
		local layers "`layers' (area f`u' x, fcolor(ltblue) lcolor(%0) lwidth(none))"
		local ++lay
		if ("`test'" != "") {
			* the text, not on the line of the value tested
			local at = `est' + `s'*(`c'*`ste' + `w')/2
			local h = .07*(`hi' - `lo')
			if (abs(`at' - `test') < `h') local at = cond(`test' > `at', `test' - `h', `test' + `h')
			local words `"`words' `edge' `at' "Reject H0""'
		}
	}
	* the arrow of the interval: above the light blue part, with a small bar at its beginning
	local y = `edge' - .02*`top'
	local b1 = `y' - .025*`top'
	local b2 = `y' + .025*`top'
	local start ""
	if ("`gc'" != "ts") local start "(pci `b1' `=cond("`gc'" == "lb", `gl', `gu')' `b2' `=cond("`gc'" == "lb", `gl', `gu')', lcolor(ebblue) lwidth(medthick))"
	if ("`gc'" == "ts") local bar "pcarrowi `y' `est' `y' `gl' `y' `est' `y' `gu'"
	if ("`gc'" == "lb") local bar "pcarrowi `y' `gl' `y' `hi'"
	if ("`gc'" == "ub") local bar "pcarrowi `y' `gu' `y' `lo'"
}
local out = strofreal(`a')
if (substr("`out'", 1, 1) == ".") local out "0`out'"
if ("`gc'" == "ts") local out "`out' + `out'"
local titles `"note("The estimate and its `lev'% confidence interval.", size(small))"'
local vline ""
local vkey ""
if ("`test'" != "") {
	local at = `est'
	local h = .11*(`hi' - `lo')
	if (abs(`at' - `test') < `h') local at = cond(`test' > `at', `test' - `h', `test' + `h')
	local words `"text(`words' `=`y' - .075*`top'' `at' "Do not reject H0", size(small))"'
	local say = "`value' is " + cond(substr("`judge1'", 1, 6) == "Reject", "out of", "in") + " the `lev'% interval."
	local titles `"note("`h1'" "`say'" "`judge1'" "`judge2'", size(small))"'
	local vline "(scatteri 0 `test' `top' `test', recast(line) lcolor(navy) lwidth(medthick))"
	local vkey `"`=`lay' + 4' "Value tested: `value'""'
}
twoway `layers' (line f x, lcolor(black)) (`bar', lcolor(ebblue) mcolor(ebblue) lwidth(medthick)) (scatteri `y' `est' `top' `est', recast(line) lcolor(black) lpattern(dash) lwidth(medthin)) `vline' `start', ///
	xtitle("Value") ytitle("Density") `titles' `words' ///
	legend(order(1 "Outside the interval: `out'" `=`lay' + 3' "Estimate: `sest'" `=`lay' + 2' "`lev'% interval: `tl' to `tu'" `vkey') cols(2) size(small) symxsize(*.6)) ///
	xlabel(#6, labsize(small) nogrid) ylabel(, labsize(small) angle(horizontal) nogrid) ///
	yscale(range(0 `top')) plotregion(margin(zero)) graphregion(fcolor(white) margin(medlarge)) `options'
if (`"`sgra'"' != "") graph save `"`sgra'"', replace
if (`"`egra'"' != "") {
	qui graph export `"`egra'"', replace
	di as text `"(graph exported: `egra')"'
}
restore
end
