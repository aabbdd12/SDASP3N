*! cpoverty: the poverty gap curves and the cumulative poverty gap curves (DASP 3.10)
*! Conceived and programmed by Dr. Araar Abdelkrim, Universite Laval, Quebec, Canada (2006-2026)
*  The points are computed in one pass over the ranked observations (_dasp_kern.mata); the graph is drawn by _dasp_curve.
capture program drop cpoverty
program define cpoverty, rclass
version 15
* the estimates of the user (e()) are put aside, and given back at the end: a curve does not clear them; with xval(), the curve writes its own
tempname _ue
_estimates hold `_ue', restore nullok
global dasp_hold "`_ue'"
syntax varlist(min=1) [, HSize(varname) PLine(string) HGroup(varname) MIN(real 0) MAX(real 1) CURVE(string) TYPE(string) DIF(string) POP(string) ///
	PARTition(string) LRES(int 0) DEC(string) SRES(string) DGRA(int 1) SGRA(string) EGRA(string) CONF(string) LEVEL(real 95) DCI(string) XVAL(string) APPROX(string) *]
/* the observations with a missing value are left out, with a warning; the command then runs on the others */
qui _dasp_left `varlist' `hsize' `hgroup', count
if (r(N) > 0) {
	preserve
	_dasp_left `varlist' `hsize' `hgroup'
	cpoverty `0'
	capture _estimates drop `_ue'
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
* approx(): between two values of the data, a straight line (1) or the definition of the quantile (0)
if (!inlist("`approx'", "", "0", "1")) {
	di as err "approx() must be 1 (between two values of the data, a straight line) or 0 (the definition of the quantile: the lowest value y with F(y) >= p)"
	exit 198
}
local step = ("`approx'" == "0")
if (`step' & "`curve'" == "cpg") {
	di as err "approx(0) is for the poverty gap curve, curve(pg); the cumulative curve is exact, with or without it"
	exit 198
}
if ("`dci'" == "yes" & "`dif'" != "") {
	di as err "dif() is for the curves without confidence intervals"
	exit 198
}
_dasp_cvchk, type(`type') types(nor not) dif(`dif') difs(c1) conf(`conf') dci(`dci') level(`level') partition(`partition') min(`min') max(`max') low(0) upp(1)
local part = r(part)
* xval(): the curves at given values, with their standard errors, in a table (no graph)
local xv = ("`xval'" != "")
if (`xv' & (`lres' == 1 | `"`sres'`sgra'`egra'"' != "")) {
	di as err "xval() gives a table: lres(), sres(), sgra() and egra() are for the curves"
	exit 198
}
if (`xv') {
	capture numlist "`xval'", sort range(>=0 <=1)
	if (_rc) {
		di as err "xval() must be one or more values of p, between 0 and 1"
		exit 198
	}
	local xval "`r(numlist)'"
	if ("`dif'" != "") {
		di as err "xval() gives the curves at given values, not their differences"
		exit 198
	}
	local dci yes
}
if (`xv') local min : word 1 of `xval'
if ("`conf'" == "") local conf ts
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
* with hgroup(), pop(yes) adds the curve of the population, the first one
if (!inlist("`pop'", "", "yes", "no")) {
	di as err "pop(`pop'): yes or no"
	exit 198
}
local withp = ("`hgroup'" != "" & "`pop'" == "yes")
* the table of xval() has the row of the population, as the other tables
if ("`dif'" == "c1" & `K' + `withp' < 2) {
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
local s = cond(`K' + `withp' > 1, "s", "")
local title = cond("`curve'" == "pg", "Poverty gap curve`s'", "Cumulative poverty gap curve`s'")
local ytitle "`=cond("`type'" == "nor", "", "Not normalised ")'`C'(p)"
_dasp_kern
preserve
quietly {
	svyset
	local sset "`r(settings)'"
	local w "`r(wvar)'"
	tempvar hs fw
	gen double `hs' = 1
	if ("`hsize'" != "") replace `hs' = `hsize'
	gen double `fw' = `hs'
	if ("`w'" != "") replace `fw' = `fw'*`w'
	local low ""
	local upp ""
	if ("`dci'" == "yes") {
		* the confidence intervals: one curve at a time, with the standard errors of the whole design
		if ("`sset'" == ", clear") svyset _n, vce(linearized)
		_dasp_df
		local tt = invttail(r(N_units) - r(N_strata), (100 - `level')/100/cond("`conf'" == "ts", 2, 1))
		local npts = `part' + 1
		local atarg ", J(0, 1, .)"
		if (`xv') {
			tempname AT
			matrix `AT' = (`=subinstr("`xval'", " ", "\", .)')
			local npts : word count `xval'
			local atarg `", st_matrix("`AT'")"'
		}
		local nor = ("`type'" == "nor")
		tempvar h f y
		gen double `h' = `hs'
		gen double `f' = `fw'
		gen double `y' = `1'
		local ys ""
		if (`withp') {
			tempname Mpop
			mata: _dk_svpov("`y'", "`h'", "`f'", `pline', "`curve'", `nor', `min', `max', `tt', "`Mpop'", `npts'`atarg', `step')
			local ys _corypop
			if ("`conf'" != "ub") local low _corylpop
			if ("`conf'" != "lb") local upp _coryupop
		}
		forvalues k = 1/`K' {
			if ("`hgroup'" != "") {
				replace `h' = `hs'*(`hgroup' == `:word `k' of `gl'')
				replace `f' = `fw'*(`hgroup' == `:word `k' of `gl'')
			}
			else replace `y' = ``k''
			tempname M`k'
			mata: _dk_svpov("`y'", "`h'", "`f'", `pline', "`curve'", `nor', `min', `max', `tt', "`M`k''", `npts'`atarg', `step')
			local ys `ys' _cory`k'
			if ("`conf'" != "ub") local low `low' _coryl`k'
			if ("`conf'" != "lb") local upp `upp' _coryu`k'
		}
		if (`xv') {
			local ms ""
			local nms ""
			forvalues k = 1/`K' {
				local ms `ms' `M`k''
				local nms `"`nms' `"`n`k''"'"'
			}
			if (`withp') {
				local ms `Mpop' `ms'
				local nms `"`"Population"' `nms'"'
			}
			noi _dasp_xvtab `ms', cmd(cpoverty) names(`nms') values(`xval') xname(p) what(`ytitle') title(`title' (z = `pline')) group(`hgroup') ///
				`=cond(`withp', "pop", "")' hsize(`hsize') level(`level') conf(`conf') dec(`dec') `=cond(`step', "notel(Quantile) notev(the lowest value y with F(y) >= p)", "")'
			return add
			return scalar pline = `pline'
			exit
		}
		drop _all
		set obs `=`part' + 1'
		if (`withp') {
			mata: _dk_tosv("`Mpop'", "_z")
			rename _z1 _perc
			rename _z2 _corypop
			if ("`conf'" != "ub") rename _z4 _corylpop
			if ("`conf'" != "lb") rename _z5 _coryupop
			drop _z*
		}
		forvalues k = 1/`K' {
			mata: _dk_tosv("`M`k''", "_z")
			if (`k' == 1 & !`withp') rename _z1 _perc
			rename _z2 _cory`k'
			if ("`conf'" != "ub") rename _z4 _coryl`k'
			if ("`conf'" != "lb") rename _z5 _coryu`k'
			drop _z*
		}
	}
	else {
	local ys = cond(`withp', "_corypop", "")
	forvalues k = 1/`K' {
		local ys `ys' _cory`k'
	}
	mata: _dk_cvpov(tokens("`varlist'"), "`fw'", "`hgroup'", `pline', "`curve'", `=("`type'" == "nor")', `min', `max', `part', `withp', `step')
	drop _all
	mata: _dk_tovars(tokens("_perc `ys'"))
	}
	if ("`dif'" == "c1") {
		* each curve minus the first one: the population, or the first group
		tempvar b
		gen double `b' = `=cond(`withp', "_corypop", "_cory1")'
		foreach v of local ys {
			replace `v' = `v' - `b'
		}
		drop `b'
	}
	label variable _perc "Percentiles (p)"
	if (`withp') {
		label variable _corypop `"`=cond("`dif'" == "c1", "No difference", "Population")'"'
		capture label variable _corylpop "Population: lower bound"
		capture label variable _coryupop "Population: upper bound"
	}
	forvalues k = 1/`K' {
		label variable _cory`k' `"`n`k''"'
		if ("`dif'" == "c1") label variable _cory`k' `"`=cond(`k' == 1 & !`withp', "No difference", `"`=cond(`K' + `withp' > 2, `"`n`k''"', `"`C'_`n`k'' - `C'_`=cond(`withp', "Population", "`n1'")'"')'"')'"'
		capture label variable _coryl`k' `"`n`k'': lower bound"'
		capture label variable _coryu`k' `"`n`k'': upper bound"'
	}
}
local lines `ys'
local ref ""
local sub ""
if ("`dif'" == "c1") {
	if (`K' + `withp' > 2) local sub `"subtitle("each curve minus the one of `=cond(`withp', "the population", "`n1'")'")"'
	local title = "Difference between " + cond("`curve'" == "pg", "poverty gap curves", "cumulative poverty gap curves")
	local ytitle "Difference"
	gettoken ref lines : ys
	local ref "ref(`ref')"
}
if (`lres' == 1) _dasp_cvlist `lines', x(_perc) low(`low') upp(`upp') level(`level') dec(`dec')
if (`dgra' != 0 | `"`sgra'`egra'"' != "") {
	_dasp_curve `lines', x(_perc) title("`title'") `sub' ytitle("`ytitle'") xtitle("Percentiles (p)") min(`min') max(`max') `ref' ///
		low(`low') upp(`upp') conf(`conf') level(`level') `=cond(`withp' & "`dif'" == "", "pop", "")' `=cond(`step', "stair", "")' sgra(`"`sgra'"') egra(`"`egra'"') opts(`options')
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
