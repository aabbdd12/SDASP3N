*! _dasp_wvar: the sampling weight of the survey design, in e(wvar) (DASP 3.10)
*! It reads the settings; the earlier versions ran a survey estimation to read the name of the weight.
program define _dasp_wvar, eclass
	version 9.2
	ereturn clear
	quietly svyset
	if ("`r(wvar)'" != "") ereturn local wvar "`r(wvar)'"
end
