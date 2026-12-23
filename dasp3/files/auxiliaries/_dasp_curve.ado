*! _dasp_curve: the graph of the curves of DASP: lines, bands of the confidence intervals, line of reference (DASP 3.10)
*! _dasp_curve yvars, x(var) title() ytitle() xtitle() min(#) max(#) [options]        one line for each variable; its label is the text of the legend
*!   ref(var)               the line of reference, thin and gray: the plot number 1 (its label: the text of the legend)
*!   low(vars) upp(vars)    the bounds of the confidence intervals: a band in the colour of the line; conf(lb) or conf(ub): the bound alone, dashed
*!   pop                    the first line is that of the population: black
*!   stair                  steps (the headcount at every point of the data; the quantiles with approx(0)), the confidence interval too
*!   opts()                 the options of the user: those of twoway, and lcolor() lpattern() lwidth() with one value for each line; gcol(vivid|soft|gray [#])
*! _dasp_curve dif, x(var) dif ...                                                       a difference of two curves: the band, the line, the horizontal line
capture program drop _dasp_curve
program define _dasp_curve
version 15
syntax varlist(numeric), X(varname) TITle(string asis) YTITle(string asis) XTITle(string asis) MIN(string) MAX(string) ///
	[SUBtitle(string asis) REF(varname) LOw(varlist) UPp(varlist) CONF(string) LEVel(string) POP STAIR FRAME XLAB(string) SGRA(string) EGRA(string) ///
	DIF REFLEG AOPTS(string asis) BOPTS(string asis) LOPTS(string asis) ROPTS(string asis) OPTs(string asis) SCAT(varlist min=3 max=3) DOTS(string) SNOTE(string asis)]
local ylist `varlist'
local K : word count `ylist'
if ("`conf'" == "") local conf ts
* steps with a confidence interval: between two points, the values of the second one; each point is doubled, at the point before
if ("`stair'" != "" & "`low'`upp'" != "") {
	preserve
	qui {
		tempvar o c
		local n0 = _N
		gen long `o' = _n
		expand 2
		gen byte `c' = _n > `n0'
		sort `o' `c'
		replace `x' = `x'[_n-1] if `c' == 0 & `o' > 1
		drop if `c' == 0 & `o' == 1
	}
	local stair ""
}
if ("`level'" == "") local level 95
* the options of the user: those of the lines are read one by one, the others go to the graph
local 0 `", `opts'"'
syntax [, LColor(string asis) CLColor(string asis) LPattern(string asis) CLPattern(string asis) LWidth(string asis) CLWidth(string asis) ///
	LSTYle(string asis) PSTYle(string asis) Connect(string asis) GCOL(string) SCHeme(string) *]
foreach o in color pattern width {
	if (`"`l`o''"' == "") local l`o' `"`cl`o''"'
}
local sch = cond("`scheme'" != "", "`scheme'", "`c(scheme)'")
if ("`scheme'" != "") local options `"`options' scheme(`scheme')"'
* the colours: those of DASP; black and gray with a scheme of this kind; those of the scheme with another scheme
local mode dasp
if ("`gcol'" == "" & (strpos("`sch'", "mono") | strpos("`sch'", "manual") | "`sch'" == "sj")) local mode gray
else if ("`gcol'" == "" & !inlist("`sch'", "s2color", "stcolor", "stcolor_alt", "s2gcolor")) local mode scheme
if ("`gcol'" == "") _dasp_gcol vivid
else _dasp_gcol `gcol'
if ("`r(name)'" == "gray") local mode gray
forvalues i = 1/10 {
	local c`i' "`r(c`i')'"
}
local pats solid dash shortdash longdash longdash_dot dash_dot dot
local grays `""0 0 0" "95 95 95" "150 150 150""'
* one line: its colour, pattern and width, unless the user gives them (a list: one value for each plot, "." for the default)
local i 0
local num 0
foreach v in `ref' `ylist' {
	local ++num
	local isref = ("`v'" == "`ref'" & `num' == 1)
	if (!`isref') local ++i
	local k = `i' - ("`pop'" != "")
	local co ""
	local pa solid
	local wi medium
	if (`isref') {
		local co gs9
		local wi thin
	}
	else if ("`pop'" != "" & `i' == 1) local co black
	else if ("`mode'" == "dasp") {
		local co "`c`=mod(`k' - 1, 10) + 1''"
		local pa : word `=min(3, int((`k' - 1)/10) + 1)' of `pats'
	}
	else if ("`mode'" == "gray") {
		local co : word `=mod(`k' - 1, 3) + 1' of `grays'
		local pa : word `=mod(`k' - 1, 7) + 1' of `pats'
	}
	foreach o in color pattern width style {
		local u ""
		if (`"`l`o''"' != "") local u : word `=cond("`dif'" != "" & "`ref'" != "", 3 - `num', `num')' of `l`o''
		local l`o'`num' `"`u'"'
		if (`"`u'"' == ".") local l`o'`num' ""
	}
	if (`"`lcolor`num''"' == "") local lcolor`num' "`co'"
	if ("`lpattern`num''" == "") local lpattern`num' "`pa'"
	if ("`lwidth`num''" == "") local lwidth`num' "`wi'"
	local s `"lpattern(`lpattern`num'') lwidth(`lwidth`num'')"'
	if (`"`lcolor`num''"' != "") local s `"lcolor("`lcolor`num''") `s'"'
	else local s `"pstyle(p`=mod(`k' - 1, 15) + 1'line) `s'"'
	if (`"`lstyle`num''"' != "") local s `"lstyle(`lstyle`num'') `s'"'
	if ("`stair'" != "" & !`isref') local s `"`s' connect(stepstair)"'
	if (`"`connect'"' != "" & !`isref') local s `"`s' connect(`connect')"'
	local s`num' `"`s'"'
	local t`num' : variable label `v'
	if (`"`t`num''"' == "") local t`num' "`v'"
	local v`num' `v'
}
local nref = ("`ref'" != "")
local ns 0
local gs ""
if ("`scat'" != "") {
	tokenize `scat'
	qui count if `3' < .
	local np = r(N)
	* many points: dots; few points: circles
	local sy = cond(`np' > 1500, "msymbol(o) msize(.35)", cond(`np' > 300, "msymbol(o) msize(.6)", "msymbol(Oh) msize(small)"))
	local tr = cond(`np' > 1500, 60, cond(`np' > 300, 50, 70))
	if ("`dots'" != "") local sy "msymbol(o) msize(`dots')"
	forvalues i = 1/`K' {
		qui count if `1' == `i' & `3' < .
		if (r(N) > 0) {
			local ++ns
			local num = `nref' + `i'
			local co `"`lcolor`num''"'
			local mc `"mcolor("`co'%`tr'") mlwidth(none)"'
			if (strpos("`sy'", "Oh")) local mc `"mcolor("`co'%`tr'")"'
			if (`"`co'"' == "") local mc `"pstyle(p`=mod(`i' - 1, 15) + 1') mcolor(%`tr')"'
			local gs `"`gs' (scatter `3' `2' if `1' == `i', `sy' `mc')"'
		}
	}
	if (`"`snote'"' != "") local options `"note(`snote', size(vsmall)) `options'"'
}
local g ""
local leg ""
local order ""
if ("`dif'" != "") {
	* a difference: 1 = the band (conf(ts)), then the line, then the bound (conf(lb), conf(ub)), then the horizontal line
	local vl = `nref' + 1
	if ("`mode'" == "gray") local cb "120 120 120"
	else local cb "`c1'"
	if (`"`lcolor'"' == "") local s`vl' `"lcolor(black) lpattern(`lpattern`vl'') lwidth(`lwidth`vl'')"'
	local line `"(line `ylist' `x', `s`vl'' `lopts')"'
	if ("`low'`upp'" == "") {
		local g `"`line'"'
		local leg `"label(1 "Estimated difference")"'
		local n 1
	}
	else if ("`conf'" == "ts") {
		local g `"(rarea `low' `upp' `x', fcolor("`cb'%18") lcolor(%0) lwidth(none) `aopts') `line'"'
		local leg `"label(1 "Confidence interval (`level'%)") label(2 "Estimated difference")"'
		local n 2
	}
	else {
		local b = cond("`conf'" == "lb", "`low'", "`upp'")
		local w = cond("`conf'" == "lb", "Lower", "Upper")
		local g `"`line' (line `b' `x', lcolor(black) lpattern(dash) `bopts')"'
		local leg `"label(1 "Estimated difference") label(2 "`w' bound (`level'% confidence)")"'
		local n 2
	}
	if (`nref') {
		local g `"`g' (line `ref' `x', `s1' `ropts')"'
		local leg `"`leg' label(`=`n' + 1' "`t1'")"'
	}
	local order `=cond(`n' == 1, "1", "1 2")' `=cond("`refleg'" != "" & `nref', "`=`n' + 1'", "")'
}
else {
	if (`nref') {
		local g `"(line `ref' `x', `s1')"'
		local leg `"label(`=`ns' + 1' "`t1'")"'
		local order `=`ns' + 1'
	}
	local after ""
	local nb = max(`: word count `low'', `: word count `upp'')
	local n = `nref' + `ns'
	forvalues i = 1/`K' {
		local num = `nref' + `i'
		local ++n
		local txt `"`t`num''"'
		if ("`pop'" != "" & `i' == 1) local txt `"{bf:`txt'}"'
		local line `"(line `v`num'' `x', `s`num'')"'
		if (`nb' & "`conf'" == "ts") {
			local co `"`lcolor`num''"'
			local s `"fcolor("`co'%18") lcolor(%0)"'
			if (`"`co'"' == "") local s `"pstyle(p`=mod(`i' - 1, 15) + 1'area) fcolor(%18) lcolor(%0)"'
			local g `"`g' (rarea `:word `i' of `low'' `:word `i' of `upp'' `x', `s' lwidth(none))"'
			local after `"`after' `line'"'
		}
		else {
			local g `"`g' `line'"'
			if (`nb') {
				local b : word `i' of `=cond("`conf'" == "lb", "`low'", "`upp'")'
				local after `"`after' (line `b' `x', `s`num'' lpattern(dash))"'
			}
		}
		if (`nb' & `K' == 1) local txt = cond("`conf'" == "ts", "Confidence interval (`level'%)", `"`txt'"')
		local leg `"`leg' label(`n' `"`txt'"')"'
		local order `order' `n'
	}
	if (`nb' & `K' == 1) {
		local txt = cond("`conf'" == "ts", `"`t`num''"', cond("`conf'" == "lb", "Lower", "Upper") + " bound (`level'% confidence)")
		local ++n
		local leg `"`leg' label(`n' `"`txt'"')"'
		local order `order' `n'
	}
	local g `"`g' `after'"'
	if (`nb' & `K' > 1 & `"`subtitle'"' == "") {
		if ("`conf'" == "ts") local subtitle `""with their confidence intervals (`level'%)""'
		else local subtitle `""dashed: the `=cond("`conf'" == "lb", "lower", "upper")' bound of the confidence interval (`level'%)""'
	}
}
local lg `"`leg' size(small)"'
if (!strpos(`"`options'"', "order(")) local lg `"`lg' order(`order')"'
if (`: word count `order'' == 1 & !strpos(`"`options'"', "legend(")) local lg off
local m5 = (`max' - `min')/5
if ("`xlab'" == "") local xlab "`min'(`m5')`max'"
* very small values, as those of a density: 0.00001 and not 1.000e-05
local yfm ""
local ymx 0
foreach v of local ylist {
	qui summarize `v'
	if (r(N) > 0) local ymx = max(`ymx', abs(r(min)), abs(r(max)))
}
if (`ymx' > 0 & `ymx' < 0.001) local yfm "format(%18.`=min(14, ceil(-log10(`ymx'/4)))'f)"

if (`"`subtitle'"' != "") local subtitle `"subtitle(`subtitle')"'
local fr ""
if ("`frame'" != "") local fr "ilcolor(black) ilwidth(vthin) ilpattern(solid) ilalign(outside)"
twoway `gs' `g', legend(`lg') title(`title') `subtitle' ytitle(`ytitle', margin(r=2)) xtitle(`xtitle') ///
	xscale(range(`min' `max')) xlabel(`xlab', labsize(small) nogrid) ylabel(, labsize(small) angle(horizontal) nogrid `yfm') ///
	plotregion(margin(zero) `fr') graphregion(fcolor(white) margin(medlarge)) `options'
if (`"`sgra'"' != "") graph save `"`sgra'"', replace
if (`"`egra'"' != "") {
	qui graph export `"`egra'"', replace
	di as text `"(graph exported: `egra')"'
}
end
