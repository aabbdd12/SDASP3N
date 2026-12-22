*! decgraph: the graphs of the decompositions of DASP, for any results in memory (DASP 3.10)
*! decgraph hist|square|pie|ring|waterfall|area|bars varlist [if] [in], names(varname) [options]
*! Programmed by Dr. Araar Abdelkrim, Universite Laval
capture program drop decgraph
program define decgraph, rclass
version 15
* the estimates of the user (e()) are put aside: given back at the end, unless the command leaves its own; the tables drawn are kept for e()
local _full0 `"`0'"'
tempname _ue
_estimates hold `_ue', restore nullok
global dasp_hold "`_ue'"
gettoken type 0 : 0, parse(" ,")
local type = lower(`"`type'"')
local ok 0
foreach t in hist square pie ring waterfall area bars {
	if (`"`type'"' == substr("`t'", 1, max(3, length(`"`type'"')))) {
		local type "`t'"
		local ok 1
	}
}
if (!`ok') {
	di as err "the type of the graph comes first: hist, square, pie, ring, waterfall, area or bars"
	exit 198
}
syntax varlist(numeric) [if] [in], NAMes(varname) [CENTER(string asis) GVAL(string) START(real 0) FIRST(string) LAST(string) SORT KEEPorder SHAres(varname numeric) ///
	YTItle(string) XTItle(string) TITle(string) SGRA(string) EGRA(string) *]
if (!inlist("`gval'", "", "legend", "graph")) {
	di as err "gval() must be legend or graph: where the values are written"
	exit 198
}
local nv : word count `varlist'
if (!inlist("`type'", "bars", "ring", "pie", "hist") & `nv' > 1) {
	di as err "`type': give one variable"
	exit 103
}
if ("`type'" == "area" & "`shares'" == "") {
	di as err "option shares() is required: the share of each group in the population"
	exit 198
}
if ("`type'" == "hist" & `nv' > 4) {
	di as err "hist: 4 variables at most"
	exit 103
}
marksample touse, novarlist
quietly {
	foreach v of local varlist {
		replace `touse' = 0 if missing(`v')
	}
	if ("`shares'" != "") replace `touse' = 0 if missing(`shares')
	count if `touse'
}
local n = r(N)
if (`n' == 0) error 2000
if (`n' > 60) {
	di as err "`n' observations: one observation is one part of the graph (60 at most); use collapse first"
	exit 198
}
tempname V S
matrix `V' = J(`n', `nv', 0)
matrix `S' = J(1, `n', 0)
local nm ""
local i = 0
forvalues o = 1/`=_N' {
	if (`touse'[`o']) {
		local ++i
		local c = 0
		foreach v of local varlist {
			local ++c
			matrix `V'[`i',`c'] = `v'[`o']
		}
		if ("`shares'" != "") matrix `S'[1,`i'] = `shares'[`o']
		capture confirm string variable `names'
		if (!_rc) local s = `names'[`o']
		else {
			local s : label (`names') `=`names'[`o']'
		}
		local nm `"`nm' "`s'""'
	}
}
* the names of the bars, or of the rings: the labels of the variables
local bn ""
foreach v of local varlist {
	local s : variable label `v'
	if (`"`s'"' == "") local s "`v'"
	local bn `"`bn' "`s'""'
}
local com `"names(`nm') ytitle(`"`ytitle'"') xtitle(`"`xtitle'"') title(`"`title'"') sgra(`"`sgra'"') egra(`"`egra'"') gopts(`options')"'
if ("`type'" == "square") _dasp_gdec square, values(`V') gval(`gval') `com'
if ("`type'" == "hist") _dasp_gdec hbar, values(`V') bars(`bn') `keeporder' `com'
if ("`type'" == "pie") _dasp_gdec donut, pie values(`V') bars(`bn') gval(`gval') `com'
if ("`type'" == "ring") _dasp_gdec donut, values(`V') bars(`bn') center(`center') gval(`gval') `com'
if ("`type'" == "bars") {
	forvalues c = 1/`nv' {
		local t = 0
		forvalues i = 1/`n' {
			local t = `t' + `V'[`i',`c']
			if (`V'[`i',`c'] < 0) {
				di as err "bars: a part is negative"
				exit 411
			}
		}
		forvalues i = 1/`n' {
			matrix `V'[`i',`c'] = 100*`V'[`i',`c']/`t'
		}
	}
	if (`"`ytitle'"' == "") local com : subinstr local com `"ytitle(`""')"' `"ytitle("Share (%)")"'
	_dasp_gdec share, values(`V') bars(`bn') `com'
}
if ("`type'" == "waterfall") {
	matrix `V' = `V''
	local t = `start'
	forvalues i = 1/`n' {
		local t = `t' + `V'[1,`i']
	}
	if (`"`first'"' == "") local first "Start"
	if (`"`last'"' == "") local last "Total"
	_dasp_gdec fall, values(`V') start(`start') end(`t') first(`"`first'"') last(`"`last'"') `sort' `com'
	return scalar end = `t'
}
if ("`type'" == "area") {
	matrix `V' = `V''
	local a = 0
	local b = 0
	forvalues i = 1/`n' {
		local a = `a' + `V'[1,`i']*`S'[1,`i']
		local b = `b' + `S'[1,`i']
	}
	_dasp_gdec area, values(`V') shares(`S') mean(`=`a'/`b'') gval(`gval') `com'
	return scalar mean = `a'/`b'
}
return scalar N = `n'
end
