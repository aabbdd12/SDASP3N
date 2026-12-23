*! _dasp_dcv: the curves of a distribution: cdf, c_quantile, cdensity (DASP 3.10)
*! _dasp_dcv cmd varlist, options          The points are computed in _dasp_kern.mata (_dk_cvtool, _dk_svtool); the graph is drawn by _dasp_curve.
capture program drop _dasp_dcv
program define _dasp_dcv, rclass
version 15
gettoken cmd 0 : 0
syntax varlist(min=1 numeric) [, HSize(varname numeric) HGroup(varname) TYPE(string) DIF(string) POP(string) DCI(string) CONF(string) LEVEL(real 95) ///
	MIN(string) MAX(string) PARTition(string) BAND(real 0) ADAPT(string) FAST(string) BCOR(string) BORDER(int 1) POPB(int 1) XVAL(string) APPROX(string) ///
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
* approx(): between two values of the data, a straight line (1) or the definition of the quantile (0)
if (!inlist("`approx'", "", "0", "1")) {
	di as err "approx() must be 1 (between two values of the data, a straight line) or 0 (the definition of the quantile: the lowest value y with F(y) >= p)"
	exit 198
}
if ("`approx'" != "" & "`cmd'" != "c_quantile") {
	di as err "approx() is for c_quantile"
	exit 198
}
local step = ("`approx'" == "0")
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
* xval(): the curves at given values, in a table (no graph); with the standard errors, except for cdensity
local point = ("`xval'" != "")
if (`point' & (`lres' == 1 | `"`sres'`sgra'`egra'"' != "")) {
	di as err "xval() gives a table: lres(), sres(), sgra() and egra() are for the curves"
	exit 198
}
if (`point') {
	capture numlist "`xval'", sort`=cond("`cmd'" == "c_quantile", " range(>=0 <=1)", "")'
	if (_rc) {
		di as err "xval() must be one or more `=cond("`cmd'" == "c_quantile", "values of p, between 0 and 1", "numbers")'"
		exit 198
	}
	local xval "`r(numlist)'"
	if ("`dif'" != "") {
		di as err "xval() gives the curves at given values, not their differences"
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
* ------------------------------------------------------------------------------------------------ xval(): a table
if (`point') {
	tempname AT
	matrix `AT' = (`=subinstr("`xval'", " ", "\", .)')
	local nv : word count `xval'
	* the lowest value is the first point, as min() on the grid of the curve
	local min : word 1 of `xval'
	local ms ""
	local nms = cond(`withp', `""Population""', "")
	forvalues k = 1/`K' {
		local nms `"`nms' `"`n`k''"'"'
	}
	quietly {
		if ("`cmd'" == "cdensity") {
			mata: _dk_cvtool("density", tokens("`varlist'"), "`fw'", "`hgroup'", "`type'", `min', `max', 2, `band', "`bcor'", `border', `popb', "`H'", `adapt', `withp', st_matrix("`AT'"))
			forvalues k = 1/`=`K' + `withp'' {
				tempname M`k'
				mata: st_matrix("`M`k''", (_dk_C[., 1], _dk_C[., `k' + 1], J(rows(_dk_C), 3, .)))
				local ms `ms' `M`k''
			}
			mata: rmexternal("_dk_C")
			* the standard errors, with the bandwidths taken as given: the density is then a ratio of two totals
			_dasp_df
			local tt = invttail(r(N_units) - r(N_strata), (100 - `level')/100/cond("`conf'" == "ts", 2, 1))
			tempvar h f y x
			gen double `h' = `hs'
			gen double `f' = `fw'
			gen double `y' = `1'
			gen double `x' = `hs'
			if (`withp') mata: _dk_svden("`y'", "`h'", "`x'", "`f'", st_matrix("`H'")[1, 1], "`type'", "`bcor'", `border', `adapt', `tt', "`M1'")
			forvalues k = 1/`K' {
				if ("`hgroup'" != "") {
					replace `h' = `hs'*(`hgroup' == `:word `k' of `gl'')
					replace `f' = `fw'*(`hgroup' == `:word `k' of `gl'')
					if (`popb' != 2) replace `x' = `h'
				}
				else replace `y' = ``k''
				local j = `k' + `withp'
				mata: _dk_svden("`y'", "`h'", "`x'", "`f'", st_matrix("`H'")[1, `j'], "`type'", "`bcor'", `border', `adapt', `tt', "`M`j''")
			}
		}
		else {
			_dasp_df
			local tt = invttail(r(N_units) - r(N_strata), (100 - `level')/100/cond("`conf'" == "ts", 2, 1))
			tempvar h f y
			gen double `h' = `hs'
			gen double `f' = `fw'
			gen double `y' = `1'
			if (`withp') {
				tempname Mpop
				mata: _dk_svtool("`what'", "`y'", "`h'", "`f'", "`type'", `min', `max', `tt', "`Mpop'", `nv', st_matrix("`AT'"), `step')
				local ms `Mpop'
			}
			forvalues k = 1/`K' {
				if ("`hgroup'" != "") {
					replace `h' = `hs'*(`hgroup' == `:word `k' of `gl'')
					replace `f' = `fw'*(`hgroup' == `:word `k' of `gl'')
				}
				else replace `y' = ``k''
				tempname M`k'
				mata: _dk_svtool("`what'", "`y'", "`h'", "`f'", "`type'", `min', `max', `tt', "`M`k''", `nv', st_matrix("`AT'"), `step')
				local ms `ms' `M`k''
			}
		}
	}
	local xn = cond("`cmd'" == "c_quantile", "p", "y")
	local ew = cond("`cmd'" == "cdf", "F(y)", cond("`cmd'" == "c_quantile", "Q(p)`=cond("`type'" == "nor", " / mean", cond("`type'" == "abs", " - mean", ""))'", cond("`type'" == "dde", "df(y)/dy", "f(y)")))
	local et = cond("`cmd'" == "cdf", "cumulative distribution function", cond("`cmd'" == "c_quantile", "quantile curve", cond("`type'" == "dde", "derivative of the density", "density")))
	if ("`hgroup'" == "" & `K' == 1) local nms `"`"`1'"'"'
	_dasp_xvtab `ms', cmd(`cmd') names(`nms') values(`xval') xname(`xn') what(`ew') title(`et') group(`hgroup') `=cond(`withp', "pop", "")' hsize(`hsize') ///
		level(`level') conf(`conf') dec(`dec') `=cond("`cmd'" == "cdensity", "band(`H')", "")' `=cond("`cmd'" == "cdf", "share", "")' ///
		`=cond(`step', "notel(Quantile) notev(the lowest value y with F(y) >= p)", "")' `=cond(`adapt' > 0, "notel(Bandwidth) notev(adaptive, sensitivity `=string(`adapt')')", "")'
	return add
	if ("`cmd'" == "cdensity") return matrix band = `H'
	exit
}
* ------------------------------------------------------------------------------------------------ the curves
quietly {
	local ys = cond(`withp', "_corypop", "")
	forvalues k = 1/`K' {
		local ys `ys' _cory`k'
	}
	local low ""
	local upp ""
	if ("`dci'" != "yes") {
		mata: _dk_cvtool("`what'", tokens("`varlist'"), "`fw'", "`hgroup'", "`type'", `min', `max', `part', `band', "`bcor'", `border', `popb', "`H'", `adapt', `withp', J(0, 1, .), `step')
		drop _all
		mata: _dk_tovars(tokens("_corx `ys'"))
	}
	else if ("`cmd'" == "cdensity") {
		* the curves as without dci(), and the standard errors at their points, the bandwidths taken as given (as with xval())
		mata: _dk_cvtool("density", tokens("`varlist'"), "`fw'", "`hgroup'", "`type'", `min', `max', `part', `band', "`bcor'", `border', `popb', "`H'", `adapt', `withp')
		forvalues j = 1/`=`K' + `withp'' {
			tempname D`j'
			mata: st_matrix("`D`j''", (_dk_C[., 1], _dk_C[., `j' + 1], J(rows(_dk_C), 3, .)))
		}
		mata: rmexternal("_dk_C")
		_dasp_df
		local tt = invttail(r(N_units) - r(N_strata), (100 - `level')/100/cond("`conf'" == "ts", 2, 1))
		tempvar h f y x
		gen double `h' = `hs'
		gen double `f' = `fw'
		gen double `y' = `1'
		gen double `x' = `hs'
		if (`withp') mata: _dk_svden("`y'", "`h'", "`x'", "`f'", st_matrix("`H'")[1, 1], "`type'", "`bcor'", `border', `adapt', `tt', "`D1'")
		forvalues k = 1/`K' {
			if ("`hgroup'" != "") {
				replace `h' = `hs'*(`hgroup' == `:word `k' of `gl'')
				replace `f' = `fw'*(`hgroup' == `:word `k' of `gl'')
				if (`popb' != 2) replace `x' = `h'
			}
			else replace `y' = ``k''
			local j = `k' + `withp'
			mata: _dk_svden("`y'", "`h'", "`x'", "`f'", st_matrix("`H'")[1, `j'], "`type'", "`bcor'", `border', `adapt', `tt', "`D`j''")
		}
		drop _all
		set obs `=rowsof(`D1')'
		mata: _dk_keep("`D1'", st_matrix("`D1'")); _dk_tosv("`D1'", "_z")
		rename _z1 _corx
		drop _z*
		forvalues j = 1/`=`K' + `withp'' {
			local sfx = cond(`withp' & `j' == 1, "pop", "`=`j' - `withp''")
			mata: _dk_keep("`D`j''", st_matrix("`D`j''")); _dk_tosv("`D`j''", "_z")
			rename _z2 _cory`sfx'
			* a density is 0 or more
			if ("`type'" == "den") replace _z4 = max(0, _z4)
			if ("`conf'" != "ub") {
				rename _z4 _coryl`sfx'
				local low `low' _coryl`sfx'
			}
			if ("`conf'" != "lb") {
				rename _z5 _coryu`sfx'
				local upp `upp' _coryu`sfx'
			}
			drop _z*
		}
	}
	else {
		_dasp_df
		local tt = invttail(r(N_units) - r(N_strata), (100 - `level')/100/cond("`conf'" == "ts", 2, 1))
		tempvar h y f
		gen double `h' = `hs'
		gen double `f' = `fw'
		gen double `y' = `1'
		if (`withp') {
			tempname Mpop
			mata: _dk_svtool("`what'", "`y'", "`h'", "`f'", "`type'", `min', `max', `tt', "`Mpop'", `=`part' + 1', J(0, 1, .), `step')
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
			mata: _dk_svtool("`what'", "`y'", "`h'", "`f'", "`type'", `min', `max', `tt', "`M`k''", `=`part' + 1', J(0, 1, .), `step')
			if ("`conf'" != "ub") local low `low' _coryl`k'
			if ("`conf'" != "lb") local upp `upp' _coryu`k'
		}
		drop _all
		set obs `=`part' + 1'
		gen double _corx = real(string(`min' + (_n - 1)*((`max' - `min')/`part'), "%21.15g"))
		if (`withp') {
			mata: _dk_tosv("`Mpop'", "_z")
			rename _z2 _corypop
			if ("`cmd'" == "cdf") {
				replace _z4 = max(0, _z4)
				replace _z5 = min(1, _z5) if _z5 < .
			}
			if ("`conf'" != "ub") rename _z4 _corylpop
			if ("`conf'" != "lb") rename _z5 _coryupop
			drop _z*
		}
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
		* each curve minus the first one: the population, or the first group
		tempvar b
		gen double `b' = `=cond(`withp', "_corypop", "_cory1")'
		foreach v of local ys {
			replace `v' = `v' - `b'
		}
		drop `b'
	}
	if (`withp') {
		label variable _corypop `"`=cond("`dif'" == "c1", "No difference", "Population")'"'
		capture label variable _corylpop "Population: lower bound"
		capture label variable _coryupop "Population: upper bound"
	}
	forvalues k = 1/`K' {
		label variable _cory`k' `"`n`k''"'
		if ("`dif'" == "c1") label variable _cory`k' `"`=cond(`k' == 1 & !`withp', "No difference", `"`=cond(`K' + `withp' > 2, `"`n`k''"', `"`n`k'' - `=cond(`withp', "Population", "`n1'")'"')'"')'"'
		capture label variable _coryl`k' `"`n`k'': lower bound"'
		capture label variable _coryu`k' `"`n`k'': upper bound"'
	}
}
local t = cond("`cmd'" == "cdf", "Cumulative distribution function", cond("`cmd'" == "cdensity", cond("`type'" == "dde", "Derivative of the density", "Density curve"), ///
	cond("`type'" == "nor", "Normalised quantile curve", cond("`type'" == "abs", "Quantile curve, minus the mean", "Quantile curve"))))
if (`K' + `withp' > 1) {
	local t : subinstr local t "curve" "curves"
	local t : subinstr local t "function" "functions"
}
local lines `ys'
local ref ""
local sub ""
if ("`dif'" == "c1") {
	if (`K' + `withp' > 2) local sub `"subtitle("each curve minus the one of `=cond(`withp', "the population", "`n1'")'")"'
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
		local dec = min(14, max(4, cond(`m' > 0, 4 - floor(log10(`m')), 4)))
	}
	_dasp_cvlist `lines', x(_corx) low(`low') upp(`upp') level(`level') dec(`dec')
}
if (`dgra' != 0 | `"`sgra'`egra'"' != "") {
	local fr = cond("`cmd'" == "cdensity", "", "frame")
	local js = cond("`cmd'" == "cdf" & `part' == 0, "connect(J)", "")
	_dasp_curve `lines', x(_corx) title("`t'") `sub' ytitle("`yn'") xtitle("`xt'") min(`min') max(`max') `ref' ///
		low(`low') upp(`upp') conf(`conf') level(`level') `=cond(`withp' & "`dif'" == "", "pop", "")' `=cond(`step', "stair", "")' `fr' `=cond(`nomax' | ("`cmd'" == "c_quantile" & "`min'`max'" != "01"), "xlab(#6)", "")' sgra(`"`sgra'"') egra(`"`egra'"') opts(`js' `options')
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
