*! cnpe: the nonparametric regression of y on x, or its derivative (DASP 3.10)
*! Conceived and programmed by Dr. Araar Abdelkrim, Universite Laval, Quebec, Canada (2006-2026)
*  The estimates are computed in _dasp_kern.mata (_dk_cvnpe); the graph is drawn by _dasp_curve.
capture program drop cnpe
program define cnpe, rclass
version 15
* the estimates of the user (e()) are put aside, and given back at the end: a curve does not clear them; with xval(), the curve writes its own
tempname _ue
_estimates hold `_ue', restore nullok
global dasp_hold "`_ue'"
syntax varlist(min=1 numeric) [, XVAR(varname numeric) HWeight(string) HSize(varname numeric) HGroup(varname) BAND(string) ADAPT(string) FAST(string) SCATter(string) DOTSize(string) TYPE(string) APProach(string) ///
	MIN(string) MAX(string) RTYPE(string) XVAL(string) CONF(string) LEVEL(real 95) DCI(string) PARTition(string) POP(string) DIF(string) ///
	LRES(int 0) DEC(string) SRES(string) VGEN(string) DGRA(int 1) SGRA(string) EGRA(string) *]
* hweight() of earlier versions: the weight comes from svyset
if ("`hweight'" != "") {
	di as error "hweight() is not an option of DASP 3.10: the sampling weight comes from the survey design, "
	di as error "for example: svyset psu [pweight=weight], strata(strata)"
	exit 198
}
if ("`xvar'" == "") {
	di as err "xvar() is required: the variable X of the regression E[Y|X]"
	exit 198
}
foreach o in pop vgen {
	if (!inlist("``o''", "", "yes", "no")) {
		di as err "`o'(``o'') is not possible: write yes or no"
		exit 198
	}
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
if ("`type'" == "") local type npr
* the points of the households: yes (5,000 at most, chosen at random), all, or another number
if ("`scatter'" == "no") local scatter ""
if ("`scatter'" != "") {
	local nsc 5000
	if (!inlist("`scatter'", "yes", "all")) {
		capture confirm integer number `scatter'
		if (!_rc) capture assert `scatter' > 0
		if (_rc) {
			di as err "scatter() must be yes, all, or the highest number of points"
			exit 198
		}
		local nsc `scatter'
	}
	if ("`type'" != "npr" | ("`dif'" != "" & "`dif'" != "no")) {
		di as text "(scatter(): the points are those of Y and X; this graph is shown without them)"
		local scatter ""
	}
}
if ("`type'" == "ksd") local approach nw
if ("`approach'" == "") local approach lle
if ("`rtype'" == "") local rtype lvl
if ("`dif'" == "no") local dif ""
if (!inlist("`approach'", "lle", "nw")) {
	di as err "approach(`approach') is not possible: write lle (local linear) or nw (Nadaraya-Watson)"
	exit 198
}
if (!inlist("`rtype'", "lvl", "prc")) {
	di as err "rtype(`rtype') is not possible: write lvl (the values of X) or prc (its percentiles)"
	exit 198
}
local bandg 0
if ("`band'" == "group") {
	local bandg 1
	local band 0
}
if ("`band'" == "") local band 0
capture confirm number `band'
if (!_rc) capture assert `band' >= 0
if (_rc) {
	di as err "band() must be a number greater than 0, or group: one bandwidth for each group"
	exit 198
}
* xval(): the curves at given values, in a table (no graph)
local point = ("`xval'" != "")
if (`point' & (`lres' == 1 | `"`sres'`sgra'`egra'"' != "" | "`vgen'" == "yes" | "`scatter'" != "")) {
	di as err "xval() gives a table: lres(), sres(), sgra(), egra(), vgen() and scatter() are for the curves"
	exit 198
}
if (`point') {
	capture numlist "`xval'", sort`=cond("`rtype'" == "prc", " range(>=0 <=1)", "")'
	if (_rc) {
		di as err "xval() must be one or more `=cond("`rtype'" == "prc", "percentiles, between 0 and 1, with rtype(prc)", "numbers")'"
		exit 198
	}
	local xval "`r(numlist)'"
	if ("`dif'" != "") {
		di as err "xval() gives the curves at given values, not their differences"
		exit 198
	}
}
_dasp_cvchk, type(`type') types(npr dnp ksd) dif(`dif') difs(c1) conf(`conf') dci(`dci') level(`level') partition(`partition') min(`min') max(`max') ///
	low(`=cond("`rtype'" == "prc", "0", "")') upp(`=cond("`rtype'" == "prc", "1", "")')
local part = r(part)
if ("`conf'" == "") local conf ts
if (`point' & "`type'" != "ksd") local dci yes
if ("`dci'" == "yes" & "`type'" == "ksd") {
	di as text "(dci(yes): the confidence intervals are those of E[Y|X] and of its derivative; the standard deviation is shown without them)"
	local dci no
}
if ("`dci'" == "yes" & "`dif'" != "") {
	di as err "dif() is for the curves without confidence intervals"
	exit 198
}
tokenize `varlist'
local y1 `1'
local K : word count `varlist'
/* vgen(yes): the predicted value of each observation, in new variables; then the observations with a missing value are left out, with a warning */
if ("`vgen'" == "yes") {
	_dasp_kern
	mata: _dk_setfast(`=cond("`fast'" == "", ".", "`fast'")')
	tempvar fw
	qui gen double `fw' = 1
	if ("`hsize'" != "") qui replace `fw' = `hsize'
	qui svyset
	if ("`r(wvar)'" != "") qui replace `fw' = `fw'*`r(wvar)'
	local st = cond("`type'" == "dnp", "_nped", cond("`type'" == "ksd", "_npsd", "_npe"))
	local gl 0
	if ("`hgroup'" != "") {
		_dasp_hgnum `hgroup'
		qui levelsof `hgroup', local(gl)
	}
	tempvar wg
	qui gen double `wg' = `fw'
	foreach v of local varlist {
		foreach g of local gl {
			local nv `st'_`v'
			if ("`hgroup'" != "") {
				local nv `st'_`v'_`=subinstr("`g'", "-", "m", .)'
				qui replace `wg' = cond(`hgroup' == `g', `fw', .)
			}
			capture confirm name `nv'
			if (_rc) {
				di as err "vgen(yes): `nv' is not a possible name for the new variable; rename `v'"
				exit 198
			}
			capture drop `nv'
			qui gen double `nv' = .
			local rr = cond("`type'" == "dnp", "1.00927, -1/7", ".9, -1/5")
			if (`band' != 0) local bw `band'
			else mata: st_local("bw", strofreal(_dk_silvar("`xvar'", "`v'", "`=cond(`bandg', "`wg'", "`fw'")'", `rr'), "%21.0g"))
			mata: _dk_npgen("`v'", "`xvar'", "`wg'", `bw', "`approach'", "`type'", "`nv'", `adapt')
			local l = cond("`type'" == "dnp", "dE[`v'|`xvar']/d`xvar'", cond("`type'" == "ksd", "SD[`v'|`xvar']", "E[`v'|`xvar']"))
			if ("`hgroup'" != "") {
				local lg : label (`hgroup') `g'
				local l `"`l', `lg'"'
			}
			label variable `nv' `"`l'"'
			local news `news' `nv'
		}
		if ("`hgroup'" != "") continue, break
	}
	local s = cond(`: word count `news'' > 1, "s", "")
	di as text "(new variable`s': `news')"
}
if (`dgra' == 0 & "`vgen'" == "yes" & `lres' != 1 & `"`sres'`sgra'`egra'"' == "" & !`point') exit
preserve
qui _dasp_left `varlist' `hsize' `xvar' `hweight' `hgroup', count
if (r(N) > 0) _dasp_left `varlist' `hsize' `xvar' `hweight' `hgroup'
if ("`hgroup'" != "") _dasp_hgnum `hgroup'
local grp = ("`hgroup'" != "")
local withp = (`grp' & "`pop'" == "yes")
if (`grp') {
	if (`K' > 1) di as text "With hgroup(), only the first variable is used: `1'"
	local varlist `1'
	qui levelsof `hgroup', local(gl)
	local K = `: word count `gl'' + `withp'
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
	if (`grp') {
		if (`withp' & `k' == 1) local n`k' Population
		else {
			local g : word `=`k' - `withp'' of `gl'
			local n`k' : label (`hgroup') `g'
			if (`"`n`k''"' == "`g'") local n`k' "Group: `g'"
		}
	}
}
_dasp_kern
mata: _dk_setfast(`=cond("`fast'" == "", ".", "`fast'")')
local ci = ("`dci'" == "yes")
quietly {
	svyset
	if ("`r(settings)'" == ", clear") svyset _n, vce(linearized)
	local w "`r(wvar)'"
	_dasp_df
	local tt = invttail(r(N_units) - r(N_strata), (100 - `level')/100/cond("`conf'" == "ts", 2, 1))
	tempvar fw
	gen double `fw' = 1
	if ("`hsize'" != "") replace `fw' = `hsize'
	* the sampling weight is brought to a mean of one (it matters for the standard errors)
	if ("`w'" != "") {
		summarize `w'
		replace `fw' = `fw'*`w'/r(mean)
	}
	if ("`rtype'" == "prc") {
		if ("`min'" == "") local min 0
		if ("`max'" == "") local max 1
	}
	summarize `xvar'
	if ("`min'" == "") local min = cond(r(min) < 0, r(min), 0)
	local nomax = ("`max'" == "")
	if (`nomax') {
		_pctile `xvar' [aw = `fw'], percentiles(95)
		local max = r(r1)
		if (`max' > 0 & `max' < .) local max = round(`max', 10^floor(log10(`max')))
	}
	if (`max' <= `min' & !`point') {
		noi di as err "max() must be greater than min()"
		exit 198
	}
}
tempname H
local x1 : word 1 of `xval'
if (`point') {
	tempname AT
	matrix `AT' = (`=subinstr("`xval'", " ", "\", .)')
}
mata: _dk_cvnpe(tokens("`varlist'"), "`xvar'", "`fw'", "`hgroup'", `withp', "`rtype'", "`approach'", "`type'", `=cond(`point', "`x1'", "`min'")', ///
	`=cond(`point', "`x1'", "`max'")', `=cond(`point', -1, `part')', `band', `bandg', `ci', "`H'", `adapt'`=cond(`point', `", st_matrix("`AT'")"', "")')
local yy = cond(`K' == 1 | `grp', "`y1'", "Y")
local en = cond("`type'" == "dnp", "dE[`yy'|`xvar']/d`xvar'", cond("`type'" == "ksd", "SD[`yy'|`xvar']", "E[`yy'|`xvar']"))
local ap = cond("`type'" == "ksd", "kernel", cond("`approach'" == "nw", "Nadaraya-Watson", "local linear"))
* ------------------------------------------------------------------------------------------------ xval(): a table
if (`point') {
	local nv : word count `xval'
	local ms ""
	local nms ""
	forvalues k = 1/`K' {
		tempname M`k'
		if (`ci') mata: st_matrix("`M`k''", (_dk_C[., 1], _dk_C[., `k' + 1], _dk_E[., `k'], _dk_C[., `k' + 1] - `tt' :* _dk_E[., `k'], _dk_C[., `k' + 1] + `tt' :* _dk_E[., `k']))
		else mata: st_matrix("`M`k''", (_dk_C[., 1], _dk_C[., `k' + 1], J(rows(_dk_C), 3, .)))
		local ms `ms' `M`k''
		local nms `"`nms' `"`n`k''"'"'
	}
	if (`ci') mata: rmexternal("_dk_E")
	mata: rmexternal("_dk_C")
	if ("`dec'" == "" & "`type'" == "dnp") local dec 6
	local note "`ap'"
	if (`adapt' > 0) local note "`note'; adaptive bandwidth, sensitivity `=string(`adapt')'"
	_dasp_xvtab `ms', cmd(cnpe) names(`nms') values(`xval') xname(`=cond("`rtype'" == "prc", "p", "`xvar'")') what(`en') group(`hgroup') `=cond(`withp', "pop", "")' ///
		hsize(`hsize') level(`level') conf(`conf') dec(`dec') band(`H') `=cond(`ci', "", "nose")' notel(Approach) notev(`note')
	return add
	return matrix band = `H'
	exit
}
* ------------------------------------------------------------------------------------------------ the curves
if ("`scatter'" != "" & (`dgra' != 0 | `"`sgra'`egra'"' != "")) {
	tempname sc
	mata: _dk_scat(tokens("`varlist'"), "`xvar'", "`fw'", "`hgroup'", `withp', "`rtype'", `min', `max', `=cond("`scatter'" == "all", c(maxlong), `nsc')', `=("`scatter'" == "all")', "`sc'")
}
else local scatter ""
quietly {
	local ys ""
	local se ""
	forvalues k = 1/`K' {
		local ys `ys' _cory`k'
		local se `se' _se`k'
	}
	if (`ci') mata: _dk_C = _dk_C, _dk_E; rmexternal("_dk_E")
	drop _all
	mata: _dk_tovars(tokens("_corx `ys' `=cond(`ci', "`se'", "")'"))
	local low ""
	local upp ""
	forvalues k = 1/`K' {
		if (`ci') {
			if ("`conf'" != "ub") {
				gen double _coryl`k' = _cory`k' - `tt'*_se`k'
				local low `low' _coryl`k'
			}
			if ("`conf'" != "lb") {
				gen double _coryu`k' = _cory`k' + `tt'*_se`k'
				local upp `upp' _coryu`k'
			}
			drop _se`k'
		}
	}
	local xt = cond("`rtype'" == "prc", "Percentiles of `xvar' (p)", "`xvar'")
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
local t = cond("`type'" == "dnp", "Derivative of the nonparametric regression", cond("`type'" == "ksd", "Conditional standard deviation", "Nonparametric regression"))
local lines `ys'
local ref ""
local sub ""
if ("`dif'" == "c1") {
	if (`K' > 2) local sub `"subtitle("each curve minus the one of `n1'")"'
	local t "Difference between nonparametric regressions"
	local en "Difference"
	gettoken ref lines : ys
	local ref "ref(`ref')"
}
if (`lres' == 1) _dasp_cvlist `lines', x(_corx) low(`low') upp(`upp') level(`level') dec(`dec')
if (`dgra' != 0 | `"`sgra'`egra'"' != "") {
	local sca ""
	if ("`scatter'" != "") {
		* the points, in new observations under those of the curves: _scg (the curve), _scx, _scy
		local n0 = _N
		mata: _dk_tovars2(("_scg", "_scx", "_scy"))
		local sca "scat(_scg _scx _scy) dots(`dotsize')"
		local no ""
		if (`sc'_n < `sc'_N) local no "`=strtrim(string(`sc'_n, "%12.0fc"))' of the `=strtrim(string(`sc'_N, "%12.0fc"))' observations, chosen at random."
		if (`sc'_c < .) local no "`no' The highest 1% of Y is not shown."
		if ("`no'" != "") local no `""Points: `=strtrim("`no'")'""'
		if (`sc'_d > 0) local no `"`no' "The points are moved a little up or down, so that they do not hide each other.""'
		if (`"`no'"' != "" & !strpos(`" `options'"', " note(")) local sca `"`sca' snote(`no')"'
	}
	_dasp_curve `lines', x(_corx) title("`t'") `sub' ytitle("`en'") xtitle("`xt'") min(`min') max(`max') `ref' ///
		low(`low') upp(`upp') conf(`conf') level(`level') `=cond(`withp' & "`dif'" == "", "pop", "")' `=cond(`nomax' | ("`rtype'" == "prc" & "`min'`max'" != "01"), "xlab(#6)", "")' sgra(`"`sgra'"') egra(`"`egra'"') opts(`options') `sca'
	if ("`scatter'" != "") {
		qui keep in 1/`n0'
		drop _scg _scx _scy
	}
}
return scalar points = _N
return scalar min = `min'
return scalar max = `max'
return matrix band = `H'
if (`"`sres'"' != "") {
	label data "cnpe: the points of the curves"
	qui save `"`sres'"', replace
}
end
