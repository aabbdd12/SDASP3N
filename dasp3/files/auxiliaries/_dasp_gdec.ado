*! _dasp_gdec: the graphs of the decompositions (DASP 3.10)
*! _dasp_gdec fall, values(matrix) names("a" "b") start(#) end(#) first("No income") last("All sources") [sort]
*!     from a first total to a last one, one bar for each part; blue: the part reduces the total, red: it increases it
*!     with change: the parts of a change, from zero; the last bar is the change, and the two totals are written under the graph
*! _dasp_gdec area, values(matrix) shares(matrix) names("a" "b") mean(#)
*!     one rectangle for each group: its width is the share of the population, its height the index, its area the contribution
*! _dasp_gdec share, values(matrix: one row for each part, one column for each bar, in %) names("a" "b") bars("H0" "M0")
*!     the shares of the parts in several indices, one bar for each index
*! _dasp_gdec donut, values(matrix: one row for each part, one column for each ring) names("a" "b") [center("line 1" "line 2") bars("H0" "M0")]
*!     the shares in a ring, from the largest to the smallest, several columns: one ring for each; with pie: without the hole
*!     more than 10 parts in one ring: the smallest ones are joined
*! _dasp_gdec hbar, values(matrix: one column for each series, named by bars()) [keeporder] names("a" "b") [vfmt(%9.1f) unit(%)]: one horizontal bar for each part, the largest first, with its value
*! _dasp_gdec square, values(matrix: one column) names("a" "b"): one rectangle for each part, its area is its share (a treemap, squarified: Bruls, Huizing and van Wijk 2000)
*!     gval(graph), the default: the names and the values in the rectangles; the parts that are too small go to the legend
*! donut (one ring), area: gval(legend) the values in the legend, or gval(graph) on the graph; a part too small for its value keeps it in the legend
*! area: mname(the name of the index, "Poverty gap (%)"); area, donut: ltitle("line 1" "line 2"), the title of the legend
*! gopts() may contain gcol([soft|vivid|gray] [#]), the colours and their intensity
*! All: ytitle() title() sgra(file) egra(file) gopts(options of twoway). All the numbers are drawn as they are given.
capture program drop _dasp_gdec
program define _dasp_gdec
version 15
gettoken type 0 : 0, parse(" ,")
syntax , VALues(string) NAMes(string asis) [STart(real 0) END(real 0) FIRST(string) LAST(string) SORT CHANGE SHAres(string) MEAN(real 0) BARS(string asis) CENTER(string asis) GVAL(string) MNAME(string) LTITLE(string asis) PIE KEEPorder VFMT(string) UNIT(string) ///
	YTItle(string) XTItle(string) TITle(string) SGRA(string) EGRA(string) GOPTS(string asis)]
* gcol(): the colours, the same ones for all the types
local 0 `", `gopts'"'
syntax [, GCOL(string) *]
local gopts `"`options'"'
_dasp_gcol `gcol'
forvalues i = 1/10 {
	local P`i' "`r(c`i')'"
	local ink`i' "`r(i`i')'"
}
local blue "`P1'"
local orange "`P2'"
local red "`P9'"
local ink "45 45 45"
local n : word count `names'
tempname G
preserve
quietly {
	drop _all
	set obs `=`n'+2'
	gen double val = .
	gen double shr = .
	gen str80 nam = ""
	forvalues i = 1/`n' {
		replace val = `values'[1,`i'] in `i'
		if ("`shares'" != "") replace shr = `shares'[1,`i'] in `i'
		local s : word `i' of `names'
		replace nam = `"`s'"' in `i'
	}
}
* a long name is written on two or three lines
if ("`type'" == "fall") {
	local t0 = `start'
	local t1 = `end'
	if ("`change'" != "") {
		local start = 0
		local end = `t1' - `t0'
		if (`"`last'"' == "") local last "Total change"
	}
	quietly {
		gen double key = cond("`sort'" != "", -abs(val), _n) in 1/`n'
		sort key, stable
		gen double hi = .
		gen double lo = .
		gen k = _n + 1
		if ("`change'" != "") replace k = _n
		local c = `start'
		forvalues i = 1/`n' {
			local d = `c' + val[`i']
			replace hi = max(`c', `d') in `i'
			replace lo = min(`c', `d') in `i'
			local c = `d'
		}
		replace k = 1 in `=`n'+1'
		replace hi = max(0, `start') in `=`n'+1'
		replace lo = min(0, `start') in `=`n'+1'
		replace k = `n'+2 in `=`n'+2'
		if ("`change'" != "") {
			drop in `=`n'+1'
			replace k = `n'+1 in `=`n'+1'
		}
		replace hi = max(0, `end') in l
		replace lo = min(0, `end') in l
		sum hi
		local top = r(max)
		sum lo
		local low = min(0, r(min))
		local u = (`top' - `low')/40
		gen double ylab = cond(val < 0, lo - `u', hi + `u') in 1/`n'
		sum k
		local kl = r(max)
		gen byte tot = cond(_n <= `n', 0, cond(k == `kl', 2, 1))
		gen double abv = abs(val)
		sum abv
		local f = cond(r(max) < 1, "%9.2f", "%9.1f")
		gen str12 lab = strtrim(string(cond(tot == 0, val, cond(tot == 1, `start', `end')), "`f'"))
		replace lab = substr(lab, 2, .) if real(lab) == 0 & substr(lab, 1, 1) == "-"
		replace lab = "+" + lab if real(lab) > 0 & (tot == 0 | "`change'" != "")
		replace ylab = (hi + lo)/2 if tot > 0
		if ("`change'" != "") replace ylab = cond(`end' < 0, lo - `u', hi + `u') if tot == 2
	}
	local w = cond(`n' <= 4, 16, cond(`n' <= 6, 12, 10))
	local ls = cond(`n' <= 6, "small", "vsmall")
	local tc "`ink2'"
	if ("`change'" != "") local tc "`ink'"
	local nt ""
	if ("`change'" != "") local nt "Distribution 1: `=strtrim(string(`t0', "%9.1f"))'.  Distribution 2: `=strtrim(string(`t1', "%9.1f"))'."
	local xl ""
	forvalues i = 1/`=_N' {
		local s = nam[`i']
		if (tot[`i'] == 1) local s `"`first'"'
		if (tot[`i'] == 2) local s `"`last'"'
		local two ""
		local np = 0
		forvalues j = 1/3 {
			local p : piece `j' `w' of `"`s'"', nobreak
			if (`"`p'"' != "") {
				local two `"`two' "`p'""'
				local ++np
			}
		}
		if (`np' <= 1) local xl `"`xl' `=k[`i']' `two'"'
		else local xl `"`xl' `=k[`i']' `"`two'"'"'
	}
	local pm = cond(`low' < 0, 3, 0)
	twoway (rbar hi lo k if tot == 1, barwidth(.72) fcolor("`P3'") fintensity(100) lwidth(none)) ///
		(rbar hi lo k if tot == 2, barwidth(.72) fcolor("`orange'") fintensity(100) lwidth(none)) ///
		(rbar hi lo k if val < 0 & tot == 0, barwidth(.72) fcolor("`blue'") fintensity(100) lwidth(none)) ///
		(rbar hi lo k if val >= 0 & tot == 0, barwidth(.72) fcolor("`red'") fintensity(100) lwidth(none)) ///
		(scatter ylab k if val < 0 & tot == 0, msymbol(none) mlabel(lab) mlabposition(0) mlabcolor("`ink'") mlabsize(small)) ///
		(scatter ylab k if val >= 0 & tot == 0, msymbol(none) mlabel(lab) mlabposition(0) mlabcolor("`ink'") mlabsize(small)) ///
		(scatter ylab k if tot == 1, msymbol(none) mlabel(lab) mlabposition(0) mlabcolor("`ink3'") mlabsize(medsmall)) ///
		(scatter ylab k if tot == 2, msymbol(none) mlabel(lab) mlabposition(0) mlabcolor("`tc'") mlabsize(medsmall)), ///
		xlabel(`xl', labsize(`ls') noticks nogrid) xtitle("") ylabel(#5, angle(0) grid glcolor(gs14)) ytitle(`"`ytitle'"', margin(r=3)) ///
		yline(0, lcolor(gs8) lwidth(thin)) note(`"`nt'"') legend(off) title(`"`title'"', size(medium)) graphregion(color(white)) plotregion(margin(b=`pm')) xsize(8) ysize(4.4) `gopts'
}
if ("`type'" == "area") {
	quietly {
		drop if missing(val)
		gsort val -shr
		gen double x1 = sum(shr)
		gen double x0 = x1 - shr
		sum shr
		local tot = r(sum)
		gen double con = 100*val*shr/(`tot'*`mean')
	}
	local map "10 7 3 8 1 5 2 4 6 9"
	forvalues i = 1/10 {
		local q : word `i' of `map'
		local C`i' "`P`q''"
		local K`i' "`ink`q''"
	}
	local tx ""
	local m = _N
	local pl ""
	local le ""
	* the last colours for the groups with the highest index: orange for the highest of all
	forvalues i = 1/`m' {
		local j = mod(`i' - `m' + 6 + 10*ceil(`m'/10), 10) + 1
		local a = x0[`i']
		local b = x1[`i']
		local h = val[`i']
		local pl `"`pl' (scatteri 0 `a' `h' `a' `h' `b' 0 `b', recast(area) fcolor("`C`j''") fintensity(100) lcolor(white) lwidth(thin))"'
	}
	forvalues i = `m'(-1)1 {
		local s = nam[`i']
		local big = ("`gval'" == "graph" & shr[`i'] >= .07*`tot' & val[`i'] >= .1*val[`m'])
		local v "`=strtrim(string(con[`i'], "%5.1f"))'%"
		if (`big') {
			local j = mod(`i' - `m' + 6 + 10*ceil(`m'/10), 10) + 1
			local tc "`K`j''"
			local tx `"`tx' text(`=val[`i']/2' `=(x0[`i'] + x1[`i'])/2' "`v'", color("`tc'") size(small))"'
		}
		else local s = `"`s': `v'"'
		local le `"`le' `i' `"`s'"'"'
	}
	* the dashed line is explained under the graph, not among the contributions
	local pc = cond(strpos(`"`mname'"', "(%)"), "%", "")
	local mn = subinstr(`"`mname'"', " (%)", "", 1)
	if (`"`mn'"' != "" & `"`ytitle'"' == "") local ytitle = `"`mn' of each group"' + cond("`pc'" == "%", " (%)", "")
	if (substr(`"`mn'"', 1, 3) != "FGT") local mn = lower(substr(`"`mn'"', 1, 1)) + substr(`"`mn'"', 2, .)
	if (`"`mn'"' == "") local mn "mean"
	local nt `"Area of a rectangle: the contribution of the group.  Dashed line: the `mn' of the population, `=strtrim(string(`mean', "%12.1fc"))'`pc'."'
	if (`"`ltitle'"' == "") local ltitle `""Contribution" "(total = 100%)""'
	twoway `pl' (scatteri `mean' 0 `mean' `tot', recast(line) lcolor(black) lpattern(dash) lwidth(medthin)), `tx' ///
		ylabel(#5, angle(0) grid glcolor(gs14)) ytitle(`"`ytitle'"', margin(r=3)) xlabel(#5) xtitle(`"`xtitle'"') ///
		legend(order(`le') cols(1) position(3) size(small) region(lstyle(none)) symxsize(*.4) title(`ltitle', size(small))) note(`"`nt'"') ///
		title(`"`title'"', size(medium)) graphregion(color(white)) plotregion(margin(b=0 l=0)) xsize(8) ysize(4.4) `gopts'
}
if ("`type'" == "share") {
	local map "1 2 3 7 8 5 4 10 6 9"
	forvalues i = 1/10 {
		local q : word `i' of `map'
		local C`i' "`P`q''"
		local K`i' "`ink`q''"
	}
	local m = colsof(`values')
	quietly {
		drop _all
		set obs `m'
		gen k = _n
		gen double b0 = 0
	}
	local pl ""
	local lb ""
	local le ""
	forvalues i = 1/`n' {
		local j = mod(`i' - 1, 10) + 1
		quietly {
			gen double v`i' = .
			forvalues c = 1/`m' {
				replace v`i' = `values'[`i',`c'] in `c'
			}
			replace v`i' = 0 if missing(v`i')
			gen double b`i' = b`=`i'-1' + v`i'
			gen double y`i' = (b`i' + b`=`i'-1')/2 if v`i' >= 4
			gen str8 l`i' = string(v`i', "%4.0f") if v`i' >= 4
		}
		local pl `"`pl' (rbar b`=`i'-1' b`i' k, barwidth(.66) fcolor("`C`j''") fintensity(100) lcolor(white) lwidth(thin))"'
		local tc "`K`j''"
		local lb `"`lb' (scatter y`i' k, msymbol(none) mlabel(l`i') mlabposition(0) mlabcolor("`tc'") mlabsize(small))"'
	}
	forvalues i = `n'(-1)1 {
		local s : word `i' of `names'
		local le `"`le' `i' `"`s'"'"'
	}
	local xl ""
	forvalues c = 1/`m' {
		local s : word `c' of `bars'
		local xl `"`xl' `c' "`s'""'
	}
	twoway `pl' `lb', xlabel(`xl', noticks nogrid) xtitle("") ylabel(0(20)100, angle(0) grid glcolor(gs14)) ytitle(`"`ytitle'"', margin(r=3)) ///
		legend(order(`le') cols(1) position(3) size(small) region(lstyle(none)) symxsize(*.4)) ///
		title(`"`title'"', size(medium)) graphregion(color(white)) plotregion(margin(b=0 t=0)) xsize(8) ysize(4.4) `gopts'
}
if ("`type'" == "donut") {
	local map "1 2 3 4 5 6 7 8 9 10"
	forvalues i = 1/10 {
		local q : word `i' of `map'
		local C`i' "`P`q''"
		local K`i' "`ink`q''"
	}
	local ong = ("`gval'" == "graph")
	local ri = cond("`pie'" != "", 0, .56)
	local rl = cond("`pie'" != "", .66, .78)
	local m = colsof(`values')
	quietly {
		drop _all
		set obs `n'
		gen str80 nam = ""
		forvalues i = 1/`n' {
			local s : word `i' of `names'
			replace nam = `"`s'"' in `i'
		}
		local neg = 0
		forvalues c = 1/`m' {
			gen double v`c' = .
			forvalues i = 1/`n' {
				replace v`c' = `values'[`i',`c'] in `i'
			}
			count if v`c' < -1e-9 & !missing(v`c')
			local neg = `neg' + r(N)
			replace v`c' = max(v`c', 0)
			replace v`c' = 0 if missing(v`c')
			sum v`c'
			if (r(sum) > 0) replace v`c' = 100*v`c'/r(sum)
		}
		if (`m' == 1) {
			gen long ord = _n
			gsort -v1 ord
			if (`n' > 10) {
				sum v1 in 10/l
				replace v1 = r(sum) in 10
				replace nam = "Others (`=`n'-9')" in 10
				keep in 1/10
			}
		}
	}
	if (`neg' > 0) {
		di as txt "Warning : a part is negative: a ring cannot show it, no graph; use dgra(1)"
		restore
		exit
	}
	local n = _N
	local pl ""
	local tx ""
	local le ""
	local id = 0
	forvalues c = 1/`m' {
		local x0 = 2.25*(`c' - 1)
		local a0 = 0
		forvalues i = 1/`n' {
			local a1 = `a0' + 2*_pi*v`c'[`i']/100
			local k = max(2, ceil((`a1' - `a0')/.025))
			local P ""
			forvalues s = 0/`k' {
				local a = `a0' + (`a1' - `a0')*`s'/`k'
				local P "`P' `=cos(`a')' `=`x0' + sin(`a')'"
			}
			forvalues s = `k'(-1)0 {
				local a = `a0' + (`a1' - `a0')*`s'/`k'
				local P "`P' `=`ri'*cos(`a')' `=`x0' + `ri'*sin(`a')'"
			}
			local j = mod(`i' - 1, 10) + 1
			local pl `"`pl' (scatteri `P', recast(area) nodropbase fcolor("`C`j''") fintensity(100) lcolor(white) lwidth(medthin))"'
			local ++id
			if (`c' == 1) {
				local s = nam[`i']
				if (`m' == 1 & (!`ong' | v1[`i'] < 4)) local s = `"`s': `=strtrim(string(v1[`i'], "%5.1f"))'%"'
				local le `"`le' `id' `"`s'"'"'
			}
			if ((`m' > 1 | `ong') & v`c'[`i'] >= cond(`m' > 1, 7, 4)) {
				local a = (`a0' + `a1')/2
				local tc "`K`j''"
				local tx `"`tx' text(`=`rl'*cos(`a')' `=`x0' + `rl'*sin(`a')' "`=strtrim(string(v`c'[`i'], cond(`m' > 1, "%3.0f", "%5.1f")))'`=cond(`m' > 1, "", "%")'", color("`tc'") size(small))"'
			}
			local a0 = `a1'
		}
		if (`m' > 1) {
			local s : word `c' of `bars'
			local tx `"`tx' text(0 `x0' "`s'", size(medsmall))"'
		}
	}
	if (`m' == 1 & `"`center'"' != "" & "`pie'" == "") local tx `"`tx' text(0 0 `center', size(medium))"'
	local r = 2.25*(`m' - 1) + 1.04
	local lt ""
	if (`"`ltitle'"' != "" & `m' == 1) local lt `"title(`ltitle', size(small))"'
	local lg = cond(`m' == 1, "position(3) cols(1)", "position(6) rows(1)")
	if (`m' > 1 & `n' > 4) local lg "position(6) cols(4)"
	twoway `pl', `tx' legend(order(`le') `lg' size(`=cond(`m' == 1, "medsmall", "small")') region(lstyle(none)) symxsize(*.35) `lt') ///
		xlabel(none) ylabel(none) xtitle("") ytitle("") xscale(off range(-1.04 `r')) yscale(off range(-1.04 1.04)) aspectratio(`=2.08/(`r' + 1.04)') ///
		title(`"`title'"', size(medium)) graphregion(color(white)) plotregion(margin(zero) lstyle(none)) xsize(8) ysize(`=cond(`m' == 1, 4.4, 3)') `gopts'
}
if ("`type'" == "square") {
	local map "1 2 3 4 5 6 7 8 9 10"
	forvalues i = 1/10 {
		local q : word `i' of `map'
		local C`i' "`P`q''"
		local K`i' "`ink`q''"
	}
	quietly {
		drop _all
		set obs `n'
		gen str80 nam = ""
		gen double v = .
		forvalues i = 1/`n' {
			local s : word `i' of `names'
			replace nam = `"`s'"' in `i'
			replace v = `values'[`i',1] in `i'
		}
		count if v < -1e-9 & !missing(v)
		local neg = r(N)
		drop if missing(v) | v <= 1e-9
		sum v
		replace v = 100*v/r(sum)
		gen long ord = _n
		gsort -v ord
	}
	if (`neg' > 0 | _N == 0) {
		di as txt "Warning : a part is negative: squares cannot show it, no graph; use the histogram"
		restore
		exit
	}
	tempname R
	mata: st_matrix("`R'", _dasp_tmap(st_data(., "v"), 160, 80))
	local pl ""
	local tx ""
	local le ""
	local nl = 0
	forvalues i = 1/`=_N' {
		forvalues j = 1/4 {
			local b`j' = `R'[`i',`j']
		}
		local j = mod(`i' - 1, 10) + 1
		local pl `"`pl' (scatteri `b2' `b1' `b4' `b1' `b4' `b3' `b2' `b3', recast(area) nodropbase fcolor("`C`j''") fintensity(100) lcolor(white) lwidth(medthick))"'
		local s = nam[`i']
		local val "`=strtrim(string(v[`i'], "%5.1f"))'%"
		* the name on one, two or three lines, if the rectangle has the place
		local w = floor((`b3' - `b1' - 4)/1.3)
		local ln ""
		local np = 0
		if (`w' >= 5 & "`gval'" != "legend") {
			local rest = `"`s'"'
			local long = 0
			foreach u of local rest {
				if (length(`"`u'"') > `w') local long = 1
			}
			if (!`long') {
				forvalues q = 1/4 {
					local p : piece `q' `w' of `"`s'"', nobreak
					if (`"`p'"' != "") {
						local ln `"`ln' "`p'""'
						local ++np
					}
				}
			}
		}
		if (`np' > 0 & `np' < 4 & `b4' - `b2' >= 3 + 3.2*(`np' + 1)) {
			local tc "`K`j''"
			local tx `"`tx' text(`=`b4'-1.5' `=`b1'+1.5' `ln' "`val'", place(se) justification(left) color("`tc'") size(small))"'
		}
		else {
			local le `"`le' `i' `"`s': `val'"'"'
			local ++nl
		}
	}
	local lg "off"
	if (`nl' > 0) local lg `"order(`le') size(small) region(lstyle(none)) symxsize(*.35) `=cond("`gval'" == "legend", "position(3) cols(1)", "position(6) cols(3)")'"'
	if (`nl' > 0 & "`gval'" == "legend" & `"`ltitle'"' != "") local lg `"`lg' title(`ltitle', size(small))"'
	local nt ""
	if ("`gval'" != "legend" & `"`ltitle'"' != "") {
		local a1 : word 1 of `ltitle'
		local a2 : word 2 of `ltitle'
		local nt `"`a1' `a2'"'
	}
	twoway `pl', `tx' legend(`lg') xlabel(none) ylabel(none) xtitle("") ytitle("") xscale(off range(0 160)) yscale(off range(0 80)) note(`"`nt'"') ///
		title(`"`title'"', size(medium)) graphregion(color(white)) plotregion(margin(zero) lstyle(none)) xsize(8) ysize(4.4) `gopts'
}
if ("`type'" == "hbar") {
	local nc = colsof(`values')
	local w = cond(`nc' == 1, .66, .8/`nc')
	local lo 0
	local hi 0
	quietly {
		drop _all
		set obs `n'
		gen str80 nam = ""
		forvalues i = 1/`n' {
			local s : word `i' of `names'
			replace nam = `"`s'"' in `i'
		}
		forvalues c = 1/`nc' {
			gen double v`c' = `values'[_n,`c']
			sum v`c'
			local lo = min(`lo', r(min))
			local hi = max(`hi', r(max))
		}
		gen long ord = _n
		if ("`keeporder'" == "") gsort -v1 ord
		gen k = `n' + 1 - _n
		gen double z = 0
		if ("`vfmt'" == "") local vfmt = cond(max(abs(`lo'), `hi') < 1, "%9.3f", cond(max(abs(`lo'), `hi') < 1000, "%9.1f", "%15.0fc"))
		forvalues c = 1/`nc' {
			gen double k`c' = k + (`=(`nc'+1)/2' - `c')*`w'
			gen str20 lab`c' = strtrim(string(v`c', "`vfmt'")) + "`unit'" if !missing(v`c')
			gen double p`c' = cond(v`c' >= 0, v`c', .)
			gen double q`c' = cond(v`c' < 0, v`c', .)
		}
	}
	local yl ""
	forvalues i = 1/`n' {
		local s = nam[`i']
		local two ""
		local np = 0
		forvalues j = 1/3 {
			local p : piece `j' 26 of `"`s'"', nobreak
			if (`"`p'"' != "") {
				local two `"`two' "`p'""'
				local ++np
			}
		}
		if (`np' <= 1) local yl `"`yl' `=k[`i']' `two'"'
		else local yl `"`yl' `=k[`i']' `"`two'"'"'
	}
	* one bar for each variable, then its values; the legend gives the names of the variables
	local pl ""
	local lb ""
	local le ""
	local ls = cond(`nc' <= 2, "small", "vsmall")
	forvalues c = 1/`nc' {
		local pl `"`pl' (rbar z v`c' k`c', horizontal barwidth(`=`w'*cond(`nc' == 1, 1, .94)') fcolor("`P`c''") fintensity(100) lwidth(none))"'
		local lb `"`lb' (scatter k`c' p`c', msymbol(none) mlabel(lab`c') mlabposition(3) mlabgap(1) mlabcolor("`ink'") mlabsize(`ls')) (scatter k`c' q`c', msymbol(none) mlabel(lab`c') mlabposition(9) mlabgap(1) mlabcolor("`ink'") mlabsize(`ls'))"'
		local s : word `c' of `bars'
		local le `"`le' `c' `"`s'"'"'
	}
	local lg "off"
	if (`nc' > 1) local lg `"order(`le') position(6) rows(1) size(small) region(lstyle(none)) symxsize(*.35)"'
	local x1 = `hi' + .1*(`hi' - `lo')
	local x0 = cond(`lo' < 0, `lo' - .1*(`hi' - `lo'), 0)
	local ys = min(8, max(3.4, 1.4 + .4*(`nc' > 1) + (.22 + .2*`nc')*`n'))
	twoway `pl' `lb', ylabel(`yl', angle(0) labsize(small) noticks nogrid) ytitle("") xlabel(#6, grid glcolor(gs14) format(`=cond(max(abs(`x0'), abs(`x1')) < 1, "%5.2f", "%9.0g")')) xscale(range(`x0' `x1')) xtitle(`"`xtitle'"') ///
		xline(0, lcolor(gs8) lwidth(thin)) legend(`lg') title(`"`title'"', size(medium)) graphregion(color(white)) xsize(8) ///
		ysize(`ys') scale(`=min(1, max(.72, 4.4/`ys'))') `gopts'
}
if (`"`sgra'"' != "") graph save `"`sgra'"', replace
if (`"`egra'"' != "") quietly graph export `"`egra'"', replace
if (`"`egra'"' != "") di as txt `"(graph written to `egra')"'
restore
end

* the squarified layout: the areas in decreasing order, in a box of width W and height H
version 15
mata:
real matrix _dasp_tmap(real colvector a0, real scalar W, real scalar H)
{
	real matrix R
	real colvector a
	real scalar i, j, n, x, y, w, h, s, best, r, side, k, t, p
	n = rows(a0); R = J(n, 4, .); a = a0 * (W * H / sum(a0)); x = 0; y = H; w = W; h = H; i = 1
	while (i <= n) {
		side = min((w, h)); best = .; j = i
		for (k = i; k <= n; k++) {
			s = sum(a[|i \ k|]); t = s / side
			r = max((t * t :/ a[|i \ k|]) \ (a[|i \ k|] :/ (t * t)))
			if (r <= best) {
				best = r; j = k
			}
			else break
		}
		s = sum(a[|i \ j|]); t = s / side; p = 0
		for (k = i; k <= j; k++) {
			if (w >= h) R[k, .] = (x, y - p - a[k] / t, x + t, y - p)
			else R[k, .] = (x + p, y - t, x + p + a[k] / t, y)
			p = p + a[k] / t
		}
		if (w >= h) {
			x = x + t; w = w - t
		}
		else {
			y = y - t; h = h - t
		}
		i = j + 1
	}
	return(R)
}
end
