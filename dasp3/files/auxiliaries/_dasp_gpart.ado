*! _dasp_gpart: the graph of the parts of a decomposition, types 1 to 4 of dgra() (DASP 3.10)
*! the parts are in the variable rel (1 for 100%), one line of step: 1, 1+step...; share(): a second series for the histogram, for example the share of the income
*! extra("name" value): one more part; iname() value(): the two lines in the middle of the ring; histonly: the values as they are, not in %
capture program drop _dasp_gpart
program define _dasp_gpart
version 15
syntax, TYPE(int) N(int) REL(varname) NAMES(varname) [GVAL(string) STEP(int 1) SHARE(varname) SNAME(string) INAME(string) VALUE(string) EXTRA(string asis) HISTonly XT(string) VFMT(string) *]
tempname D S
local m = `n' + (`"`extra'"' != "")
matrix `D' = J(`m', 1, 0)
matrix `S' = J(`m', 1, .)
local f = cond("`histonly'" == "", 100, 1)
local nm ""
forvalues k = 1/`n' {
	local i = (`k' - 1)*`step' + 1
	matrix `D'[`k', 1] = `f'*`rel'[`i']
	if ("`share'" != "") matrix `S'[`k', 1] = 100*`share'[`i']
	local z = strtrim(regexr(`names'[`i'], "^ *[0-9]+: ", ""))
	if (`"`z'"' == "Constant" & `D'[`k', 1] == 0) local cst `k'
	local nm `"`nm' `"`z'"'"'
}
* a constant that adds nothing is not drawn
if ("`cst'" == "1" & `m' > 1) {
	matrix `D' = `D'[2..`m', 1]
	matrix `S' = `S'[2..`m', 1]
	gettoken z nm : nm
	local m = `m' - 1
}
if (`"`extra'"' != "") {
	gettoken z extra : extra
	matrix `D'[`m', 1] = `f'*(`extra')
	local nm `"`nm' `"`z'"'"'
}
if ("`histonly'" != "") {
	_dasp_gdec hbar, values(`D') names(`nm') vfmt("`vfmt'") xtitle(`"`xt'"') `options'
	exit
}
local tt `"ltitle("Contribution" "(total = 100%)")"'
if (`type' == 1) {
	if ("`share'" == "") _dasp_gdec hbar, values(`D') names(`nm') unit("%") vfmt("%5.1f") xtitle("Contribution (total = 100%)") `options'
	else {
		matrix `D' = `D', `S'
		_dasp_gdec hbar, values(`D') names(`nm') bars("Contribution to the index" `"`sname'"') unit("%") vfmt("%5.1f") xtitle("% (the total of each series is 100%)") `options'
	}
}
if (`type' == 2) _dasp_gdec square, gval(`gval') values(`D') names(`nm') `tt' `options'
if (`type' == 3) _dasp_gdec donut, pie gval(`gval') values(`D') names(`nm') `tt' `options'
if (`type' == 4) _dasp_gdec donut, gval(`gval') values(`D') names(`nm') `tt' center(`"`iname'"' "`value'") `options'
end
