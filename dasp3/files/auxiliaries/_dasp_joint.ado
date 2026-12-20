*! _dasp_joint: the surfaces of sjdensity and sjdistrub: the joint density and the joint distribution of two variables (DASP 3.10)
*! The points are computed in _dasp_kern.mata (_dk_joint); the figure is a page of the web browser (_dasp_3d).
capture program drop _dasp_joint
program define _dasp_joint, rclass
version 15
gettoken cmd 0 : 0
syntax varlist(min=2 max=2 numeric) [, HSize(varname numeric) HGroup(varname) NGroup(string) BAND1(real 0) BAND2(real 0) INDEP(int 0) ///
	LRES(int 0) SRES(string) SRESG(string) MIN1(string) MAX1(string) PAR1(int 50) MIN2(string) MAX2(string) PAR2(int 50) LAB1(string) LAB2(string) TITLE(string) ///
	SGEMF(string) SGRA(string) CUT(string) WIRE WIREframe MESH TGR(int 1) DGRA(int 1) DEC(string)]
/* the observations with a missing value are left out, with a warning; the command then runs on the others */
qui _dasp_left `varlist' `hsize' `hgroup', count
if (r(N) > 0) {
	preserve
	_dasp_left `varlist' `hsize' `hgroup'
	_dasp_joint `cmd' `0'
	return add
	exit
}
local den = ("`cmd'" == "sjdensity")
tokenize `varlist'
if ("`hgroup'" != "") {
	_dasp_hgnum `hgroup'
	if ("`ngroup'" == "") local ngroup 1
	capture confirm number `ngroup'
	if (!_rc) qui count if `hgroup' == `ngroup'
	if (_rc | r(N) == 0) {
		di as err "ngroup(`ngroup'): no observation of `hgroup' with this code"
		exit 198
	}
}
foreach j in 1 2 {
	if (`par`j'' < 2 | `par`j'' > 500) {
		di as err "par`j'() must be between 2 and 500: the number of intervals of the dimension `j'"
		exit 198
	}
	if (`band`j'' < 0) {
		di as err "band`j'() must be greater than 0"
		exit 198
	}
}
_dasp_kern
preserve
quietly {
	svyset
	local w "`r(wvar)'"
	tempvar fw
	gen double `fw' = 1
	if ("`hsize'" != "") replace `fw' = `hsize'
	if ("`hgroup'" != "") replace `fw' = `fw'*(`hgroup' == `ngroup')
	if ("`w'" != "") replace `fw' = `fw'*`w'
	drop if !(`fw' > 0)
	forvalues j = 1/2 {
		* without min#() and max#(): from 0 to the 95th percentile, a round number
		summarize ``j''
		if ("`min`j''" == "") local min`j' = cond(r(min) < 0, r(min), 0)
		if ("`max`j''" == "") {
			_pctile ``j'' [aw = `fw'], percentiles(95)
			local max`j' = r(r1)
			if (`max`j'' > 0) local max`j' = round(`max`j'', 10^floor(log10(`max`j'')))
		}
		foreach o in min max {
			capture confirm number ``o'`j''
			if (_rc) {
				noi di as err "`o'`j'() must be a number"
				exit 198
			}
		}
		if (`max`j'' <= `min`j'') {
			noi di as err "max`j'() must be greater than min`j'()"
			exit 198
		}
		if (`den' & `band`j'' == 0) {
			mata: st_local("band`j'", strofreal(_dk_silv(st_data(., "``j''"), st_data(., "`fw'"), .9, -1/5), "%21.0g"))
		}
		if (`"`lab`j''"' == "") local lab`j' "``j''"
	}
	mata: _dk_joint("`1'", "`2'", "`fw'", "`=cond(`den', "den", cond(`indep' == 1, "ind", "cdf"))'", `band1', `band2', `min1', `max1', `par1', `min2', `max2', `par2')
	drop _all
	mata: _dk_tovars(("__xx", "__yy", "__zz"))
	label variable __xx `"`lab1'"'
	label variable __yy `"`lab2'"'
	label variable __zz "`=cond(`den', "Joint density f(x,y)", "Joint distribution F(x,y)")'"
}
return scalar par1 = `par1'
return scalar par2 = `par2'
if (`den') {
	return scalar band1 = `band1'
	return scalar band2 = `band2'
}
qui summarize __zz
return scalar max = r(max)
if ("`sresg'" != "") {
	* a text file, with an empty line after each value of the first dimension
	tempname fh
	file open `fh' using `"`sresg'"', write text replace
	forvalues i = 1/`=_N' {
		file write `fh' (string(__xx[`i'])) " " (string(__yy[`i'])) " " (string(__zz[`i'], "%21.0g")) _n
		if (mod(`i', `par2' + 1) == 0) file write `fh' _n
	}
	file close `fh'
}
if ("`sgemf'" != "" & `"`sgra'"' == "") {
	local sgra `"`sgemf'"'
	if (lower(substr(`"`sgra'"', -4, 4)) == ".emf") local sgra = substr(`"`sgra'"', 1, length(`"`sgra'"') - 4)
	di as text "(sgemf(): the EMF picture is no longer produced; the page of the figure is saved instead.)"
}
if (`dgra' == 1 | `"`sgra'"' != "") {
	local f = cond(`den', "f(x,y)", "F(x,y)")
	if (`"`title'"' == "") local title = cond(`den', "Joint density function", cond(`indep' == 1, "Joint distribution (independence)", "Joint distribution function"))
	local wire = cond("`wire'`wireframe'" != "", "wire", "")
	_dasp_3d __xx __yy __zz, names("`f'") title(`"`title'"') xtitle(`"`lab1'"') ytitle(`"`lab2'"') ztitle("`f'") ///
		tgr(`tgr') `wire' `mesh' cut(`cut') saving(`"`sgra'"') cmd(`cmd') view(`dgra')
}
if (`lres' == 1) {
	if ("`dec'" == "") {
		qui summarize __zz
		local dec = cond(`den', min(15, max(4, 4 - floor(log10(max(r(max), 1e-15))))), 4)
	}
	format __zz %20.`dec'f
	local i 0
	foreach o in xx yy zz {
		local ++i
		char __`o'[varname] "`: word `i' of `1' `2' `=cond("`cmd'" == "sjdensity", "f(x,y)", "F(x,y)")''"
	}
	list __xx __yy __zz, separator(`=`par2' + 1') noobs subvarname
}
if (`"`sres'"' != "") {
	label data "`cmd': the points of the surface"
	qui save `"`sres'"', replace
}
end
