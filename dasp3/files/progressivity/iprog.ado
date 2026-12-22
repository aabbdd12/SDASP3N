*! iprog: the progressivity indices of Kakwani and of Reynolds-Smolensky, for taxes or transfers (DASP 3.10)
*! Conceived and programmed by Dr. Araar Abdelkrim, Universite Laval, Quebec, Canada (2006-2026)
*  The indices and their standard errors are computed in _dasp_kern.mata (_dk_iprog).
capture program drop iprog
program define iprog, eclass
version 15
* the estimates of the user (e()) are put aside: given back at the end, unless the command leaves its own; the tables drawn are kept for e()
local _full0 `"`0'"'
tempname _ue
_estimates hold `_ue', restore nullok
global dasp_hold "`_ue'"
_dasp_tab keep
syntax varlist(min=1 numeric) [, GINC(varname numeric) ETHIC(string) HSize(varname) HGroup(varname) GOBS(varname) TYPE(string) INDEX(string) ///
	LEVEL(real 95) CONF(string) DEC(int 6)]
* gobs() is the former name of hgroup()
if ("`hgroup'" == "") local hgroup `gobs'
if ("`ginc'" == "") {
	di as err "ginc() is required: the gross income, which ranks the households"
	exit 198
}
if ("`type'" == "") local type t
if ("`index'" == "") local index ka
if (!inlist("`type'", "t", "b")) {
	di as err "type(`type') is not possible: write t (taxes) or b (transfers)"
	exit 198
}
if (!inlist("`index'", "ka", "rs")) {
	di as err "index(`index') is not possible: write ka (Kakwani) or rs (Reynolds-Smolensky)"
	exit 198
}
_dasp_cvchk, conf(`conf') level(`level')
if ("`conf'" == "") local conf ts
* the observations with a missing value are left out, with a warning; the command then runs on the others
qui _dasp_left `varlist' `hsize' `ginc' `hgroup', count
if (r(N) > 0) {
	preserve
	_dasp_left `varlist' `hsize' `ginc' `hgroup'
	iprog `0'
	capture _estimates drop `_ue'
	exit
}
_dasp_ethic "`ethic'" `0'
if ("`hgroup'" != "") _dasp_hgnum `hgroup'
_dasp_kern
preserve
local tax = ("`type'" == "t")
tempname gn M
quietly {
	svyset
	if ("`r(settings)'" == ", clear") svyset _n, vce(linearized)
	local w "`r(wvar)'"
	tempvar h f
	gen double `h' = 1
	if ("`hsize'" != "") replace `h' = `hsize'
	gen double `f' = `h'
	if ("`w'" != "") replace `f' = `f'*`w'
	if ("`hgroup'" != "") {
		tabulate `hgroup', matrow(`gn')
		local varlist : word 1 of `varlist'
	}
	* the index of each row: that of v2 minus that of v1
	local v1 ""
	local v2 ""
	foreach v of local varlist {
		tempvar net
		gen double `net' = `ginc' `=cond(`tax', "-", "+")' `v'
		if ("`index'" == "ka") {
			local v1 `v1' `=cond(`tax', "`ginc'", "`v'")'
			local v2 `v2' `=cond(`tax', "`v'", "`ginc'")'
		}
		else {
			local v1 `v1' `net'
			local v2 `v2' `ginc'
		}
	}
	mata: _dk_iprog(tokens("`v1'"), tokens("`v2'"), "`ginc'", "`h'", "`f'", "`hgroup'", st_matrix("`gn'"), "`M'")
	_dasp_df
	local df = r(N_units) - r(N_strata)
}
local tt = invttail(`df', (100 - `level')/100/cond("`conf'" == "ts", 2, 1))
local c1 "{col 5}"
local c2 "{col 30}:  "
di _n as result "`c1'Index`c2'" cond("`index'" == "ka", "Kakwani", "Reynolds-Smolensky") " progressivity index"
di as text "`c1'`=cond("`hgroup'" != "", "Component", "Components")'`c2'" cond("`hgroup'" != "", "`varlist' (a ", "") cond(`tax', "tax", "transfer") cond("`hgroup'" != "", ")", cond(`tax', "es", "s"))
di as text "`c1'Gross income`c2'`ginc'"
if ("`hsize'" != "") di as text "`c1'Household size`c2'`hsize'"
if ("`w'" != "") di as text "`c1'Sampling weight`c2'`w'"
if ("`hgroup'" != "") di as text "`c1'Group variable`c2'`hgroup'"
_dasp_tab new, col(5) group(`hgroup') level(`level')
_dasp_tab numfmt . %16.`dec'f %16.`dec'f %16.`dec'f %16.`dec'f
_dasp_tab titles "`=cond("`hgroup'" != "", "Group", "Component")'" "Estimate" "STE" "LB" "UB"
local K = rowsof(`M')
local rn ""
forvalues k = 1/`K' {
	if ("`hgroup'" == "") {
		local nm : word `k' of `varlist'
		local rn `rn' `nm'
	}
	else if (`k' == `K') {
		local nm "Population"
		local rn `rn' Population
		_dasp_tab sep, mid
	}
	else {
		local g = `gn'[`k', 1]
		local nm : label (`hgroup') `g'
		if (`"`nm'"' == "`g'") local nm "Group_`g'"
		local rn `rn' g`g'
	}
	local e = `M'[`k', 1]
	local s = `M'[`k', 2]
	_dasp_tab row "`nm'" `e' `s' `=cond("`conf'" == "ub", ., `e' - `tt'*`s')' `=cond("`conf'" == "lb", ., `e' + `tt'*`s')'
}
_dasp_tab sep, bot
ereturn clear
tempname E S
matrix `E' = `M'[1..., 1]
matrix `S' = `M'[1..., 2]
matrix colnames `E' = estimate
matrix colnames `S' = ste
capture matrix rownames `E' = `rn'
capture matrix rownames `S' = `rn'
ereturn matrix est = `E'
ereturn matrix std = `S'
ereturn scalar df = `df'
ereturn scalar N = _N
* the estimates of the tables, in e()
_dasp_epost iprog, tables title(`"iprog"') cmdline(`"iprog `_full0'"')
end
