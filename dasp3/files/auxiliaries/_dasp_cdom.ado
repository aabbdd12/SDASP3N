*! _dasp_cdom: the computations, the table and the graph of cdomc and cdomc2d, the consumption dominance curves (DASP 3.10)
*! _dasp_cdom cdomc varlist, options        _dasp_cdom cdomc2d component1 component2, options
capture program drop _dasp_cdom
program define _dasp_cdom, rclass
version 15
gettoken cmd 0 : 0
local two = ("`cmd'" == "cdomc2d")
syntax varlist(min=`=`two' + 1' `=cond(`two', "max=2", "")' numeric) [, INC(varname numeric) HSize(varname) HGroup(varname) ORDER(real 1) PLINE(string) PRC(real 1) ///
	CNOR(string) FNOR(string) EST(string) DCI(string) LEVEL(real 95) CONF(string) DIF(string) POP(string) MIN(string) MAX(string) PARTition(string) ///
	DEC(string) DSTE(int 1) LRES(int 0) SRES(string) DGRA(int 1) SGRA(string) EGRA(string) *]
if ("`inc'" == "") {
	di as err "inc() is required: the variable of welfare, compared with the poverty line"
	exit 198
}
foreach o in cnor fnor pop {
	if (!inlist("``o''", "", "yes", "no")) {
		di as err "`o'(``o'') is not possible: write yes or no"
		exit 198
	}
}
if ("`est'" == "") local est dif
if (!inlist("`est'", "dif", "rat")) {
	di as err "est(`est') is not possible: write dif (difference) or rat (ratio)"
	exit 198
}
if (`order' != 1 & (`order' < 2 | `order' >= .)) {
	di as err "order() must be 1, or 2 and more"
	exit 198
}
if ("`dif'" == "no" | `two') local dif ""
local curve = ("`max'" != "" | "`pline'" == "")
if (`curve' & "`min'" == "") local min 0
* without max(): the 95th percentile of the welfare of the persons, a round number (as the other curves)
if (`curve' & "`max'" == "") {
	quietly svyset
	local _w "`r(wvar)'"
	tempvar _fq
	quietly gen double `_fq' = 1
	if ("`_w'" != "") quietly replace `_fq' = `_fq'*`_w'
	if ("`hsize'" != "") quietly replace `_fq' = `_fq'*`hsize'
	quietly _pctile `inc' [aw = `_fq'] if `_fq' > 0 & `_fq' < ., percentiles(95)
	local max = r(r1)
	if (`max' > 0 & `max' < .) local max = round(`max', 10^floor(log10(`max')))     // a round number: 271,290 gives 300,000
	drop `_fq'
}
_dasp_cvchk, dif(`dif') difs(c1) conf(`conf') dci(`dci') level(`level') partition(`partition') min(`min') max(`max')
local part = r(part)
if (`part' == 0) {
	di as err "partition(all) is not possible here: write the number of intervals, for example partition(200)"
	exit 198
}
if (!`curve') {
	if ("`pline'" == "") local pline 10000
	capture confirm number `pline'
	if (!_rc) capture assert `pline' > 0
	if (_rc) {
		di as err "pline() must be a number greater than 0: the poverty line"
		exit 198
	}
}
* the observations with a missing value are left out, with a warning; the command then runs on the others
qui _dasp_left `varlist' `hsize' `inc' `hgroup', count
if (r(N) > 0) {
	preserve
	_dasp_left `varlist' `hsize' `inc' `hgroup'
	_dasp_cdom `cmd' `0'
	return add
	exit
}
if ("`hgroup'" != "") _dasp_hgnum `hgroup'
if ("`conf'" == "") local conf ts
local al = `order' - 1
local nor = ("`fnor'" != "no")
local cn = ("`cnor'" == "yes")
local ci = ("`dci'" == "yes" | !`curve')
local rat = (`two' & "`est'" == "rat")
local fac = cond(`rat', 1, `prc'/100)
tokenize `varlist'
* the rows or the curves: the components, or the groups; with hgroup(), the population too
local grp = ("`hgroup'" != "")
local K = cond(`grp' | `two', 1, `: word count `varlist'')
if (`grp') {
	if (!`two' & `: word count `varlist'' > 1) di as text "With hgroup(), only the first component is used: `1'"
	qui levelsof `hgroup', local(gl)
	local K : word count `gl'
	if (`K' > 60) {
		di as err "hgroup(): `K' groups; 60 at most"
		exit 198
	}
}
local withp = (`grp' & "`dif'" == "" & cond(`curve', "`pop'" == "yes", "`pop'" != "no"))
if ("`dif'" == "c1" & `K' < 2) {
	di as err "dif(c1) needs at least two curves: two components or more, or the option hgroup()"
	exit 198
}
forvalues k = 1/`K' {
	local n`k' = cond(`two', "`2' `=cond(`rat', "/", "-")' `1'", "``k''")
	if (`grp') {
		local g : word `k' of `gl'
		local n`k' : label (`hgroup') `g'
		if (`"`n`k''"' == "`g'") local n`k' "Group: `g'"
	}
}
local n0 Population
_dasp_kern
preserve
quietly {
	svyset
	if ("`r(settings)'" == ", clear") svyset _n, vce(linearized)
	local w "`r(wvar)'"
	tempvar hs h fw x1 x2 num
	gen double `hs' = 1
	if ("`hsize'" != "") replace `hs' = `hsize'
	gen double `h' = `hs'
	foreach v in fw x1 x2 num {
		gen double ``v'' = .
	}
	local tt 0
	if (`ci') {
		_dasp_df
		local tt = invttail(r(N_units) - r(N_strata), (100 - `level')/100/cond("`conf'" == "ts", 2, 1))
	}
	forvalues k = `=1 - `withp''/`K' {
		if (`grp') replace `h' = `hs'*cond(`k' == 0, 1, `hgroup' == real(word("`gl'", max(`k', 1))))
		local a = cond(`two' | `grp', "`1'", "``k''")
		replace `x1' = cond(`cn', `h'*`a', `hs')
		if (`two') replace `x2' = cond(`cn', `h'*`2', `hs')
		* order 1: the width of the window of the density, the same for all the components
		local bw .
		if (`al' == 0) {
			replace `fw' = `h'
			if ("`w'" != "") replace `fw' = `fw'*`w'
			mata: st_local("bw", strofreal(_dk_band("`inc'", "`fw'", st_nobs()), "%21.0g"))
		}
		tempname M`k'
		mata: _dk_svcd("`inc'", "`h'", "`a'", "`x1'", `bw', "`=cond(`two', "`h'", "")'", "`=cond(`two', "`2'", "")'", "`=cond(`two', "`x2'", "")'", `bw', ///
			"`=cond(`two', "`est'", "one")'", 1, 0, `=cond(`curve', "`min'", "`pline'")', `=cond(`curve', "`max'", "`pline'")', `al', `nor', `ci', `tt', "`M`k''", `=cond(`curve', `part' + 1, 1)', `curve')
		if (`curve') mata: _dk_keep("`M`k''", _dk_kept("`M`k''") :* `fac')
		else matrix `M`k'' = `M`k''*`fac'
		* the groups: the share of the population and the index of poverty, with their standard errors
		if (`grp' & !`curve' & !`two') {
			svy: ratio `h'/`hs'
			local s`k' = el(e(b), 1, 1)
			local es`k' = sqrt(el(e(V), 1, 1))
			replace `num' = cond(`inc' < `pline', `h'*((`pline' - `inc')/`=cond(`nor', `pline', 1)')^`al', 0)
			svy: ratio `num'/`h'
			local p`k' = el(e(b), 1, 1)
			local ep`k' = sqrt(el(e(V), 1, 1))
		}
	}
}
local wh = cond(`cn', "normalised by the mean of the component", "not normalised")
* ------------------------------------------------------------------------------------------------ one poverty line: the table
if (!`curve') {
	local c1 "{col 5}"
	local c2 "{col 28}:  "
	di _n as result "`c1'Estimate`c2'" cond(`two', cond(`rat', "ratio CD2(z)/CD1(z)", "difference CD2(z) - CD1(z)"), "impact on poverty, CD(z)") ", `wh'"
	if (`two') di as text "`c1'Components`c2'1: `1'   2: `2'"
	else if (`grp') di as text "`c1'Component`c2'`1'"
	di as text "`c1'Variable of welfare`c2'`inc'"
	if ("`hsize'" != "") di as text "`c1'Household size`c2'`hsize'"
	if ("`w'" != "") di as text "`c1'Sampling weight`c2'`w'"
	if (`grp') di as text "`c1'Group variable`c2'`hgroup'"
	di as text "`c1'Poverty line`c2'" strtrim("`: di %18.0gc `pline''")
	di as text "`c1'Order`c2'`order' (alpha = `al')"
	if (!`rat') di as text "`c1'Change of the price`c2'`prc'%"
	* the decimals: four digits for the smallest estimate, unless dec() is given
	if ("`dec'" == "") {
		local m .
		forvalues k = `=1 - `withp''/`K' {
			local a = abs(`M`k''[1, 1])
			if (`a' > 0) local m = min(`m', `a')
		}
		local dec = cond(`rat' | `m' >= ., 4, min(12, max(3, 3 - floor(log10(`m'))))) 
	}
	local f %16.`dec'f
	local first = cond(`grp', "Group", cond(`two', "Components", "Component"))
	if (`grp' & !`two') {
		_dasp_tab new, col(4) group(`hgroup') level(`level')
		_dasp_tab numfmt . %9.4f `=cond(`nor', "%9.4f", "%16.3f")' `f'
		_dasp_tab titles "Group" "Population share" "Poverty index" "CD(z)"
	}
	else if (`rat') {
		_dasp_tab new, col(5) group(`hgroup') level(`level')
		_dasp_tab numfmt . `f' `f' `f' `f'
		_dasp_tab titles "`first'" "Ratio" "Standard error" "Lower bound (`level'%)" "Upper bound (`level'%)"
	}
	else {
		_dasp_tab new, col(5) group(`hgroup') level(`level')
		_dasp_tab numfmt . `f' `f' `f' `f'
		_dasp_tab titles "`first'" "`=cond(`two', "Difference", "CD(z)")'" "STE" "LB" "UB"
	}
	tempname B
	local rn ""
	forvalues i = 1/`=`K' + `withp'' {
		local k = cond(`i' > `K', 0, `i')
		if (`k' == 0) _dasp_tab sep, mid
		local e = `M`k''[1, 1]
		local se = `M`k''[1, 2]
		local lb = cond("`conf'" == "ub", ., `M`k''[1, 3])
		local ub = cond("`conf'" == "lb", ., `M`k''[1, 4])
		if (`grp' & !`two') {
			_dasp_tab row `"`n`k''"' `s`k'' `p`k'' `e'
			if (`dste' == 1) _dasp_tab row "" `es`k'' `ep`k'' `se'
		}
		else _dasp_tab row `"`n`k''"' `e' `se' `lb' `ub'
		matrix `B' = (nullmat(`B') \ `e', `se', `M`k''[1, 3], `M`k''[1, 4])
		local rn `rn' `=cond(`k' == 0, "population", cond(`grp', "g`:word `=max(`k', 1)' of `gl''", cond(`two', "component2_1", "``k''")))'
	}
	_dasp_tab sep, bot
	matrix colnames `B' = estimate ste lb ub
	matrix rownames `B' = `rn'
	return scalar cdomc = `B'[rowsof(`B'), 1]
	return scalar scdomc = `B'[rowsof(`B'), 2]
	return scalar pline = `pline'
	return matrix cd = `B'
	exit
}
* ------------------------------------------------------------------------------------------------ a range of poverty lines: the curves
local one = cond(`grp', " of `1'", "")
local ys ""
local low ""
local upp ""
quietly {
	drop _all
	set obs `=`part' + 1'
	gen double _corx = real(string(`min' + (_n - 1)*((`max' - `min')/`part'), "%21.15g"))
	forvalues k = `=1 - `withp''/`K' {
		tempname Z
		mata: _dk_tosv("`M`k''", "_z")
		local y = cond(`k' == 0, "pop", "`k'")
		rename _z1 _cory`y'
		label variable _cory`y' `"`n`k''"'
		local ys `ys' _cory`y'
		if ("`dci'" == "yes") {
			if ("`conf'" != "ub") {
				rename _z3 _coryl`y'
				local low `low' _coryl`y'
				label variable _coryl`y' `"`n`k'': lower bound"'
			}
			if ("`conf'" != "lb") {
				rename _z4 _coryu`y'
				local upp `upp' _coryu`y'
				label variable _coryu`y' `"`n`k'': upper bound"'
			}
		}
		capture drop _z*
	}
	label variable _corx "Poverty line (z)"
	if ("`dif'" == "c1") {
		forvalues k = `K'(-1)1 {
			replace _cory`k' = _cory`k' - _cory1
			label variable _cory`k' `"`=cond(`k' == 1, "No difference", `"`=cond(`K' > 2, `"`n`k''"', `"CD_`n`k'' - CD_`n1'"')'"')'"'
		}
		local low ""
		local upp ""
	}
}
local s = cond(`K' + `withp' > 1, "s", "")
local title "Consumption dominance curve`s'`one' (order `order')"
local ytitle "`=cond(`cn', "Normalised ", "")'CD(z)"
local lines `ys'
local ref ""
local sub ""
if ("`dif'" == "c1") {
	if (`K' > 2) local sub `"subtitle("each curve minus the one of `n1'")"'
	local title "Difference between CD curves`one' (order `order')"
	local ytitle "Difference"
	gettoken ref lines : ys
	local ref "ref(`ref')"
}
if (`two') {
	local title "`=cond(`rat', "Ratio of the", "Difference between the")' CD curves (order `order')"
	local ytitle = cond(`rat', "CD of `2' / CD of `1'", "CD of `2' - CD of `1'")
	qui gen double _corh = `rat'
	label variable _corh "`=cond(`rat', "Same impact (ratio = 1)", "Same impact")'"
	local ref "ref(_corh)"
	order _corx _corh
}
if (`lres' == 1) _dasp_cvlist `lines', x(_corx) low(`low') upp(`upp') level(`level') dec(`=cond("`dec'" != "", "`dec'", "6")')
if (`dgra' != 0 | `"`sgra'`egra'"' != "") {
	* very small numbers: 5.0e-06 rather than 5.000e-06 next to .00001
	local m 0
	foreach v of local lines {
		qui summarize `v'
		if (r(N) > 0) local m = max(`m', abs(r(max)), abs(r(min)))
	}
	if (`m' > 0 & `m' < 0.0005) local options `"ylabel(, format(%8.1e)) `options'"'
	_dasp_curve `lines', x(_corx) title("`title'") `sub' ytitle("`ytitle'") xtitle("Poverty line (z)") min(`min') max(`max') `ref' ///
		low(`low') upp(`upp') conf(`conf') level(`level') `=cond(`withp', "pop", "")' sgra(`"`sgra'"') egra(`"`egra'"') opts(`options')
}
* the critical value of gamma: the lowest ratio over the lines above 0
if (`rat' & `K' + `withp' == 1) {
	local v _cory1
	qui summarize `v' if _corx > 0 | `al' == 0
	return scalar gamma = r(min)
	di _n as text "Lowest ratio over these poverty lines" cond(`cn', " (the critical value of gamma)", "") ": " as result strtrim("`: di %12.4f `r(min)''")
	if ("`low'" != "") {
		qui summarize _coryl1 if _corx > 0 | `al' == 0
		return scalar gamma_lb = r(min)
		di as text "Lowest value of the lower bound of the confidence interval: " as result strtrim("`: di %12.4f `r(min)''")
	}
	if (`cn') di as text "A lower tax on `2', paid by a higher tax on `1', reduces poverty for all these lines if gamma is below this value."
	else di as text "With cnor(yes), this value is the critical value of gamma: see the help."
}
return scalar points = _N
return scalar min = `min'
return scalar max = `max'
if (`"`sres'"' != "") {
	label data "`cmd': the points of the curves"
	qui save `"`sres'"', replace
}
end
