*! _dasp_cvchk: checks the options that the commands of curves have in common; r(part) = the number of intervals, 0 for all the points of the data (DASP 3.10)
capture program drop _dasp_cvchk
program define _dasp_cvchk, rclass
version 15
syntax [, TYPE(string) TYPES(string) DIF(string) DIFS(string) CONF(string) DCI(string) LEVEL(real 95) PARTition(string) MIN(string) MAX(string) LOw(string) UPp(string)]
foreach o in type dif {
	if ("``o''" != "" & !`: list `o' in `o's') {
		di as err "`o'(``o'') is not possible: write " subinstr(strtrim("``o's'"), " ", ", ", .)
		exit 198
	}
}
if (!inlist("`conf'", "", "ts", "lb", "ub")) {
	di as err "conf(`conf') is not possible: write ts (two-sided), lb (lower bound) or ub (upper bound)"
	exit 198
}
if (!inlist("`dci'", "", "no", "yes")) {
	di as err "dci(`dci') is not possible: write dci(yes) for the confidence intervals"
	exit 198
}
if (!inrange(`level', 10, 99.99)) {
	di as err "level() must be between 10 and 99.99"
	exit 198
}
local part 100
if (inlist("`partition'", "all", "native")) local part 0
else if ("`partition'" != "") {
	capture confirm integer number `partition'
	if (!_rc) if (`partition' >= 2) local part `partition'
	if ("`part'" != "`partition'") {
		di as err "partition() must be the number of intervals (an integer, 2 or more), or all: every point of the data"
		exit 198
	}
}
if ("`dci'" == "yes") {
	if (`part' == 0) {
		di as err "partition(all) is for the curves alone; with the confidence intervals, write the number of intervals"
		exit 198
	}
	if (`part' > c(max_matdim) - 1) {
		di as err "partition() must not be greater than `=c(max_matdim) - 1' with the confidence intervals"
		exit 198
	}
}
foreach o in min max {
	if ("``o''" != "") {
		capture confirm number ``o''
		if (_rc) {
			di as err "`o'() must be a number"
			exit 198
		}
	}
}
if ("`low'" != "" & "`min'" != "") {
	if (`min' < `low') {
		di as err "min() must be `low' or more"
		exit 198
	}
}
if ("`upp'" != "" & "`max'" != "") {
	if (`max' > `upp') {
		di as err "max() must be `upp' or less"
		exit 198
	}
}
if ("`min'" != "" & "`max'" != "") {
	if (`max' <= `min') {
		di as err "max() must be greater than min()"
		exit 198
	}
}
return scalar part = `part'
end
