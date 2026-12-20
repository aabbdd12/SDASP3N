*! clorenz: the Lorenz and concentration curves (DASP 3.10)
*! Conceived and programmed by Dr. Araar Abdelkrim, Universite Laval, Quebec, Canada (2006-2026)
*  The points are computed in one pass over the ranked observations (_dasp_kern.mata); the graph is drawn by _dasp_curve.
capture program drop clorenz
program define clorenz, rclass
version 15
syntax varlist(min=1) [, ETHIC(string) HWeight(varname) HSize(varname) HGroup(varname) RANK(varname) MIN(real 0) MAX(real 1) TYPE(string) ///
	DIF(string) PARTition(string) LRES(int 0) DEC(string) SRES(string) DGRA(int 1) SGRA(string) EGRA(string) POP(string) CONF(string) LEVEL(real 95) DCI(string) *]
/* the observations with a missing value are left out, with a warning; the command then runs on the others */
qui _dasp_left `varlist' `hsize' `hweight' `rank' `hgroup', count
if (r(N) > 0) {
	preserve
	_dasp_left `varlist' `hsize' `hweight' `rank' `hgroup'
	clorenz `0'
	return add
	exit
}
_dasp_ethic "`ethic'" `0'
if ("`hgroup'" != "") _dasp_hgnum `hgroup'
if (inlist("`type'", "", "no", "yes")) local type nor
if ("`dif'" == "no") local dif ""
if ("`dci'" == "yes" & "`dif'" != "") {
	di as err "dif() is for the curves without confidence intervals; diclorenz gives the confidence intervals of a difference"
	exit 198
}
_dasp_cvchk, type(`type') types(nor gen abs) dif(`dif') difs(ds c1) conf(`conf') dci(`dci') level(`level') partition(`partition') min(`min') max(`max') low(0) upp(1)
local part = r(part)
if ("`conf'" == "") local conf ts
if ("`dif'" == "ds" & "`type'" != "nor") {
	di as err "dif(ds), the deficit share p - L(p), needs the normalised curve: type(nor)"
	exit 198
}
tokenize `varlist'
local K : word count `varlist'
* the curves by group come with the one of the population, unless pop(no); with the confidence intervals, the groups only
local withp = ("`hgroup'" != "" & "`dci'" != "yes" & ("`pop'" != "no" | "`dif'" == "c1"))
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
* a curve is a Lorenz curve if its variable ranks the observations, a concentration curve otherwise
local pre = cond("`type'" == "gen", "G", cond("`type'" == "abs", "A", ""))
local nl 0
local nc 0
forvalues k = 1/`K' {
	local v = cond("`hgroup'" != "", "`1'", "``k''")
	local c`k' = cond("`rank'" == "" | "`rank'" == "`v'", "L", "C")
	if ("`c`k''" == "L") local ++nl
	else local ++nc
	local n`k' "``k''"
	if ("`hgroup'" != "") {
		local g : word `k' of `gl'
		local n`k' : label (`hgroup') `g'
		if (`"`n`k''"' == "`g'") local n`k' "Group: `g'"
	}
}
local s = cond(`K' + `withp' > 1, "s", "")
local what = cond(`nl' & `nc', "Lorenz and concentration", cond(`nl' > 0, "Lorenz", "Concentration"))
local kind = cond("`type'" == "gen", "Generalised ", cond("`type'" == "abs", "Absolute ", ""))
local whatl = cond(`nl' > 0, "`what'", "concentration")          // the same in the middle of a title
if ("`kind'" != "") local what "`whatl'"
local title "`kind'`what' curve`s'"
local ytitle = cond(`nl' & `nc', "`pre'L(p) and `pre'C(p)", cond(`nl' > 0, "`pre'L(p)", "`pre'C(p)"))
if ("`dif'" == "ds") {
	local title "Deficit share curve`s'"
	local ytitle = cond(`nl' & `nc', "p - L(p) and p - C(p)", cond(`nl' > 0, "p - L(p)", "p - C(p)"))
}
if ("`dif'" == "c1") {
	local title "Difference between `=strlower("`kind'")'`whatl' curves"
	local ytitle "Difference"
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
	local ys ""
	local low ""
	local upp ""
	if ("`dci'" != "yes") {
		if (`withp') local ys _corypop
		forvalues k = 1/`K' {
			local ys `ys' _cory`k'
		}
		mata: _dk_cvlor(tokens("`varlist'"), "`rank'", "`fw'", "`hgroup'", `withp', "`type'", `min', `max', `part')
		drop _all
		mata: _dk_tovars(tokens("_corx `ys'"))
	}
	else {
		_dasp_df
		local tt = invttail(r(N_units) - r(N_strata), (100 - `level')/100/cond("`conf'" == "ts", 2, 1))
		tempvar h f y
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
			mata: _dk_svlor("`y'", "`h'", "`f'", "`rank'", "", "", "", "", `min', `max', "`type'", `tt', "`M`k''", `=`part' + 1')
			local ys `ys' _cory`k'
			if ("`conf'" != "ub") local low `low' _coryl`k'
			if ("`conf'" != "lb") local upp `upp' _coryu`k'
		}
		drop _all
		set obs `=`part' + 1'
		gen double _corx = `min' + (_n - 1)*((`max' - `min')/`part')
		forvalues k = 1/`K' {
			tempname Z
			matrix `Z' = `M`k''
			svmat double `Z', names(_z)
			rename _z2 _cory`k'
			if ("`conf'" != "ub") rename _z4 _coryl`k'
			if ("`conf'" != "lb") rename _z5 _coryu`k'
			drop _z*
		}
	}
	if ("`dif'" == "c1") {
		tempvar b
		gen double `b' = `=cond(`withp', "_corypop", "_cory1")'
		foreach v of local ys {
			replace `v' = `v' - `b'
		}
		drop `b'
	}
	if ("`dif'" == "ds") {
		foreach v of local ys {
			replace `v' = _corx - `v'
		}
	}
	label variable _corx "Percentiles (p)"
	capture label variable _corypop "Population"
	forvalues k = 1/`K' {
		local t `"`n`k''"'
		if (`nl' & `nc') local t "`=cond("`dif'" == "ds", "p - ", "")'`pre'`c`k''(p): `t'"
		if ("`dif'" == "c1" & `K' + `withp' == 2) local t `"`pre'`c`k''_`n`k'' - `pre'`c1'_`=cond(`withp', "Population", "`n1'")'"'
		if ("`dif'" == "c1" & !`withp' & `k' == 1) local t "No difference"
		label variable _cory`k' `"`t'"'
		capture label variable _coryl`k' `"`t': lower bound"'
		capture label variable _coryu`k' `"`t': upper bound"'
	}
	if ("`dif'" == "c1" & `withp') label variable _corypop "No difference"
}
* the line of reference: the line of equality of a normalised curve; the line 0 of a difference with the first curve or with the population
local lines `ys'
local ref ""
local sub ""
local isp = cond(`withp', "pop", "")
if ("`dif'" == "" & "`type'" == "nor") {
	qui gen double _diag = _corx
	label variable _diag "45° line"
	local ref "ref(_diag)"
}
if ("`dif'" == "c1") {
	gettoken ref lines : ys
	local ref "ref(`ref')"
	local isp ""
	if (`K' + `withp' > 2) local sub `"subtitle("each curve minus the one of `=cond(`withp', "the population", "`n1'")'")"'
}
if (`lres' == 1) _dasp_cvlist `lines', x(_corx) low(`low') upp(`upp') level(`level') dec(`dec')
if (`dgra' != 0 | `"`sgra'`egra'"' != "") {
	_dasp_curve `lines', x(_corx) title("`title'") `sub' ytitle("`ytitle'") xtitle("Percentiles (p)") min(`min') max(`max') `ref' ///
		low(`low') upp(`upp') conf(`conf') level(`level') `isp' frame sgra(`"`sgra'"') egra(`"`egra'"') opts(`options')
}
return scalar points = _N
return scalar min = `min'
return scalar max = `max'
if (`"`sres'"' != "") {
	capture drop _diag
	label data "clorenz: the points of the curves"
	qui save `"`sres'"', replace
}
end
