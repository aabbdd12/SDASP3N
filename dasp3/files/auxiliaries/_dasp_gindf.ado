*! _dasp_gindf: the graph of a table of estimates (DASP 3.10). The data in memory: nam gvar code kind sec est se lb ub; they are changed
*! iname() fac() level() conf(), and the options written by _dasp_gpick. With sres(file), the estimates are kept in a file, for indgraph ci using
capture program drop _dasp_gindf
program define _dasp_gindf
version 15
syntax [, INAME(string) FAC(real 1) LEVel(string) CONF(string) DRAW(int 1) SRES(string) ZERO POSitive *]
if ("`level'" == "") local level 95
if ("`conf'" == "") local conf ts
if (`"`sres'"' != "") {
	foreach c in iname fac level conf zero positive {
		char _dta[dasp_`c'] `"``c''"'
	}
	label var nam "Name"
	label var gvar "Variable of groups"
	label var code "Code of the group"
	label var kind "0 title, 1 group, 2 population"
	label var est "Estimate"
	label var se "Standard error"
	label var lb "Lower bound"
	label var ub "Upper bound"
	quietly compress nam gvar code kind sec
	quietly save `"`sres'"', replace
	if (!regexm(`"`sres'"', "\.dta$")) local sres `"`sres'.dta"'
	di as txt `"(estimates written to `sres')"'
}
if (!`draw') exit
rename (est lb ub) (e1 l1 u1)
_dasp_gind, iname(`"`iname'"') fac(`fac') level(`level') conf(`conf') draw(1) `zero' `positive' `options'
end
