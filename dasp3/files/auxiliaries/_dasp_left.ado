*! _dasp_left names: leaves out (drops) the observations with a missing value in one of these variables, or in the weight, the stratum or the sampling unit
*! of the survey design, with a warning (DASP 3.10). Call it after preserve. A name that is not a variable (a number) is ignored.
*! _dasp_left names, count: only counts them, in r(N); nothing is dropped, no message
*! _dasp_left names, dist(#): the warning names the distribution
capture program drop _dasp_left
program define _dasp_left, rclass
version 9.2
syntax [anything] [, COUNT DIST(string)]
tempvar out
qui gen byte `out' = 0
qui svyset
local design `"`r(wvar)' `r(strata1)' `r(su1)' `r(fpc1)'"'
foreach v of local design {
	capture confirm variable `v', exact
	if (!_rc) qui replace `out' = 1 if missing(`v')
}
foreach v of local anything {
	capture confirm variable `v'
	if (!_rc) {
		unab v : `v'
		foreach x of local v {
			qui replace `out' = 1 if missing(`x')
		}
	}
}
qui count if `out'
local n = r(N)
if (`n' > 0 & "`count'" == "") {
	local s = cond(`n'==1, "", "s")
	if ("`dist'" != "") local s "`s' of distribution `dist'"
	dis as text "Warning : " as result `n' as text " observation`s' with missing values left out"
	qui drop if `out'
	if (_N == 0) {
		di as error "no observation without missing values"
		exit 2000
	}
}
return scalar N = `n'
end
