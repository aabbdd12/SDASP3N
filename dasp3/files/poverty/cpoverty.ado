*! cpoverty: the poverty gap curves and the cumulative poverty gap curves (DASP 3.10)
*! Conceived and programmed by Dr. Araar Abdelkrim, Universite Laval, Quebec, Canada (2006-2026)
*  The points are computed in one pass over the ranked observations (_dasp_kern.mata); the graph is drawn by _dasp_curve.
capture program drop cpoverty
program define cpoverty, rclass
version 15
syntax varlist(min=1) [, HSize(varname) PLine(string) HGroup(varname) MIN(real 0) MAX(real 1) CURVE(string) TYPE(string) DIF(string) ///
	PARTition(string) LRES(int 0) DEC(string) SRES(string) DGRA(int 1) SGRA(string) EGRA(string) *]
/* the observations with a missing value are left out, with a warning; the command then runs on the others */
qui _dasp_left `varlist' `hsize' `hgroup', count
if (r(N) > 0) {
	preserve
	_dasp_left `varlist' `hsize' `hgroup'
	cpoverty `0'
	return add
	exit
}
if ("`hgroup'" != "") _dasp_hgnum `hgroup'
if ("`type'" == "") local type nor
if ("`curve'" == "") local curve pg
if ("`dif'" == "no") local dif ""
if (!inlist("`curve'", "pg", "cpg")) {
	di as err "curve(`curve') is not possible: write pg (poverty gap) or cpg (cumulative poverty gap)"
	exit 198
}
_dasp_cvchk, type(`type') types(nor not) dif(`dif') difs(c1) partition(`partition') min(`min') max(`max') low(0) upp(1)
local part = r(part)
capture confirm number `pline'
if (!_rc) capture assert `pline' > 0
if (_rc) {
	di as err "pline() is needed: the poverty line, a number greater than 0"
	exit 198
}
tokenize `varlist'
local K : word count `varlist'
if ("`hgroup'" != "") {
	qui levelsof `hgroup', local(gl)
	local K : word count `gl'
	if (`K' > 60) {
		di as err "hgroup(): `K' groups; 60 at most"
		exit 198
	}
}
if ("`dif'" == "c1" & `K' < 2) {
	di as err "dif(c1) needs at least two curves: two variables or more, or the option hgroup()"
	exit 198
}
local C = cond("`curve'" == "pg", "PG", "CPG")
forvalues k = 1/`K' {
	local n`k' "``k''"
	if ("`hgroup'" != "") {
		local g : word `k' of `gl'
		local n`k' : label (`hgroup') `g'
		if (`"`n`k''"' == "`g'") local n`k' "Group: `g'"
	}
}
_dasp_kern
preserve
quietly {
	svyset
	local w "`r(wvar)'"
	tempvar fw
	gen double `fw' = 1
	if ("`hsize'" != "") replace `fw' = `hsize'
	if ("`w'" != "") replace `fw' = `fw'*`w'
	local ys ""
	forvalues k = 1/`K' {
		local ys `ys' _cory`k'
	}
	mata: _dk_cvpov(tokens("`varlist'"), "`fw'", "`hgroup'", `pline', "`curve'", `=("`type'" == "nor")', `min', `max', `part')
	drop _all
	mata: _dk_tovars(tokens("_perc `ys'"))
	if ("`dif'" == "c1") {
		forvalues k = `K'(-1)1 {
			replace _cory`k' = _cory`k' - _cory1
		}
	}
	label variable _perc "Percentiles (p)"
	forvalues k = 1/`K' {
		label variable _cory`k' `"`n`k''"'
		if ("`dif'" == "c1") label variable _cory`k' `"`=cond(`k' == 1, "No difference", `"`=cond(`K' > 2, `"`n`k''"', `"`C'_`n`k'' - `C'_`n1'"')'"')'"'
	}
}
local s = cond(`K' > 1, "s", "")
local title = cond("`curve'" == "pg", "Poverty gap curve`s'", "Cumulative poverty gap curve`s'")
local ytitle "`=cond("`type'" == "nor", "", "Not normalised ")'`C'(p)"
local lines `ys'
local ref ""
local sub ""
if ("`dif'" == "c1") {
	if (`K' > 2) local sub `"subtitle("each curve minus the one of `n1'")"'
	local title = "Difference between " + cond("`curve'" == "pg", "poverty gap curves", "cumulative poverty gap curves")
	local ytitle "Difference"
	gettoken ref lines : ys
	local ref "ref(`ref')"
}
if (`lres' == 1) _dasp_cvlist `lines', x(_perc) dec(`dec')
if (`dgra' != 0 | `"`sgra'`egra'"' != "") {
	_dasp_curve `lines', x(_perc) title("`title'") `sub' ytitle("`ytitle'") xtitle("Percentiles (p)") min(`min') max(`max') `ref' ///
		sgra(`"`sgra'"') egra(`"`egra'"') opts(`options')
}
return scalar points = _N
return scalar min = `min'
return scalar max = `max'
return scalar pline = `pline'
if (`"`sres'"' != "") {
	label data "cpoverty: the points of the curves"
	qui save `"`sres'"', replace
}
end
