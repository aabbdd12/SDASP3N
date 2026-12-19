*! _dasp_left varlist: leaves out (drops) the observations with a missing value in one of these variables or in the sampling weight, with a warning (DASP 3.10)
*! call it after preserve
capture program drop _dasp_left
program define _dasp_left
version 9.2
syntax varlist
tempvar out
qui gen byte `out' = 0
foreach v of local varlist {
	qui replace `out' = 1 if missing(`v')
}
_dasp_wvar
local w `"`e(wvar)'"'
if (`"`w'"' != "") {
	capture confirm variable `w'
	if (!_rc) qui replace `out' = 1 if missing(`w')
}
qui count if `out'
if (r(N) > 0) {
	local s = cond(r(N)==1, "", "s")
	dis as text "Warning : " as result r(N) as text " observation`s' with missing values left out"
	qui drop if `out'
}
end
