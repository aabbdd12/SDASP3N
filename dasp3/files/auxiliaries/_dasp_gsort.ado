*! _dasp_gsort: the descending sort of one variable (DASP 3.10)
*! A stable sort: equal values keep their order in the file, so that the results are the same at each run.
program define _dasp_gsort
	version 9.2
	tempvar m
	quietly gen double `m' = -`1'
	sort `m', stable
end
