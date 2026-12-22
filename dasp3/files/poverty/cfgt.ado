*! cfgt: the curves of the FGT indices, against the poverty line (DASP 3.10)
*! Conceived and programmed by Dr. Araar Abdelkrim, Universite Laval, Quebec, Canada (2006-2026)
*  The points are computed in one pass over the sorted incomes (_dasp_kern.mata); the graph is drawn by _dasp_curve.
capture program drop cfgt
program define cfgt, rclass
version 15
* the estimates of the user (e()) are put aside, and given back at the end: a curve does not clear them; with xval(), the curve writes its own
tempname _ue
_estimates hold `_ue', restore nullok
global dasp_hold "`_ue'"
syntax varlist(min=1) [, HSize(varname) HGroup(varname) ALpha(real 0) TYPE(string) PARTition(string) LRES(int 0) DEC(string) SRES(string) ///
	CONF(string) LEVEL(real 95) DCI(string) DIF(string) POP(string) MIN(string) MAX(string) DGRA(int 1) SGRA(string) EGRA(string) XVAL(string) *]
/* the observations with a missing value are left out, with a warning; the command then runs on the others */
qui _dasp_left `varlist' `hsize' `hgroup', count
if (r(N) > 0) {
	preserve
	_dasp_left `varlist' `hsize' `hgroup'
	cfgt `0'
	capture _estimates drop `_ue'
	return add
	exit
}
if ("`hgroup'" != "") _dasp_hgnum `hgroup'
if ("`type'" == "") local type nor
if ("`dif'" == "no") local dif ""
if ("`dci'" == "yes" & "`dif'" != "") {
	di as err "dif() is for the curves without confidence intervals; dicfgt gives the confidence intervals of a difference"
	exit 198
}
_dasp_cvchk, type(`type') types(nor not) dif(`dif') difs(c1) conf(`conf') dci(`dci') level(`level') partition(`partition') min(`min') max(`max')
local part = r(part)
* xval(): the curves at given values, with their standard errors, in a table (no graph)
local xv = ("`xval'" != "")
if (`xv' & (`lres' == 1 | `"`sres'`sgra'`egra'"' != "")) {
	di as err "xval() gives a table: lres(), sres(), sgra() and egra() are for the curves"
	exit 198
}
if (`xv') {
	capture numlist "`xval'", sort`=cond("`type'" == "nor", " range(>0)", "")'
	if (_rc) {
		di as err "xval() must be one or more poverty lines`=cond("`type'" == "nor", ", above 0", "")'"
		exit 198
	}
	local xval "`r(numlist)'"
	if ("`dif'" != "") {
		di as err "xval() gives the curves at given values; dicfgt gives a difference at a value, with its standard error"
		exit 198
	}
	local dci yes
}
if ("`conf'" == "") local conf ts
if (`alpha' < 0) {
	di as err "alpha() must be 0 or more"
	exit 198
}
tokenize `varlist'
local K : word count `varlist'
qui summarize `1'
if ("`min'" == "") local min = cond(r(min) < 0, r(min), 0)
* the names of the curves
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
	if ("`r(settings)'" == ", clear") svyset _n, vce(linearized)
	local w "`r(wvar)'"
	tempvar hs fw
	gen double `hs' = 1
	if ("`hsize'" != "") replace `hs' = `hsize'
	gen double `fw' = `hs'
	if ("`w'" != "") replace `fw' = `fw'*`w'
	* without max(): the highest of the 95th percentiles of the variables, so that the curves are not in a corner of the graph
	local nomax = ("`max'" == "")
	if (`nomax') {
		local max = .
		foreach v of local varlist {
			_pctile `v' [aw = `fw'], percentiles(95)
			local max = cond(`max' >= ., r(r1), max(`max', r(r1)))
		}
		if (`max' > 0 & `max' < .) local max = round(`max', 10^floor(log10(`max')))     // a round number: 271,290 gives 300,000
	}
	if (`max' <= `min') {
		noi di as err "max() must be greater than min()"
		exit 198
	}
	local nor = ("`type'" == "nor")
	local ys ""
	if ("`dci'" != "yes") {
		if (`withp') local ys _corypop
		forvalues k = 1/`K' {
			local ys `ys' _cory`k'
		}
		mata: _dk_cvfgt(tokens("`varlist'"), "`fw'", "`hgroup'", `min', `max', `alpha', `nor', `part', `withp')
		drop _all
		mata: _dk_tovars(tokens("_corx `ys'"))
	}
	else {
		_dasp_df
		local tt = invttail(r(N_units) - r(N_strata), (100 - `level')/100/cond("`conf'" == "ts", 2, 1))
		local npts = `part' + 1
		local atarg ""
		if (`xv') {
			tempname AT
			matrix `AT' = (`=subinstr("`xval'", " ", "\", .)')
			local npts : word count `xval'
			local atarg `", st_matrix("`AT'")"'
		}
		tempvar h y
		gen double `h' = `hs'
		gen double `y' = `1'
		local low ""
		local upp ""
		if (`withp') {
			tempname Mpop
			mata: _dk_svfgt("`y'", "`h'", "", "", `min', `max', `alpha', `nor', `tt', "`Mpop'", `npts'`atarg')
			local ys _corypop
			if ("`conf'" != "ub") local low _corylpop
			if ("`conf'" != "lb") local upp _coryupop
		}
		forvalues k = 1/`K' {
			if ("`hgroup'" != "") replace `h' = `hs'*(`hgroup' == `:word `k' of `gl'')
			else replace `y' = ``k''
			tempname M`k'
			mata: _dk_svfgt("`y'", "`h'", "", "", `min', `max', `alpha', `nor', `tt', "`M`k''", `npts'`atarg')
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
			noi _dasp_xvtab `ms', cmd(cfgt) names(`nms') values(`xval') xname(z) what(`=cond(`nor' | `alpha' == 0, "FGT", "Not normalised FGT")'(z, `=uchar(945)' = `alpha')) title(FGT curves) group(`hgroup') ///
				`=cond(`withp', "pop", "")' hsize(`hsize') level(`level') conf(`conf') dec(`dec') 
			return add
			exit
		}
		drop _all
		set obs `=`part' + 1'
		gen double _corx = real(string(`min' + (_n - 1)*((`max' - `min')/`part'), "%21.15g"))
		if (`withp') {
			mata: _dk_tosv("`Mpop'", "_z")
			rename _z2 _corypop
			if ("`conf'" != "ub") rename _z4 _corylpop
			if ("`conf'" != "lb") rename _z5 _coryupop
			drop _z*
		}
		forvalues k = 1/`K' {
			tempname Z
			mata: _dk_tosv("`M`k''", "_z")
			rename _z2 _cory`k'
			if ("`conf'" != "ub") rename _z4 _coryl`k'
			if ("`conf'" != "lb") rename _z5 _coryu`k'
			drop _z*
		}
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
	label variable _corx "Poverty line (z)"
	if (`withp') {
		label variable _corypop `"`=cond("`dif'" == "c1", "No difference", "Population")'"'
		capture label variable _corylpop "Population: lower bound"
		capture label variable _coryupop "Population: upper bound"
	}
	forvalues k = 1/`K' {
		label variable _cory`k' `"`n`k''"'
		if ("`dif'" == "c1") label variable _cory`k' `"`=cond(`k' == 1 & !`withp', "No difference", `"`=cond(`K' + `withp' > 2, `"`n`k''"', `"FGT_`n`k'' - FGT_`=cond(`withp', "Population", "`n1'")'"')'"')'"'
		capture label variable _coryl`k' `"`n`k'': lower bound"'
		capture label variable _coryu`k' `"`n`k'': upper bound"'
	}
}
local title "FGT curve`=cond(`K' + `withp' > 1, "s", "")' (α = `alpha')"
local ytitle "`=cond(`nor' | `alpha' == 0, "FGT", "Not normalised FGT")'(z, α = `alpha')"
local lines `ys'
local ref ""
local sub ""
if ("`dif'" == "c1") {
	if (`K' + `withp' > 2) local sub `"subtitle("each curve minus the one of `=cond(`withp', "the population", "`n1'")'")"'
	local title "Difference between FGT curves (α = `alpha')"
	local ytitle "Difference"
	gettoken ref lines : ys
	local ref "ref(`ref')"
}
if (`lres' == 1) _dasp_cvlist `lines', x(_corx) low(`low') upp(`upp') level(`level') dec(`dec')
if (`dgra' != 0 | `"`sgra'`egra'"' != "") {
	_dasp_curve `lines', x(_corx) title("`title'") `sub' ytitle("`ytitle'") xtitle("Poverty line (z)") min(`min') max(`max') `ref' ///
		low(`low') upp(`upp') conf(`conf') level(`level') `=cond(`withp' & "`dif'" == "", "pop", "")' `=cond(`alpha' == 0 & `part' == 0, "stair", "")' `=cond(`nomax', "xlab(#6)", "")' sgra(`"`sgra'"') egra(`"`egra'"') opts(`options')
}
return scalar points = _N
return scalar min = `min'
return scalar max = `max'
if (`"`sres'"' != "") {
	label data "cfgt: the points of the curves"
	qui save `"`sres'"', replace
}
end
