*! _dasp_shleft: the observations for which an index is not defined in one step of a Shapley decomposition by components are left out (DASP 3.10)
*! _dasp_shleft comp1 comp2 ..., fw(weight) q(#) [zero]: q is theta for the entropy index, 1-epsilon for the index of Atkinson
*! a component that is not in the step is replaced by its mean: the lowest income of i, over all the steps, is the mean plus the sum of the negative gaps (component - mean); zero: it is replaced by 0
capture program drop _dasp_shleft
program define _dasp_shleft, rclass
version 15
syntax varlist, FW(varname) Q(real) [ZERO ALSO(varname) WHY(string)]
tempvar y
local n 0
local go 1
quietly while (`go') {
	gen double `y' = 0
	local mu 0
	foreach v of local varlist {
		sum `v' [aw=`fw'], meanonly
		local m = cond("`zero'" != "", 0, r(mean))
		local mu = `mu' + `m'
		replace `y' = `y' + min(0, `v' - `m')
	}
	replace `y' = `y' + `mu'
	* with zero, the step of one component alone gives the lowest income
	if ("`zero'" != "") {
		foreach v of local varlist {
			replace `y' = min(cond("`v'" == "`:word 1 of `varlist''", ., `y'), `v')
		}
	}
	local t = 1e-9*abs(`mu')
	if ("`also'" != "") replace `y' = min(`y', `also')
	count if `fw' < . & (`y' < -`t' | (`q' <= 0 & `y' <= `t'))
	local k = r(N)
	local n = `n' + `k'
	if (`k' > 0) drop if `fw' < . & (`y' < -`t' | (`q' <= 0 & `y' <= `t'))
	drop `y'
	count if `fw' < .
	if (`k' == 0 | r(N) == 0) local go 0
}
quietly count if `fw' < .
local left = r(N)
if (`n' > 0) di as text "{err:Warning} : " `n' " observation" cond(`n' > 1, "s", "") " left out: an income " cond(`q' <= 0, "equal to 0 or negative", "that is negative") " in a step of the decomposition"
if (`left' == 0) {
	di as err "no observations: use another index, or another model"
	exit 2000
}
return scalar N = `n'
end
