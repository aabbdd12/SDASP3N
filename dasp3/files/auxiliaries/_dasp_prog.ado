*! _dasp_prog: the computations and the graph of cprog and cprogtb, the curves of progressivity (DASP 3.10)
*! _dasp_prog cprog varlist, options        _dasp_prog cprogtb transfer tax, options
capture program drop _dasp_prog
program define _dasp_prog, rclass
version 15
gettoken cmd 0 : 0
syntax varlist(min=1 numeric) [, ETHIC(string) HWeight(string) HSize(varname) HGroup(varname) RANK(varname numeric) MIN(real 0) MAX(real 1) TYPE(string) ///
	APPR(string) PARTition(string) POP(string) DCI(string) CONF(string) LEVEL(real 95) LRES(int 0) DEC(string) SRES(string) DGRA(int 1) SGRA(string) EGRA(string) XVAL(string) *]
* hweight() of earlier versions: the weight comes from svyset
if ("`hweight'" != "") {
	di as error "hweight() is not an option of DASP 3.10: the sampling weight comes from the survey design, "
	di as error "for example: svyset psu [pweight=weight], strata(strata)"
	exit 198
}
if ("`rank'" == "") {
	di as err "rank() is required: the gross income, which ranks the households"
	exit 198
}
if ("`type'" == "") local type t
if ("`appr'" == "") local appr tr
if (!inlist("`type'", "t", "b")) {
	di as err "type(`type') is not possible: write t (taxes) or b (transfers)"
	exit 198
}
if (!inlist("`appr'", "tr", "ir")) {
	di as err "appr(`appr') is not possible: write tr (tax redistribution) or ir (income redistribution)"
	exit 198
}
* the observations with a missing value are left out, with a warning; the command then runs on the others
qui _dasp_left `varlist' `hsize' `hweight' `rank' `hgroup', count
if (r(N) > 0) {
	preserve
	_dasp_left `varlist' `hsize' `hweight' `rank' `hgroup'
	_dasp_prog `cmd' `0'
	return add
	exit
}
_dasp_ethic "`ethic'" `0'
if ("`hgroup'" != "") _dasp_hgnum `hgroup'
_dasp_cvchk, conf(`conf') dci(`dci') level(`level') partition(`partition') min(`min') max(`max') low(0) upp(1)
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
		di as err "xval() gives the curves at given values;  gives a difference at a value, with its standard error"
		exit 198
	}
	local dci yes
}
if (`xv') local min : word 1 of `xval'
if ("`conf'" == "") local conf ts
tokenize `varlist'
local two = ("`cmd'" == "cprogtb")
local tax = ("`type'" == "t")
local K = cond(`two', 1, `: word count `varlist'')
if (!inlist("`pop'", "", "yes", "no")) {
	di as err "pop(`pop'): yes or no"
	exit 198
}
* with hgroup(), pop(yes) adds the curve of the population, with or without the confidence intervals
local withp = ("`hgroup'" != "" & "`pop'" == "yes")
* the table of xval() has the row of the population, as the other tables
if ("`hgroup'" != "") {
	qui levelsof `hgroup', local(gl)
	local K : word count `gl'
	if (`K' > 60) {
		di as err "hgroup(): `K' groups; 60 at most"
		exit 198
	}
}
* the curve: a sum of normalised concentration curves, all with the ranks of the gross income x. One row for each of them:
* its coefficient, then the variable: a times x plus b times the component (cprogtb: plus b2 times the second component)
tempname T
if (`two') {
	if ("`appr'" == "tr") matrix `T' = (1, 0, 1, 0 \ 1, 0, 0, 1 \ -2, 1, 0, 0)
	else matrix `T' = (1, 1, 1, 0 \ -1, 1, 0, -1)
	local ytitle = cond("`appr'" == "tr", "C{sub:B}(p) + C{sub:T}(p) - 2 L{sub:X}(p)", "C{sub:X+B}(p) - C{sub:X-T}(p)")
	local title "Progressivity: transfer (`1') and tax (`2')"
	local zero "Same progressivity"
}
else {
	local s = cond(`tax', 1, -1)
	if ("`appr'" == "tr") matrix `T' = (`s', 1, 0 \ -`s', 0, 1)
	else matrix `T' = (1, 1, -`s' \ -1, 1, 0)
	if ("`appr'" == "tr") local ytitle = cond(`tax', "L{sub:X}(p) - C{sub:T}(p)", "C{sub:B}(p) - L{sub:X}(p)")
	else local ytitle = cond(`tax', "C{sub:X-T}(p) - L{sub:X}(p)", "C{sub:X+B}(p) - L{sub:X}(p)")
	local one = (`K' == 1 | "`hgroup'" != "")
	local title "Progressivity curve`=cond(`K' + `withp' > 1, "s", "")' of the `=cond(`tax', cond(`one', "tax", "taxes"), cond(`one', "transfer", "transfers"))'"
	if (`one') local title "`title' `1'"
	local zero = cond(`tax', "Proportional tax", "Proportional transfer")
}
forvalues k = 1/`K' {
	local n`k' = cond(`two', "`1' and `2'", "``k''")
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
	local ys ""
	local low ""
	local upp ""
	if ("`dci'" != "yes") {
		if (`withp') local ys _corypop
		forvalues k = 1/`K' {
			local ys `ys' _cory`k'
		}
		mata: _dk_cvprog(tokens("`varlist'"), `=`two' + 1', st_matrix("`T'"), "`rank'", "`fw'", "`hgroup'", `withp', `min', `max', `part')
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
		tempvar h f
		gen double `h' = `hs'
		gen double `f' = `fw'
		if (`withp') {
			tempname Mpop
			mata: _dk_svprog(tokens("`=cond(`two', "`varlist'", "`1'")'"), st_matrix("`T'"), "`hs'", "`fw'", "`rank'", `min', `max', `tt', "`Mpop'", `npts'`atarg')
			local ys _corypop
			if ("`conf'" != "ub") local low _corylpop
			if ("`conf'" != "lb") local upp _coryupop
		}
		forvalues k = 1/`K' {
			local v = cond(`two', "`varlist'", "`=cond("`hgroup'" != "", "`1'", "``k''")'")
			if ("`hgroup'" != "") {
				replace `h' = `hs'*(`hgroup' == `:word `k' of `gl'')
				replace `f' = `fw'*(`hgroup' == `:word `k' of `gl'')
			}
			tempname M`k'
			mata: _dk_svprog(tokens("`v'"), st_matrix("`T'"), "`h'", "`f'", "`rank'", `min', `max', `tt', "`M`k''", `npts'`atarg')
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
			noi _dasp_xvtab `ms', cmd(`cmd') names(`nms') values(`xval') xname(p) what(`=subinstr(subinstr("`ytitle'", "{sub:", "_", .), "}", "", .)') title(`title') group(`hgroup') ///
				`=cond(`withp', "pop", "")' hsize(`hsize') level(`level') conf(`conf') dec(`dec') rank(`rank')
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
	gen double _corh = 0
	label variable _corx "Percentiles (p)"
	label variable _corh "`zero'"
	capture label variable _corypop "Population"
	capture label variable _corylpop "Population: lower bound"
	capture label variable _coryupop "Population: upper bound"
	forvalues k = 1/`K' {
		local t `"`n`k''"'
		label variable _cory`k' `"`t'"'
		capture label variable _coryl`k' `"`t': lower bound"'
		capture label variable _coryu`k' `"`t': upper bound"'
	}
	order _corx _corh
}
if (`lres' == 1) _dasp_cvlist `ys', x(_corx) low(`low') upp(`upp') level(`level') dec(`dec')
if (`dgra' != 0 | `"`sgra'`egra'"' != "") {
	_dasp_curve `ys', x(_corx) title("`title'") ytitle("`ytitle'") xtitle("Percentiles (p)") min(`min') max(`max') ref(_corh) ///
		low(`low') upp(`upp') conf(`conf') level(`level') `=cond(`withp', "pop", "")' frame sgra(`"`sgra'"') egra(`"`egra'"') opts(`options')
}
return scalar points = _N
return scalar min = `min'
return scalar max = `max'
if (`"`sres'"' != "") {
	label data "`cmd': the points of the curves"
	qui save `"`sres'"', replace
}
end
