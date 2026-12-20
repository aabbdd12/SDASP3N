*! _dasp_gind: draws the estimates and their confidence intervals, one line for each group (DASP 3.10)
*! the data in memory: nam (the name), kind (0 title, 1 group, 2 population), sec (1, 2... : the variables of groups), e1 l1 u1 e2 l2 u2 ... (the estimate and the bounds of each series)
*! ns(# of series) series("a" "b") iname(name of the index) fac(#: the factor, 100 for %) level(#) conf(ts|lb|ub) draw(0|1) sres(file) sgra(file) egra(file) gcol() keeporder novalues, and the options of twoway
*! positive: an index that cannot be negative; its interval is cut at 0, and the axis does not go below 0
*! type(ci), the default: a point and its interval; type(hbar), type(bar): horizontal or vertical bars, with interval the confidence intervals too; zero: the estimates are differences
*! one series: a colour for each variable of groups, and the population in black; with several variables, the names have this colour too, a little darker; several series: a colour for each series
capture program drop _dasp_gind
program define _dasp_gind
version 15
syntax [, NS(int 1) SERies(string asis) INAME(string) FAC(real 1) LEVel(string) CONF(string) DRAW(int 1) SGRA(string) EGRA(string) SRES(string) GCOL(string) KEEPorder noVALues TYPE(string) ZERO INTErval POSitive *]
if (!`draw') exit
if ("`level'" == "") local level 95
if ("`type'" == "") local type ci
_dasp_gcol `gcol'
local gn "`r(name)'"
local gk = r(intensity)
forvalues s = 1/10 {
	local B`s' "`r(c`s')'"
}
* the point is darker than its interval
forvalues s = 1/10 {
	local L`s' "`r(c`s')'"
}
if ("`gn'" == "soft") _dasp_gcol vivid `gk'
forvalues s = 1/10 {
	local P`s' "`r(c`s')'"
}
if ("`gn'" != "soft") {
	_dasp_gcol `gn' `=max(1, round(.5*`gk'))'
	forvalues s = 1/10 {
		local L`s' "`r(c`s')'"
	}
}
if (`ns' == 1 & "`gn'" == "gray") {
	* the second grey is too light for a thin line
	foreach z in B L P {
		local z2 "``z'2'"
		local `z'2 "``z'3'"
		local `z'3 "`z2'"
	}
}
local L0 "70 70 70"
local P0 "0 0 0"
quietly {
	gen long ord_ = _n
	gen byte t_ = kind != 0
	replace sec = . if kind == 2
	egen b_ = group(sec)
	replace b_ = cond(`ns' > 1 | missing(b_), 1, 1 + mod(b_ - 1, 10))
	if (`ns' == 1) replace b_ = 0 if kind == 2
	levelsof b_ if kind != 0, local(bs)
	local hi .
	local lo .
	forvalues s = 1/`ns' {
		foreach v in e l u {
			replace `v'`s' = `fac'*`v'`s'
			if ("`positive'" != "") replace `v'`s' = 0 if `v'`s' < 0
			sum `v'`s'
			local hi = max(`hi', r(max))
			local lo = min(`lo', r(min))
		}
	}
	if ("`keeporder'" != "") sort sec t_ ord_
	else {
		gen double s_ = -e1
		if (`ns' > 1) replace s_ = -e2 if missing(s_)
		sort sec t_ s_ ord_
	}
	local secs ""
	if ("`type'" == "bar") {
		* the names of the variables of groups go in the legend
		local nb : word count `bs'
		if (`ns' == 1 & `nb' > 1 + (`:list posof "0" in bs' > 0)) {
			forvalues i = 1/`=_N' {
				if (kind[`i'] == 0) local secs `"`secs' "`=nam[`i']'""'
			}
		}
		drop if kind == 0
	}
	* the place of each line; the population is a little apart
	gen double k = .
	local y 0
	forvalues i = `=_N'(-1)1 {
		local y = `y' + cond(kind[`i'] == 0, .8, 1)
		replace k = `y' in `i'
		if (kind[`i'] == 2 & `i' > 1) local y = `y' + .4
	}
	local amx = max(abs(`lo'), abs(`hi'))
	local fmt = cond(`fac' == 100, "%5.1f", cond(`amx' < 2, "%6.3f", cond(`amx' < 1000, "%8.1f", "%15.0fc")))
	local w = cond(`ns' == 1, 0, cond(`ns' == 2, .3, .72/(`ns' - 1)))
	local one 0
	forvalues s = 1/`ns' {
		gen double k`s' = k + `w'*((`ns' + 1)/2 - `s')
		* a one-sided interval has no other bound: an arrow, which goes a little beyond the estimate
		gen byte w`s' = cond(missing(e`s') | (missing(l`s') & missing(u`s')), 0, cond(missing(u`s'), 1, cond(missing(l`s'), 2, 3)))
		gen double a`s' = cond(missing(l`s'), e`s' - (w`s' == 2)*.09*(`hi' - `lo'), l`s')
		gen double b`s' = cond(missing(u`s'), e`s' + (w`s' == 1)*.09*(`hi' - `lo'), u`s')
		if ("`positive'" != "") replace a`s' = 0 if a`s' < 0
		count if inlist(w`s', 1, 2)
		local one = `one' + r(N)
		gen str20 t`s' = strtrim(string(e`s', "`fmt'")) if !missing(e`s')
	}
	count if kind == 2
	local np = r(N)
	local pn "the population"
	if (`np' == 1) {
		if (nam[_N] != "Population") local pn = nam[_N]
	}
}
if ("`type'" != "ci") {
	_dasp_gindb, type(`type') ns(`ns') series(`series') iname(`"`iname'"') secs(`secs') level(`level') fmt(`fmt') lo(`lo') hi(`hi') gk(`gk') p(`"`P1'|`P2'|`P3'|`P4'|`P5'|`P6'|`P7'|`P8'|`P9'|`P10'"') c(`"`B1'|`B2'|`B3'|`B4'|`B5'|`B6'|`B7'|`B8'|`B9'|`B10'"') `values' `interval' `options'
	if (`"`sgra'"' != "") graph save `"`sgra'"', replace
	if (`"`egra'"' != "") {
		quietly graph export `"`egra'"', replace
		di as txt `"(graph written to `egra')"'
	}
	exit
}
* the names: with several variables of groups, they have the colour of their variable
local nb : word count `bs'
local cn = (`ns' == 1 & `nb' > 1 + (`:list posof "0" in bs' > 0))
local yl ""
forvalues i = 1/`=_N' {
	local b = cond(`cn', b_[`i'], 1)
	local z = nam[`i']
	local two ""
	local m 0
	forvalues j = 1/3 {
		local p : piece `j' 28 of `"`z'"', nobreak
		if (`"`p'"' != "") {
			if (kind[`i'] != 1) local p "{bf:`p'}"
			local two `"`two' "`p'""'
			local ++m
		}
	}
	if (`m' <= 1) local yl`b' `"`yl`b'' `=k[`i']' `two'"'
	else local y`=cond(`cn', "m", "l")'`b' `"`y`=cond(`cn', "m", "l")'`b'' `=k[`i']' `"`two'"'"'
}
_dasp_ginda y `cn' `"`bs'"' `"`P1'|`P2'|`P3'|`P4'|`P5'|`P6'|`P7'|`P8'|`P9'|`P10'"' `"angle(0) labsize(small) noticks nogrid"' `"`yl0'"' `"`yl1'"' `"`yl2'"' `"`yl3'"' `"`yl4'"' `"`yl5'"' `"`yl6'"' `"`yl7'"' `"`yl8'"' `"`yl9'"' `"`yl10'"' `"`ym0'"' `"`ym1'"' `"`ym2'"' `"`ym3'"' `"`ym4'"' `"`ym5'"' `"`ym6'"' `"`ym7'"' `"`ym8'"' `"`ym9'"' `"`ym10'"'
local yl `"`r(opt)'"'
local g1 ""
local g2 ""
local g3 ""
local g4 ""
local ln ""
local le ""
local sy "O D T S"
local ms = cond(`ns' <= 2, "medlarge", "medium")
local lw = cond(`ns' <= 2, "thick", "medthick")
forvalues s = 1/`ns' {
	foreach b of local bs {
		local c = cond(`ns' > 1, `s', `b')
		local g1 `"`g1' (rspike a`s' b`s' k`s' if w`s' == 3 & b_ == `b', horizontal lcolor("`L`c''") lwidth(`lw'))"'
		if (`one') {
			local ar `"lcolor("`L`c''") mcolor("`L`c''") lwidth(`lw') msize(medlarge) mlwidth(medthick)"'
			local pi `"msymbol(pipe) msize(large) mlwidth(`lw') mcolor("`L`c''")"'
			local g4 `"`g4' (pcarrow k`s' a`s' k`s' b`s' if w`s' == 1 & b_ == `b', `ar') (pcarrow k`s' b`s' k`s' a`s' if w`s' == 2 & b_ == `b', `ar') (scatter k`s' a`s' if w`s' == 1 & b_ == `b', `pi') (scatter k`s' b`s' if w`s' == 2 & b_ == `b', `pi')"'
		}
		local g2 `"`g2' (scatter k`s' e`s' if b_ == `b', msymbol(`:word `s' of `sy'') msize(`ms') mcolor("`P`c''"))"'
	}
	if ("`values'" == "") local g3 `"`g3' (scatter k`s' b`s', msymbol(none) mlabel(t`s') mlabposition(3) mlabgap(1.2) mlabsize(`=cond(`ns' <= 2, "small", "vsmall")') mlabcolor("45 45 45"))"'
	local z : word `s' of `series'
	local le `"`le' `=`ns' + 4*`ns'*(`one' > 0) + `s'' `"`z'"'"'
	if (`np' == 1) {
		quietly sum e`s' if kind == 2
		if (r(N) == 1) local ln `"`ln' xline(`r(mean)', lcolor("`L`=cond(`ns' > 1, `s', 0)''") lpattern(dash) lwidth(medthin))"'
	}
}
local lg "off"
if (`ns' > 1) local lg `"order(`le') position(6) rows(1) size(small) region(lstyle(none))"'
local nt "Interval: the `level'% confidence interval."
if ("`conf'" == "lb") local nt "One-sided `level'% confidence interval: a lower bound, and no upper bound (arrow)."
if ("`conf'" == "ub") local nt "One-sided `level'% confidence interval: an upper bound, and no lower bound (arrow)."
local nt `""`nt'""'
if (`"`ln'"' != "") {
	local dl "Dashed line`=cond(`ns' > 1, "s", "")': `pn'."
	if (`one') local nt `"`nt' "`dl'""'
	else local nt `""Interval: the `level'% confidence interval.  `dl'""'
}
quietly sum k
local top = r(max) + .6
local ys = min(9, max(3.4, 1.5 + .35*(`ns' > 1) + (.28 + .1*`ns')*`top'))
if ("`zero'" != "") local ln `"xline(0, lcolor(gs6) lwidth(thin)) `ln'"'
twoway `g1' `g4' `g2' `g3', `ln' `yl' ytitle("") yscale(range(.4 `top')) xlabel(#7, grid glcolor(gs14) format(`=cond(`amx' >= 1000, "%15.0fc", cond(`amx' < 2, cond(`hi' - `lo' < .06, "%5.3f", "%5.2f"), "%9.0g"))')) ///
	xscale(range(`lo' `=`hi' + (.09 + .09*(`one' > 0))*(`hi' - `lo')')) xtitle(`"`iname'"') legend(`lg') note(`nt') graphregion(color(white) margin(r=5)) xsize(8) ysize(`ys') scale(`=min(1.35, max(.7, 4.6/`ys'))') `options'
if (`"`sgra'"' != "") graph save `"`sgra'"', replace
if (`"`egra'"' != "") {
	quietly graph export `"`egra'"', replace
	di as txt `"(graph written to `egra')"'
}
end

* the bars: hbar, from the top to the bottom; bar, from the left to the right. One series with positive and negative values: two colours
capture program drop _dasp_gindb
program define _dasp_gindb
version 15
syntax , TYPE(string) NS(int) FMT(string) LO(string) HI(string) GK(string) C(string asis) P(string asis) [SERies(string asis) SECS(string asis) INAME(string) LEVel(string) noVALues INTErval *]
local c `c'
local pal `p'
forvalues j = 1/10 {
	gettoken c`j' c : c, parse("|")
	gettoken bar c : c, parse("|")
}
local v = ("`type'" == "bar")
local ink "45 45 45"
quietly {
	sum k
	local top = r(max)
	if (`v') {
		replace k = `top' + 1 - k
		sum k
		replace k = k - r(min) + 1
		sum k
		local top = r(max)
	}
	gen double z_ = 0
	local lo = min(0, `lo')
	local hi = max(0, `hi')
	if ("`interval'" == "") {
		local lo 0
		local hi 0
		forvalues s = 1/`ns' {
			sum e`s'
			local lo = min(`lo', r(min))
			local hi = max(`hi', r(max))
		}
	}
	local w = cond(`ns' == 1, .68, .8/`ns')
	local sg = cond(`v', -1, 1)
	count if kind == 2
	local np = r(N)
	count if e1 < 0
	local neg = r(N)
	forvalues s = 1/`ns' {
		replace k`s' = k + `sg'*`w'*((`ns' + 1)/2 - `s')
		gen double p`s' = cond("`interval'" != "" & !missing(u`s'), max(u`s', 0), max(e`s', 0)) if e`s' >= 0
		gen double q`s' = cond("`interval'" != "" & !missing(l`s'), min(l`s', 0), min(e`s', 0)) if e`s' < 0
	}
}
local hz = cond(`v', "", "horizontal")
local g1 ""
local g2 ""
local g3 ""
local le ""
local ls = cond(`ns' <= 2, "small", "vsmall")
local n 0
local bw = `w'*cond(`ns' == 1, 1, .94)
forvalues s = 1/`ns' {
	if (`ns' == 1) {
		local o "fintensity(100) lwidth(none)"
		if (`neg') local g1 `"(rbar z_ e1 k1 if e1 >= 0 & b_ != 0, `hz' barwidth(`bw') fcolor("`c1'") `o') (rbar z_ e1 k1 if e1 < 0 & b_ != 0, `hz' barwidth(`bw') fcolor("`c2'") `o')"'
		else {
			quietly levelsof b_ if b_ > 0 & kind != 0, local(bs)
			foreach b of local bs {
				local g1 `"`g1' (rbar z_ e1 k1 if b_ == `b', `hz' barwidth(`bw') fcolor("`c`b''") `o')"'
				local y : word `b' of `secs'
				if (`"`y'"' != "") local le `"`le' `:list posof "`b'" in bs' `"`y'"'"'
			}
		}
		if (`np') local g1 `"`g1' (rbar z_ e1 k1 if b_ == 0, `hz' barwidth(`bw') fcolor("70 70 70") `o')"'
	}
	else {
		local g1 `"`g1' (rbar z_ e`s' k`s', `hz' barwidth(`bw') fcolor("`c`s''") fintensity(100) lwidth(none))"'
		local y : word `s' of `series'
		local le `"`le' `s' `"`y'"'"'
	}
	if ("`interval'" != "") local g2 `"`g2' (rcap l`s' u`s' k`s', `hz' lcolor("`ink'") lwidth(thin) msize(vsmall))"'
	if ("`values'" == "") {
		if (`v') local g3 `"`g3' (scatter p`s' k`s', msymbol(none) mlabel(t`s') mlabposition(12) mlabgap(.8) mlabsize(`ls') mlabcolor("`ink'")) (scatter q`s' k`s', msymbol(none) mlabel(t`s') mlabposition(6) mlabgap(.8) mlabsize(`ls') mlabcolor("`ink'"))"'
		else     local g3 `"`g3' (scatter k`s' p`s', msymbol(none) mlabel(t`s') mlabposition(3) mlabgap(1) mlabsize(`ls') mlabcolor("`ink'")) (scatter k`s' q`s', msymbol(none) mlabel(t`s') mlabposition(9) mlabgap(1) mlabsize(`ls') mlabcolor("`ink'"))"'
	}
}
* the names
local nn = _N
local wd = cond(`v', max(6, min(22, floor(92/`nn'))), 28)
local sl = (`v' & `nn' > 12)
* a word longer than its place: the names are slanted, and no word is cut
if (`v') {
	forvalues i = 1/`nn' {
		local x = nam[`i']
		foreach p of local x {
			if (strlen(`"`p'"') > `wd') local sl 1
		}
	}
}
local nl ""
quietly levelsof b_ if kind != 0, local(bs)
local nb : word count `bs'
local cn = (`ns' == 1 & `neg' == 0 & `nb' > 1 + (`:list posof "0" in bs' > 0))
forvalues i = 1/`nn' {
	local b = cond(`cn', b_[`i'], 1)
	local x = nam[`i']
	local two ""
	local m 0
	if (`sl') {
		local p = cond(strlen(`"`x'"') > 28, strtrim(substr(`"`x'"', 1, 26)) + "...", `"`x'"')
		if (kind[`i'] == 2) local p "{bf:`p'}"
		local two `""`p'""'
	}
	else {
		forvalues j = 1/`=cond(`v', 5, 3)' {
			local p : piece `j' `wd' of `"`x'"'`=cond(`v', "", ", nobreak")'
			if (`"`p'"' != "") {
				if (kind[`i'] != 1) local p "{bf:`p'}"
				local two `"`two' "`p'""'
				local ++m
			}
		}
	}
	if (`m' <= 1) local nl`b' `"`nl`b'' `=k[`i']' `two'"'
	else local n`=cond(`cn', "m", "l")'`b' `"`n`=cond(`cn', "m", "l")'`b'' `=k[`i']' `"`two'"'"'
}
_dasp_ginda `=cond(`v', "x", "y")' `cn' `"`bs'"' `"`pal'"' `"angle(`=cond(`sl', 45, 0)') labsize(small) noticks nogrid"' `"`nl0'"' `"`nl1'"' `"`nl2'"' `"`nl3'"' `"`nl4'"' `"`nl5'"' `"`nl6'"' `"`nl7'"' `"`nl8'"' `"`nl9'"' `"`nl10'"' `"`nm0'"' `"`nm1'"' `"`nm2'"' `"`nm3'"' `"`nm4'"' `"`nm5'"' `"`nm6'"' `"`nm7'"' `"`nm8'"' `"`nm9'"' `"`nm10'"'
local nl `"`r(opt)'"'
local lg "off"
if (`"`le'"' != "") local lg `"order(`le') position(6) rows(1) size(small) symxsize(*.35) region(lstyle(none))"'
local nt ""
if ("`interval'" != "") local nt "Interval: the `level'% confidence interval."
* the numbers of the axis: without a negative estimate, they begin at 0, even if an interval goes a little below
local d = .1*(`hi' - `lo')
local a0 = cond(`neg' == 0 & `lo' > -.08*`hi', 0, `lo')
if (`ns' > 1) {
	forvalues s = 2/`ns' {
		quietly count if e`s' < 0
		if (r(N) > 0) local a0 = `lo'
	}
}
_natscale `a0' `hi' 6
local tk "`r(min)'(`r(delta)')`r(max)'"
local r "range(`=`lo' - cond(`lo' < 0, `d', 0)' `=`hi' + cond(`hi' > 0, `d', 0)')"
local am = max(abs(`lo'), abs(`hi'))
local af = cond(`am' >= 1000, "%15.0fc", cond(`am' < 2, cond(`hi' - `lo' < .06, "%5.3f", "%5.2f"), "%9.0g"))
* without a negative value, the bars stand on the axis
local pm = cond(`lo' < 0, "", cond(`v', "plotregion(margin(b=0))", "plotregion(margin(l=0))"))
if (`v') twoway `g1' `g2' `g3', yline(0, lcolor(gs6) lwidth(thin)) `nl' xtitle("") xscale(range(.4 `=`top' + .6')) ///
	ylabel(`tk', angle(0) grid glcolor(gs14) format(`af')) yscale(`r') ytitle(`"`iname'"') legend(`lg') note("`nt'") graphregion(color(white) margin(r=4)) xsize(8) ysize(4.8) `pm' `options'
else {
	local ys = min(9, max(3.4, 1.4 + .35*(`ns' > 1) + (.2 + .18*`ns')*(`top' + .6)))
	twoway `g1' `g2' `g3', xline(0, lcolor(gs6) lwidth(thin)) `nl' ytitle("") yscale(range(.4 `=`top' + .6')) ///
		xlabel(`tk', grid glcolor(gs14) format(`af')) xscale(`r') xtitle(`"`iname'"') legend(`lg') note("`nt'") graphregion(color(white) margin(r=5)) xsize(8) ysize(`ys') scale(`=min(1.35, max(.7, 4.6/`ys'))') `pm' `options'
}
end

* the options of the axis of the names: one for each colour (0: the population, 1 to 10: the variables of groups)
* first the names on one line, then the names on several lines: in the other order, Stata loses the colour of the next name
capture program drop _dasp_ginda
program define _dasp_ginda, rclass
version 15
args ax cn bs pal o
if (!`cn') {
	return local opt `"`ax'label(`7', `o')"'
	exit
}
forvalues j = 1/10 {
	gettoken c pal : pal, parse("|")
	gettoken bar pal : pal, parse("|")
	local c`j' ""
	* a little darker than the point, to be read easily
	foreach q of local c {
		local c`j' "`c`j'' `=round(.78*`q')'"
	}
}
local c0 "0 0 0"
local opt ""
foreach m in 6 17 {
	foreach b of local bs {
		local i = `b' + `m'
		if (`"``i''"' != "") local opt `"`opt' `ax'label(``i'', `=cond(`"`opt'"' == "", "", "add custom")' labcolor("`c`b''") `o')"'
	}
}
return local opt `"`opt'"'
end
