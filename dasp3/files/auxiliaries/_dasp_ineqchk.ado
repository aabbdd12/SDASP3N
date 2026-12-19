*! _dasp_ineqchk: the checks of ineq and dineq (DASP 3.10)
*   _dasp_ineqchk options, index() ...          a clear message for parameters that have no meaning
*   _dasp_ineqchk undefined a b c h y [quiet]   the observations without a defined term (the logarithm of 0...) are left out; a warning gives their number
capture program drop _dasp_ineqchk
program define _dasp_ineqchk
	version 15
	gettoken what 0 : 0, parse(" ,")
	if "`what'" == "undefined" {
		args first a b c h y quiet
		tempvar bad
		quietly generate byte `bad' = missing(`a', `b', `c')
		quietly count if `bad' & `h' > 0 & !missing(`h')
		local n = r(N)
		if `n' > 0 & "`quiet'" == "" {
			quietly count if `bad' & `y' == 0 & `h' > 0 & !missing(`h')
			local how = cond(r(N) == `n', "equal to 0", cond(r(N) == 0, "negative", "0 or negative"))
			display as text "{err:Warning} : `n' observation" cond(`n' > 1, "s", "") " left out: `y' is `how', and the index is not defined for this value"
		}
		foreach v in `a' `b' `c' {
			quietly replace `v' = 0 if `bad'
		}
		exit
	}
	syntax , [ index(string) rank(string) command(string) p1(real 0.1) p2(real -1) p3(real 0.8) p4(real 0.9) epsilon(real 0.5) conf(string) ]
	if inlist("`index'", "conc", "aconc") & "`rank'" == "" {
		local opt = cond("`command'" == "dineq", "rank1() and rank2()", "rank()")
		display as err "index(`index'): write the variable that ranks the households in `opt'. Without it, the index is the Gini: index(`=cond("`index'" == "conc", "gini", "agini")')"
		exit 198
	}
	if "`index'" == "qr" {
		if `p2' == -1 local p2 0.9
		if `p1' <= 0 | `p1' >= 1 | `p2' <= 0 | `p2' >= 1 {
			display as err "p1(`p1') and p2(`p2'): the percentiles of index(qr) are between 0 and 1, as in p1(0.1) p2(0.9)"
			exit 198
		}
	}
	if "`index'" == "sr" {
		if `p2' == -1 local p2 0.2
		if `p1' < 0 | `p2' > 1 | `p1' >= `p2' | `p3' < 0 | `p4' > 1 | `p3' >= `p4' {
			display as err "p1(`p1') p2(`p2') p3(`p3') p4(`p4'): index(sr) is the share of the persons between p1() and p2(), divided by the share of those between p3() and p4(); each pair goes up, between 0 and 1"
			exit 198
		}
	}
	if "`index'" == "atk" & `epsilon' < 0 {
		display as err "epsilon(`epsilon'): the aversion to inequality is 0 or more"
		exit 198
	}
	if !inlist("`conf'", "", "ts", "lb", "ub") {
		display as err "conf(`conf') is not a type of confidence interval: write ts, lb or ub"
		exit 198
	}
end
