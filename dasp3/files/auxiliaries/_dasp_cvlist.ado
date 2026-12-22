*! _dasp_cvlist: the table of the points of the curves, for the option lres(1) (DASP 3.10)
*! _dasp_cvlist yvars, x(var) [low(vars) upp(vars) level(#)]     one row for each point; the labels of the variables are the titles
*! _dasp_cvlist dif, x(var) ste(var) low(var) upp(var)            a difference of two curves, with its standard error
capture program drop _dasp_cvlist
program define _dasp_cvlist
version 15
syntax varlist(numeric), X(varname) [LOw(varlist) UPp(varlist) STE(varname) LEVel(string) DEC(string)]
if ("`level'" == "") local level 95
local K : word count `varlist'
local m 0
foreach v of local varlist {
	qui summarize `v'
	if (r(N) > 0) local m = max(`m', abs(r(max)), abs(r(min)))
}
if ("`dec'" == "") local dec = cond(`m' >= 1000, 2, cond(`m' > 0 & `m' < .01, min(12, 4 - floor(log10(`m'))), 4))
local f %`=max(12, `dec' + 4)'.`dec'f
local xt : variable label `x'
local nl : word count `low'
local nu : word count `upp'
local c = 1 + (`nl' > 0) + (`nu' > 0) + ("`ste'" != "")          // the columns of one curve
local by = cond(`c' == 1, 5, 2)                                    // the curves of one table
forvalues b = 1(`by')`K' {
	local e = min(`b' + `by' - 1, `K')
	_dasp_tab new, col(`=(`e' - `b' + 1)*`c' + 1') level(`level')
	local fm .
	local ov ""
	local ti ""
	forvalues k = `b'/`e' {
		local v : word `k' of `varlist'
		local l : variable label `v'
		if (`"`l'"' == "") local l "`v'"
		if (`c' == 1) local ti `"`ti' `"`l'"'"'
		else {
			local ov `"`ov' `"`l'"' `c'"'
			local ti `"`ti' "`=cond("`ste'" != "", "Difference", "Estimate")'""'
			if ("`ste'" != "") local ti `"`ti' "STE""'
			if (`nl') local ti `"`ti' "LB""'
			if (`nu') local ti `"`ti' "UB""'
		}
		forvalues i = 1/`c' {
			local fm `fm' `f'
		}
	}
	_dasp_tab numfmt `fm'
	if (`c' > 1 & "`ste'" == "") _dasp_tab over "" `ov'
	_dasp_tab titles "`xt'" `ti'
	forvalues i = 1/`=_N' {
		local cells ""
		forvalues k = `b'/`e' {
			local cells "`cells' `=`:word `k' of `varlist''[`i']'"
			if ("`ste'" != "") local cells "`cells' `=`ste'[`i']'"
			if (`nl') local cells "`cells' `=`:word `k' of `low''[`i']'"
			if (`nu') local cells "`cells' `=`:word `k' of `upp''[`i']'"
		}
		local nm = strtrim(string(`x'[`i'], "%10.0g"))
		if (substr("`nm'", 1, 1) == ".") local nm "0`nm'"
		_dasp_tab row "`nm'" `cells'
	}
	_dasp_tab sep, bot
}
end
