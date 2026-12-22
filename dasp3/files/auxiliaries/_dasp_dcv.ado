*! _dasp_dcv: the curves of a distribution: cdf, c_quantile, cdensity (DASP 3.10)
*! _dasp_dcv cmd varlist, options          The points are computed in _dasp_kern.mata (_dk_cvtool, _dk_svtool); the graph is drawn by _dasp_curve.
capture program drop _dasp_dcv
program define _dasp_dcv, rclass
version 15
gettoken cmd 0 : 0
syntax varlist(min=1 numeric) [, HSize(varname numeric) HGroup(varname) TYPE(string) DIF(string) DCI(string) CONF(string) LEVEL(real 95) ///
	MIN(string) MAX(string) PARTition(string) BAND(real 0) ADAPT(string) FAST(string) BCOR(string) BORDER(int 1) POPB(int 1) XVAL(string) ///
	LRES(int 0) DEC(string) SRES(string) DGRA(int 1) SGRA(string) EGRA(string) *]
/* the observations with a missing value are left out, with a warning; the command then runs on the others */
qui _dasp_left `varlist' `hsize' `hgroup', count
if (r(N) > 0) {
	preserve
	_dasp_left `varlist' `hsize' `hgroup'
	_dasp_dcv `cmd' `0'
	return add
	exit
}
if ("`hgroup'" != "") _dasp_hgnum `hgroup'
if ("`dif'" == "no") local dif ""
if ("`cmd'" == "c_quantile" & inlist("`type'", "not", "no")) local type lev
local types = cond("`cmd'" == "cdf", "", cond("`cmd'" == "cdensity", "den dde", "lev nor abs"))
if ("`type'" == "") local type = word("`types'", 1)
local low ""
local upp ""
if ("`cmd'" == "c_quantile") {
	if ("`min'" == "") local min 0
	if ("`max'" == "") local max 1
	local low 0
	local upp 1
}
_dasp_cvchk, type(`type') types(`types') dif(`dif') difs(c1) conf(`conf') dci(`dci') level(`level') partition(`partition') min(`min') max(`max') low(`low') upp(`upp')
local part = r(part)
if ("`conf'" == "") local conf ts
if ("`dci'" == "yes" & "`dif'" != "") {
	di as err "dif() is for the curves without confidence intervals"
	exit 198
}
if ("`cmd'" != "cdensity") local adapt 0
if ("`cmd'" == "cdensity") {
	if ("`bcor'" == "") local bcor no
	if (!inlist("`bcor'", "no", "renor", "reflec")) {
		di as err "bcor(`bcor') is not possible: write renor (renormalisation) or reflec (reflection)"
		exit 198
	}
	if (!inlist(`border', 1, 2, 3)) {
		di as err "border() must be 1, 2 or 3"
		exit 198
	}
	if (!inlist(`popb', 1, 2)) {
		di as err "popb() must be 1 (the population of the group) or 2 (the whole population)"
		exit 198
	}
	if (!inlist("`fast'", "", "0", "1")) {
		di as err "fast() must be 1 (the fast way) or 0 (pair by pair); the results are the same"
		exit 198
	}
	* the adaptive bandwidth: yes (the sensitivity 0.5), or a sensitivity between 0 and 1
	if (inlist("`adapt'", "", "no")) local adapt 0
	if ("`adapt'" == "yes") local adapt 0.5
	capture confirm number `adapt'
	if (!_rc) capture assert inrange(`adapt', 0, 1)
	if (_rc) {
		di as err "adapt() must be yes, or the sensitivity: a number between 0 (one bandwidth) and 1"
		exit 198
	}
	if (`adapt' > 0 & "`bcor'" == "renor") {
		di as err "with adapt(), the correction at the bounds is the reflection: bcor(reflec)"
		exit 198
	}
	if (`band' < 0) {
		di as err "band() must be greater than 0"
		exit 198
	}
}
local point = ("`xval'" != "" & "`max'" == "")
if (`point') {
	capture confirm number `xval'
	if (_rc) {
		di as err "xval() must be a number"
		exit 198
	}
}
* the names of the curves
tokenize `varlist'
local K : word count `varlist'
if ("`hgroup'" != "") {
	if (`K' > 1) di as text "With hgroup(), only the first variable is used: `1'"
	local varlist `1'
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
forvalues k = 1/`K' {
	local n`k' "``k''"
	if ("`hgroup'" != "") {
		local g : word `k' of `gl'
		local n`k' : label (`hgroup') `g'
		if (`"`n`k''"' == "`g'") local n`k' "Group: `g'"
	}
}
_dasp_kern
mata: _dk_setfast(`=cond("`fast'" == "", ".", "`fast'")')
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
	* without min() and max(): from 0 to the highest of the 95th percentiles of the variables, a round number
	summarize `1'
	if ("`min'" == "") local min = cond(r(min) < 0, r(min), 0)
	local nomax = ("`max'" == "")
	if (`nomax') {
		local max = .
		foreach v of local varlist {
			_pctile `v' [aw = `fw'], percentiles(95)
			local max = cond(`max' >= ., r(r1), max(`max', r(r1)))
		}
		if (`max' > 0 & `max' < .) local max = round(`max', 10^floor(log10(`max')))
	}
	if (`max' <= `min' & !`point') {
		noi di as err "max() must be greater than min()"
		exit 198
	}
}
tempname H
local what = cond("`cmd'" == "c_quantile", "quantile", cond("`cmd'" == "cdf", "cdf", "density"))
* ------------------------------------------------------------------------------------------------ the density at one value: a table
if (`point' & "`cmd'" == "cdensity") {
	mata: _dk_cvtool("density", tokens("`varlist'"), "`fw'", "`hgroup'", "`type'", `xval', `xval' + 1, 2, `band', "`bcor'", `border', `popb', "`H'", `adapt')
	tempname D
	mata: st_matrix("`D'", _dk_C[|1, 2 \ 1, .|]'); rmexternal("_dk_C")
	di _n as text in white "{col 5}Estimate         :  `=cond("`type'" == "dde", "derivative of the density", "density")' at `xval'"
	if ("`hsize'" != "") di as text "{col 5}Household size   :  `hsize'"
	if ("`w'" != "") di as text "{col 5}Sampling weight  :  `w'"
	if ("`hgroup'" != "") di as text "{col 5}Variable         :  `1'"
	if (`adapt' > 0) di as text "{col 5}Bandwidth        :  adaptive, sensitivity `=string(`adapt')'"
	mata: st_local("m", strofreal(max(abs(st_matrix("`D'")))))
	if ("`dec'" == "") local dec = min(12, max(4, cond(`m' > 0, 4 - floor(log10(`m')), 4)))
	_dasp_tab new, col(3) group(`hgroup')
	_dasp_tab numfmt . %20.`dec'f %12.4gc
	_dasp_tab titles "`=cond("`hgroup'" != "", "Group", "Variable")'" "Estimate" "Bandwidth"
	forvalues k = 1/`K' {
		_dasp_tab row `"`n`k''"' `D'[`k',1] `H'[1,`k']
	}
	_dasp_tab sep, bot
	return matrix est = `D'
	return matrix band = `H'
	return scalar xval = `xval'
	exit
}
* ------------------------------------------------------------------------------------------------ the curves
quietly {
	local ys ""
	forvalues k = 1/`K' {
		local ys `ys' _cory`k'
	}
	local low ""
	local upp ""
	if ("`dci'" == "yes" & "`cmd'" == "cdensity") {
		noi di as text "(dci(yes) is not for cdensity: the curves are drawn without confidence intervals)"
		local dci no
	}
	if ("`dci'" != "yes") {
		mata: _dk_cvtool("`what'", tokens("`varlist'"), "`fw'", "`hgroup'", "`type'", `min', `max', `part', `band', "`bcor'", `border', `popb', "`H'", `adapt')
		drop _all
		mata: _dk_tovars(tokens("_corx `ys'"))
	}
	else {
		_dasp_df
		local tt = invttail(r(N_units) - r(N_strata), (100 - `level')/100/cond("`conf'" == "ts", 2, 1))
		tempvar h y f
		gen double `h' = `hs'
		gen double `f' = `fw'
		gen double `y' = `1'
		forvalues k = 1/`K' {
			if ("`hgroup'" != "") {
				replace `h' = `hs'*(`hgroup' == `:word `k' of `gl'')
				replace `f' = `fw'*(`hgroup' == `:word `k' of `gl'')
			}
			else replace `y' = ``k''
			tempname M`k'
			mata: _dk_svtool("`what'", "`y'", "`h'", "`f'", "`type'", `min', `max', `tt', "`M`k''", `=`part' + 1')
			if ("`conf'" != "ub") local low `low' _coryl`k'
			if ("`conf'" != "lb") local upp `upp' _coryu`k'
		}
		drop _all
		set obs `=`part' + 1'
		gen double _corx = `min' + (_n - 1)*((`max' - `min')/`part')
		forvalues k = 1/`K' {
			mata: _dk_tosv("`M`k''", "_z")
			rename _z2 _cory`k'
			if ("`cmd'" == "cdf") {
				* a share is between 0 and 1
				replace _z4 = max(0, _z4)
				replace _z5 = min(1, _z5) if _z5 < .
			}
			if ("`conf'" != "ub") rename _z4 _coryl`k'
			if ("`conf'" != "lb") rename _z5 _coryu`k'
			drop _z*
		}
	}
	local xt = cond("`cmd'" == "c_quantile", "Percentiles (p)", cond(`K' == 1 | "`hgroup'" != "", "`1'", "y"))
	local yn = cond("`cmd'" == "cdf", "F(y)", cond("`cmd'" == "c_quantile", "Q(p)`=cond("`type'" == "nor", " / mean", cond("`type'" == "abs", " - mean", ""))'", cond("`type'" == "dde", "df(y)/dy", "f(y)")))
	label variable _corx "`xt'"
	if ("`dif'" == "c1") {
		forvalues k = `K'(-1)1 {
			replace _cory`k' = _cory`k' - _cory1
		}
	}
	forvalues k = 1/`K' {
		label variable _cory`k' `"`n`k''"'
		if ("`dif'" == "c1") label variable _cory`k' `"`=cond(`k' == 1, "No difference", `"`=cond(`K' > 2, `"`n`k''"', `"`n`k'' - `n1'"')'"')'"'
		capture label variable _coryl`k' `"`n`k'': lower bound"'
		capture label variable _coryu`k' `"`n`k'': upper bound"'
	}
}
local t = cond("`cmd'" == "cdf", "Cumulative distribution function", cond("`cmd'" == "cdensity", cond("`type'" == "dde", "Derivative of the density", "Density curve"), ///
	cond("`type'" == "nor", "Normalised quantile curve", cond("`type'" == "abs", "Quantile curve, minus the mean", "Quantile curve"))))
if (`K' > 1) {
	local t : subinstr local t "curve" "curves"
	local t : subinstr local t "function" "functions"
}
local lines `ys'
local ref ""
local sub ""
if ("`dif'" == "c1") {
	if (`K' > 2) local sub `"subtitle("each curve minus the one of `n1'")"'
	local t = "Difference between " + cond("`cmd'" == "cdf", "cumulative distribution functions", cond("`cmd'" == "cdensity", "density curves", "quantile curves"))
	local yn "Difference"
	gettoken ref lines : ys
	local ref "ref(`ref')"
}
if (`lres' == 1) {
	if ("`dec'" == "" & "`cmd'" == "cdensity") {
		local m 0
		foreach v of local lines {
			qui summarize `v'
			local m = max(`m', abs(r(max)), abs(r(min)))
		}
		local dec = min(12, max(4, cond(`m' > 0, 4 - floor(log10(`m')), 4)))
	}
	_dasp_cvlist `lines', x(_corx) low(`low') upp(`upp') level(`level') dec(`dec')
}
if (`dgra' != 0 | `"`sgra'`egra'"' != "") {
	local fr = cond("`cmd'" == "cdensity", "", "frame")
	local js = cond("`cmd'" == "cdf" & `part' == 0, "connect(J)", "")
	_dasp_curve `lines', x(_corx) title("`t'") `sub' ytitle("`yn'") xtitle("`xt'") min(`min') max(`max') `ref' ///
		low(`low') upp(`upp') conf(`conf') level(`level') `fr' `=cond(`nomax' | ("`cmd'" == "c_quantile" & "`min'`max'" != "01"), "xlab(#6)", "")' sgra(`"`sgra'"') egra(`"`egra'"') opts(`js' `options')
}
return scalar points = _N
return scalar min = `min'
return scalar max = `max'
if ("`cmd'" == "cdensity") return matrix band = `H'
if (`"`sres'"' != "") {
	label data "`cmd': the points of the curves"
	if ("`cmd'" == "c_quantile") rename _corx _perc
	qui save `"`sres'"', replace
}
end
