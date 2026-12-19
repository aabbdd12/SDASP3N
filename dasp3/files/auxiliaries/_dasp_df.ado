*! _dasp_df: r(N_strata) and r(N_units), the strata and the primary sampling units of the survey design (DASP 3.10)
*! The same counts as svydes, in one pass of Mata.
program define _dasp_df, rclass
	version 9.2
	quietly svyset
	local st "`r(strata1)'"
	local su "`r(su1)'"
	local wv "`r(wvar)'"
	if ("`su'" == "_n") local su ""
	local other "`r(fpc1)'`r(poststrata)'`r(postweight)'`r(calmethod)'`r(calmodel)'"
	local stages = cond("`r(stages)'" == "", 1, real("`r(stages)'"))
	if (`"`r(settings)'"' == ", clear") local other "none"
	foreach v in `st' `su' {
		capture confirm string variable `v'
		if (_rc == 0) local other "string"
	}
	if ("`other'" != "" | `stages' > 1) {
		quietly svydes
		return scalar N_units  = r(N_units)
		return scalar N_strata = r(N_strata)
		exit
	}
	_dasp_kern
	mata: _dk_design("`st'", "`su'", "`wv'")
	return scalar N_units  = scalar(__dk_nu)
	return scalar N_strata = scalar(__dk_ns)
	scalar drop __dk_nu __dk_ns
end
