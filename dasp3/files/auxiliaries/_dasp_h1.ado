*! _dasp_h1: the option h1() of dimean, dipov, dineq and dipola (DASP 3.10): h1(!=), h1(>), h1(<) are conf(ts), conf(lb), conf(ub)
capture program drop _dasp_h1
program define _dasp_h1
* the command typed, with h1() written conf(), in the local 0 of the command
version 15
local all `"`0'"'
if (!regexm(`"`all'"', "[ ,]h1 *\(([^)]*)\)")) exit
local typed = regexs(0)
local v = subinstr(regexs(1), " ", "", .)
local c = cond(inlist("`v'", "!=", "~=", "ne"), "ts", cond(inlist("`v'", ">", "gt"), "lb", cond(inlist("`v'", "<", "lt"), "ub", "")))
if ("`c'" == "") {
	di as err "h1(`v') is not possible: write h1(!=), h1(>) or h1(<)"
	exit 198
}
if (regexm(`"`all'"', "[ ,]conf *\(")) {
	di as err "h1() and conf() are the same choice: write one of the two"
	exit 198
}
local all = subinstr(`"`all'"', "`typed'", substr("`typed'", 1, 1) + "conf(`c')", 1)
c_local 0 `"`all'"'
end
