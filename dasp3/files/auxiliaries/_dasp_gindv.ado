*! _dasp_gindv name est se lb ub, n(#) pop(# or 0) [gvar() hgroup codes] iname() fac() level() conf(): the graph of the results kept in variables, if a graph is asked for in $dasp_gind (DASP 3.10)
capture program drop _dasp_gindv
program define _dasp_gindv
version 15
syntax varlist(min=5 max=5), N(int) [POP(int 0) GVAR(string) INAME(string) FAC(real 1) LEVel(string) CONF(string) POSitive]
local req `"$dasp_gind"'
global dasp_gind ""
if (`"`req'"' == "") exit
tokenize `varlist'
preserve
quietly {
	keep in 1/`=max(`n', `pop')'
	gen str80 nam = regexr(regexr(`1', "^[0-9]+: ", ""), "^mean_", "")
	gen str32 gvar = "`gvar'"
	gen long code = .
	if ("`gvar'" != "") {
		cap confirm variable gn1
		if (!_rc) replace code = gn1
	}
	gen byte kind = cond(_n == `pop', 2, 1)
	gen byte sec = 1
	rename (`2' `3' `4' `5') (est_ se_ lb_ ub_)
	keep nam gvar code kind sec est_ se_ lb_ ub_
	rename (est_ se_ lb_ ub_) (est se lb ub)
}
_dasp_gindf, iname(`"`iname'"') fac(`fac') level(`level') conf(`conf') `positive' `req'
restore
end
