*! _dasp_dom: the computations and the table of dompov and domineq, the commands of dominance (DASP 3.10)
*! _dasp_dom dompov var1 var2, options        _dasp_dom domineq var1 var2, options
capture program drop _dasp_dom
program define _dasp_dom, rclass
version 15
gettoken cmd 0 : 0
local pov = ("`cmd'" == "dompov")
if (`pov') local more ORDER(string) ZMIN(string) ZMAX(string) STEP(string)
else local more RANK1(string) RANK2(string) TYPE(string) ETHIC(string)
syntax namelist(min=2 max=2) [, FILE1(string) FILE2(string) HSize1(string) HSize2(string) COND1(string) COND2(string) DEC(int 3) `more']
* the options
if (`pov') {
	if ("`order'" == "") local order 1
	if (!inlist("`order'", "1", "2", "3")) {
		di as err "order(`order') is not possible: write 1 (poverty headcount), 2 (poverty gap) or 3 (squared poverty gap)"
		exit 198
	}
	foreach o in zmin zmax {
		if ("``o''" == "") local `o' .
		else {
			capture confirm number ``o''
			if (_rc) {
				di as err "`o'() must be a number: a poverty line"
				exit 198
			}
		}
	}
	if (`zmin' < . & `zmax' < . & `zmax' <= `zmin') {
		di as err "zmax() must be greater than zmin()"
		exit 198
	}
}
else {
	_dasp_ethic "`ethic'" `0'
	if ("`type'" == "") local type nor
	if (!inlist("`type'", "nor", "gen", "abs")) {
		di as err "type(`type') is not possible: write nor (Lorenz curves), gen (generalised) or abs (absolute)"
		exit 198
	}
}
if (!inrange(`dec', 0, 12)) {
	di as err "dec() must be between 0 and 12"
	exit 198
}
tokenize `namelist'
forvalues k = 1/2 {
	local name`k' `"`file`k''"'
}
* the two distributions are copied in two frames, dropped at the end of the command (an error too)
tempname f1 f2 R
tempfile m1 m2
_dasp_files `f1' `f2' `"`m1'"' `"`m2'"' `"`file1'"' `"`file2'"' "`1' `hsize1' `rank1'" "`2' `hsize2' `rank2'"
_dasp_kern
forvalues k = 1/2 {
	preserve
	if (`"`file`k''"' != "") _dasp_use `"`file`k''"'
	foreach v in ``k'' `hsize`k'' `rank`k'' {
		capture confirm numeric variable `v'
		if (_rc) {
			capture confirm variable `v'
			di as err "distribution `k': " cond(_rc, "variable `v' not found", "`v' is a text: a variable with numbers is needed")
			exit cond(_rc, 111, 109)
		}
	}
	quietly {
		tempvar w y c
		svyset
		local wv "`r(wvar)'"
		gen double `w' = 1
		if ("`wv'" != "") replace `w' = `wv'
		if ("`hsize`k''" != "") replace `w' = `w'*`hsize`k''
		if (`"`cond`k''"' != "") {
			gen double `c' = (`cond`k'')
			replace `w' = 0 if `c' == 0 | missing(`c')
		}
		gen double `y' = ``k''
		count if `w' != 0 & !missing(`w', `y')
	}
	if (r(N) == 0) {
		di as err "distribution `k': no observation" cond(`"`cond`k''"' != "", `" with the condition `cond`k''"', "")
		exit 2000
	}
	if ("`rank`k''" != "") _dasp_ties `y', rank(`rank`k'') fw(`w')
	mata: _dk_domget("`y'", "`w'", "`rank`k''", `k')
	restore
}
if (`pov') mata: _dk_dompov(`order' - 1, `zmin', `zmax', "`R'")
else mata: _dk_domineq("`type'", "`R'")
local nr = scalar(_dk_dr)
local ni = scalar(_dk_di)
if (`pov') {
	local zmin = scalar(_dk_dmn)
	local zmax = scalar(_dk_dmx)
	local y1 = scalar(_dk_dy1)
}
scalar drop _dk_dr _dk_di _dk_dn
capture scalar drop _dk_dmn _dk_dmx _dk_dy1
* what is compared
local c1 "{col 5}"
local c2 "{col 28}:  "
if (`pov') {
	di _n as text in white "`c1'Poverty dominance`c2'order `order': " cond(`order' == 1, "the poverty headcount", cond(`order' == 2, "the poverty gap", "the squared poverty gap")) " (alpha = `=`order' - 1')"
	local t1 "From the line"
	local t2 "To the line"
	local t3 "Less poverty in"
	local a1 "Distribution 1"
	local a2 "Distribution 2"
	local a0 "Same poverty"
}
else {
	local lo = ("`rank1'`rank2'" == "")
	di _n as text in white "`c1'Inequality dominance`c2'" cond("`type'" == "gen", "generalised ", cond("`type'" == "abs", "absolute ", "")) cond(`lo', "Lorenz curves", "Lorenz and concentration curves")
	local t1 "From the percentile"
	local t2 "To the percentile"
	local t3 "Lower curve"
	local a1 "Curve 1"
	local a2 "Curve 2"
	local a0 "Same curves"
}
forvalues k = 1/2 {
	local t "``k''"
	if ("`rank`k''" != "") local t "`t', ranked by `rank`k''"
	if (`"`cond`k''"' != "") local t `"`t' if `cond`k''"'
	if (`"`name`k''"' != "") local t `"`t' (`name`k'')"'
	di as text "`c1'" cond(`pov', "Distribution", "Curve") " `k'`c2'" `"`t'"'
}
if (`pov') {
	foreach o in zmin zmax y1 {
		local x`o' = strtrim(string(``o'', cond(``o'' == int(``o''), "%18.0fc", "%18.`dec'fc")))
	}
	di as text "`c1'Poverty lines`c2'`xzmin' to `xzmax'"
	* below the lowest income, no one is poor
	if (`zmax' <= `y1') {
		di _n as text "No one is poor in either distribution with these poverty lines: the lowest value is " "`xy1'."
		return scalar n_inter = 0
		return scalar zmin = `zmin'
		return scalar zmax = `zmax'
		exit
	}
	if (`R'[1, 3] == 0 & `R'[1, 1] < `y1') {
		matrix `R'[1, 1] = `y1'
		if (`R'[1, 2] <= `y1') {
			matrix `R' = `R'[2..., 1...]
			local --nr
		}
	}
}
* the table of the ranges
local shown = rowsof(`R')
_dasp_tab new, col(4)
_dasp_tab numfmt . %16.`dec'f %16.`dec'f .
_dasp_tab titles "Range" "`t1'" "`t2'" "`t3'"
local dom 0
local same 0
local thin 0
forvalues i = 1/`shown' {
	local s = cond(`R'[`i', 3] > 0, 1, cond(`R'[`i', 3] < 0, 2, 0))
	matrix `R'[`i', 3] = `s'
	if (`dom' == 0) local dom `s'
	if (`s' == 0) local same 1
	local from = `R'[`i', 1]
	local to = `R'[`i', 2]
	if (string(`from', "%16.`dec'f") == string(`to', "%16.`dec'f")) local thin 1
	_dasp_tab row "`i'" `from' `to' "`a`s''"
}
_dasp_tab sep, bot
if (`nr' > `shown') di as text " The first `shown' ranges of `nr' are shown."
if (`thin' & `dec' < 12) di as text " A range is too narrow for these decimals: for example, write dec(`=min(12, `dec' + 4)')."
* the conclusion
local oth = 3 - `dom'
local all = cond(`pov', "these poverty lines", "the percentiles")
if (`dom' == 0) di as text " The two " cond(`pov', "distributions have the same poverty", "curves are the same") " for all `all'."
else if (`ni' == 0) {
	di as text " No intersection: " cond(`pov', "distribution `dom' `=cond(`same', "never has more", "has less")' poverty than distribution `oth'", "curve `dom' is `=cond(`same', "never above", "below")' curve `oth'") " for all `all'."
	if (`pov') di as text " Distribution `dom' dominates distribution `oth' at order `order'."
	else if (`lo' & "`type'" == "nor") di as text " Distribution `dom' is more unequal than distribution `oth' (Lorenz dominance)."
	else if (`lo' & "`type'" == "gen") di as text " Welfare is higher in distribution `oth' (generalised Lorenz dominance)."
}
else {
	di as text " Number of intersections: `ni'. No dominance " cond(`pov', "of order `order' over the whole range of these poverty lines", "over all the percentiles") "."
	if (`pov') di as text " The limits between two ranges are the critical poverty lines: there, the ranking of the two distributions changes."
	else if (`lo' & "`type'" == "nor") di as text " Where a Lorenz curve is the lower one, the poorest part of its population has a smaller share of the total."
}
* the results kept
local rn ""
forvalues i = 1/`shown' {
	local rn `rn' range`i'
}
matrix rownames `R' = `rn'
matrix colnames `R' = from to lower
return scalar n_inter = `ni'
if (`pov') {
	return scalar order = `order'
	return scalar zmin = `zmin'
	return scalar zmax = `zmax'
}
return scalar n_ranges = `nr'
return matrix ranges = `R'
end
