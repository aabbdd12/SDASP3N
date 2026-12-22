*! _dasp_qmax: without max(), the highest value of the curves of two distributions: the highest of their 95th percentiles, a round number (DASP 3.10)
*! _dasp_qmax y1 y2 [, file1() file2() hsize1() hsize2() cond1() cond2()]: r(max). The percentiles are those of the persons (sampling weight
*! times the size of the household), in each distribution with its condition.
capture program drop _dasp_qmax
program define _dasp_qmax, rclass
version 15
syntax namelist(min=2 max=2) [, FILE1(string) FILE2(string) HSize1(string) HSize2(string) COND1(string) COND2(string)]
tempname f1 f2
tempfile m1 m2
_dasp_files `f1' `f2' `"`m1'"' `"`m2'"' `"`file1'"' `"`file2'"' "`: word 1 of `namelist'' `hsize1'" "`: word 2 of `namelist'' `hsize2'"
local max = .
forvalues j = 1/2 {
	local y : word `j' of `namelist'
	preserve
	if (`"`file`j''"' != "") _dasp_use `"`file`j''"'
	quietly {
		svyset
		local w "`r(wvar)'"
		tempvar fw
		gen double `fw' = 1
		if ("`w'" != "") replace `fw' = `fw'*`w'
		if ("`hsize`j''" != "") replace `fw' = `fw'*`hsize`j''
		if (`"`cond`j''"' != "") replace `fw' = `fw'*(`cond`j'')
		_pctile `y' [aw = `fw'] if `fw' > 0 & `fw' < ., percentiles(95)
	}
	if (r(r1) < .) local max = cond(`max' >= ., r(r1), max(`max', r(r1)))
	restore
}
* a round number: 271,290 gives 300,000
if (`max' > 0 & `max' < .) local max = round(`max', 10^floor(log10(`max')))
return scalar max = `max'
end
