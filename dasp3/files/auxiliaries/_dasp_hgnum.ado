*! _dasp_hgnum: hgroup() needs numeric group variables (DASP 3.10)
capture program drop _dasp_hgnum
program define _dasp_hgnum
version 9.2
syntax namelist
foreach v of local namelist {
	capture confirm variable `v'
	if (_rc) continue
	capture confirm numeric variable `v'
	if _rc {
		di as err "hgroup(): `v' is a string variable; DASP needs a numeric group variable,"
		di as err "for example:  encode `v', generate(`v'_n)   and then   hgroup(`v'_n)"
		exit 109
	}
}
end
