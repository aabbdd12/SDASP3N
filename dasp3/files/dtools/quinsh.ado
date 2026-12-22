*! quinsh: the shares of the quantile groups, with their standard errors (DASP 3.10)
*! Conceived and programmed by Dr. Araar Abdelkrim, Universite Laval, Quebec, Canada (2006-2026)
capture program drop quinsh
program define quinsh, rclass
version 15
* the estimates of the user (e()) are put aside: given back at the end, unless the command leaves its own; the tables drawn are kept for e()
local _full0 `"`0'"'
tempname _ue
_estimates hold `_ue', restore nullok
global dasp_hold "`_ue'"
_dasp_tab keep
* dgraph(1) of the former versions: horizontal bars
local 0 : subinstr local 0 "dgraph(1)" "dgra(2)"
local 0 : subinstr local 0 "dgraph(0)" ""
_dasp_gpick `0'
syntax varlist(min=1 numeric) [, HSize(varname numeric) RANK(varname numeric) PARtition(int 4) TYPE(string) VNAME(string) CONF(string) LEVEL(real 95) DEC(int 4)]
if (!inlist("`type'", "", "cum", "nor")) {
	di as err "type(`type') is not possible: write type(cum) for the cumulative shares"
	exit 198
}
if (!inrange(`partition', 2, 100)) {
	di as err "partition() must be between 2 and 100: the number of groups"
	exit 198
}
if ("`conf'" == "") local conf ts
if (!inlist("`conf'", "ts", "lb", "ub")) {
	di as err "conf(`conf') is not possible: write ts (two-sided), lb (lower bound) or ub (upper bound)"
	exit 198
}
if ("`vname'" != "") {
	confirm name `vname'
	if (`: word count `vname'' > 1) {
		di as err "vname(): one name"
		exit 198
	}
	if ("`rank'" == "" & `: word count `varlist'' > 1) {
		di as err "vname() needs one variable, or the option rank(): the groups are those of one variable"
		exit 198
	}
}
_dasp_kern
local cum = ("`type'" == "cum")
tempvar hs fw gr
qui svyset
local w "`r(wvar)'"
qui _dasp_left `varlist' `hsize' `rank', count
if (r(N) > 0) {
	tempvar out
	qui gen byte `out' = 0
	foreach v in `varlist' `hsize' `rank' `w' {
		qui replace `out' = 1 if missing(`v')
	}
	di as text "Warning : " as res r(N) as text " observation`=cond(r(N) == 1, "", "s")' with missing values left out"
}
quietly {
	svyset
	if ("`r(settings)'" == ", clear") svyset _n, vce(linearized)
	gen double `hs' = 1
	if ("`hsize'" != "") replace `hs' = `hsize'
	if ("`out'" != "") replace `hs' = . if `out'
	gen double `fw' = `hs'
	if ("`w'" != "") replace `fw' = `fw'*`w'
	if ("`vname'" != "") gen int `gr' = .
	_dasp_df
	local tt = invttail(r(N_units) - r(N_strata), (100 - `level')/100/cond("`conf'" == "ts", 2, 1))
}
local s = cond(`partition' == 4, "Quartile", cond(`partition' == 5, "Quintile", cond(`partition' == 10, "Decile", "Group")))
foreach v of local varlist {
	capture assert `v' >= 0 if `hs' < .
	if (_rc) di as text "Note: `v' has negative values: a share can be negative, or greater than 1."
}
di _n as result "{col 5}Estimate          :  " cond(`cum', "cumulative shares", "shares") " of the `=lower("`s'")'s`=cond("`s'" == "Group", " (`partition' groups of the same population)", "")'"
if ("`rank'" != "") di as text "{col 5}Ranking variable  :  `rank'"
if ("`hsize'" != "") di as text "{col 5}Household size    :  `hsize'"
if ("`w'" != "") di as text "{col 5}Sampling weight   :  `w'"
_dasp_tab new, col(5) level(`level')
_dasp_tab numfmt . %18.`dec'f %18.`dec'f %18.`dec'f %18.`dec'f
_dasp_tab titles "`s'" "Estimate" "STE" "LB" "UB"
local K : word count `varlist'
local req `"`_gind'"'
if (`"`req'"' != "") {
	tempname P
	tempfile F
	postfile `P' str80 nam str32 gvar double(code kind sec est se lb ub) using `F'
}
tempname M
local i 0
foreach v of local varlist {
	local ++i
	tempname S
	mata: _dk_quinsh("`v'", "`=cond("`rank'" != "", "`rank'", "`v'")'", "`hs'", "`fw'", `partition', `cum', "`S'", "`=cond("`vname'" != "" & `i' == 1, "`gr'", "")'")
	matrix colnames `S' = `v' se_`i'
	matrix `M' = (nullmat(`M'), `S')
	if (`K' > 1) _dasp_tab section "`v'"
	if (`"`req'"' != "" & `K' > 1) post `P' ("`v'") ("`v'") (.) (0) (`i') (.) (.) (.) (.)
	forvalues k = 1/`partition' {
		local n "`s' `k'"
		local lb = cond("`conf'" == "ub", ., `S'[`k', 1] - `tt'*`S'[`k', 2])
		local ub = cond("`conf'" == "lb", ., `S'[`k', 1] + `tt'*`S'[`k', 2])
		_dasp_tab row "`n'" `S'[`k',1] `S'[`k',2] `lb' `ub'
		if (`"`req'"' != "") post `P' ("`n'") ("`v'") (`k') (1) (`i') (`S'[`k', 1]) (`S'[`k', 2]) (`lb') (`ub')
	}
}
_dasp_tab sep, bot
if ("`vname'" != "") {
	capture drop `vname'
	rename `gr' `vname'
	label variable `vname' "`s's of `=cond("`rank'" != "", "`rank'", "`varlist'")'"
	di as text "(new variable: `vname', the `=lower("`s'")' of each observation)"
}
if (`"`req'"' != "") {
	postclose `P'
	preserve
	qui use `F', clear
	_dasp_gindf, iname("`=cond(`cum', "Cumulative share", "Share")' of the total (%)") fac(100) level(`level') conf(`conf') keeporder `req'
	restore
}
return matrix shares = `M'
return scalar partition = `partition'
* the estimates of the tables, in e()
_dasp_epost quinsh, tables title(`"quinsh"') cmdline(`"quinsh `_full0'"')
end
