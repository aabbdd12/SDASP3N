*! _dasp_ties: the households with the same value of the ranking variable (DASP 3.10)
*   _dasp_ties varlist, rank(varname) fw(varname)      each variable is replaced by its weighted mean among the households of the same rank
*   The concentration curve is then a straight line between them, and it does not depend on the order of the file.
*   _dasp_ties, rank(varname) fw(varname) ethical(varname)      the weights of the ranks (the ethical weights) are divided between these households, in proportion to fw
*   For programs without standard errors. The programs with standard errors give the mean rank to these households, and keep their own values.
capture program drop _dasp_ties
program define _dasp_ties
	version 15
	if "$DASP_ETHIC" != "balanced" exit      // the default: the order of the data
	syntax [varlist(default=none)], rank(varname) fw(varname) [ethical(varname)]
	tempvar o w s lo hi
	quietly {
		generate long `o' = _n
		sort `rank' `o'
		by `rank': generate double `w' = sum(`fw')
		foreach v of local varlist {
			capture drop `s' `lo' `hi'
			by `rank': generate double `s' = sum(`fw'*`v')
			by `rank': egen double `lo' = min(`v')
			by `rank': egen double `hi' = max(`v')
			recast double `v'
			by `rank': replace `v' = `s'[_N]/`w'[_N] if `lo' < `hi' & `w'[_N] > 0 & !missing(`v')
		}
		if "`ethical'" != "" {
			by `rank': generate double `s' = sum(`ethical')
			recast double `ethical'
			by `rank': replace `ethical' = `fw'*`s'[_N]/`w'[_N] if _N > 1 & `w'[_N] > 0
		}
		sort `o'
	}
end
