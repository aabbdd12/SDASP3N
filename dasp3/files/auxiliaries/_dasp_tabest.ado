*! _dasp_tabest: the table of the estimates kept in matrices, one matrix for each variable of groups, the last one for the population (DASP 3.10)
*! kind(one): estimate, standard error; kind(pl): and the poverty line; kind(two): two estimates, their difference and its standard error. Drawn by _dasp_tab.
capture program drop _dasp_tabest
program define _dasp_tabest
	version 15
	syntax namelist(min=1) [, kind(string) df(string) LEVEL(string) CONF(string) hgroup(string) dec1(integer 4) dec2(integer 4) dec3(integer 2) pop(integer 1) gro(integer 1) popm(string) ]
	if "`conf'" == "" local conf ts
	if !inlist("`conf'", "ts", "lb", "ub") {
		display as err "conf(`conf') is not a type of confidence interval: write ts, lb or ub"
		exit 198
	}
	if "`level'" == "" local level 95
	local d1 = min(`dec1', 8)
	local d2 = min(`dec2', 8)
	local crit = invttail(`df', cond("`conf'" == "ts", (100-`level')/200, (100-`level')/100))
	local corner = cond(`gro' == 1, "Group", " ")
	* a graph asked for in ipov or ineq (dgra(), _dasp_gpick): the lines of the table are also kept in a file
	local req `"$dasp_gind"'
	global dasp_gind ""
	local zero = cond("`kind'" == "two", "zero", "")
	* the rows of the table, kept for the results in e() (_dasp_epost): est se lb ub pline, and for two estimates est1 se1 est2 se2
	capture matrix drop _dasp_tb
	local tbn ""
	if `"`req'"' != "" {
		tempname P
		tempfile F
		postfile `P' str80 nam str32 gvar double(code kind sec est se lb ub) using `F'
	}
	if "`kind'" == "two" {
		_dasp_tab new, col(7) level(`level')
		_dasp_tab numfmt . %18.`d1'f %18.`d1'f %18.`d1'f %18.`d2'f %18.`d1'f %18.`d1'f
		_dasp_tab titles "`corner'" "Estimate1" "Estimate2" "Difference" "STE" "LB" "UB"
	}
	else if "`kind'" == "pl" {
		_dasp_tab new, col(6) level(`level')
		_dasp_tab numfmt . %18.`d1'f %18.`d2'f %18.`d1'f %18.`d1'f %18.`dec3'f
		_dasp_tab titles "`corner'" "Estimate" "STE" "LB" "UB" "P.Line"
	}
	else {
		_dasp_tab new, col(5) level(`level')
		_dasp_tab numfmt . %18.`d1'f %18.`d2'f %18.`d1'f %18.`d1'f
		_dasp_tab titles "`corner'" "Estimate" "STE" "LB" "UB"
	}
	local nmat : word count `namelist'
	local ng = cond(`gro' == 1, `nmat' - (`pop' > 0), 0)
	forvalues g = 1/`ng' {
		local m : word `g' of `namelist'
		local v : word `g' of `hgroup'
		_dasp_tab group `v'
		quietly levelsof `v', local(vals)
		if `"`req'"' != "" & `ng' > 1 {
			local head : variable label `v'
			if `"`head'"' == "" local head "`v'"
			post `P' (`"`head'"') ("`v'") (.) (0) (`g') (.) (.) (.) (.)
		}
		forvalues i = 1/`=rowsof(`m')' {
			local x : word `i' of `vals'
			local lab
			if "`x'" != "" local lab : label (`v') `x'
			if `"`lab'"' == "`x'" local lab "Group_`v'_`x'"
			_dasp_tabest_row `m' `i' `crit' `conf' "`kind'" `"`lab'"'
			if `"`req'"' != "" post `P' (`"`lab'"') ("`v'") (`x') (1) (`g') (r(e)) (r(s)) (r(lb)) (r(ub))
			_dasp_tabest_keep `"`lab'"' "`=cond(`ng' > 1, "`v'", "")'" "`tbn'"
		}
	}
	if `pop' > 0 & `ng' > 0 _dasp_tab sep, mid
	if `pop' == 1 {
		local m : word `nmat' of `namelist'
		_dasp_tabest_row `m' 1 `crit' `conf' "`kind'" "Population"
		if `"`req'"' != "" post `P' ("Population") ("") (.) (2) (1) (r(e)) (r(s)) (r(lb)) (r(ub))
		* without groups, the name of the estimate is the variable
		local nml "Population"
		if `ng' == 0 & "`kind'" != "two" {
			local rn : rownames `m'
			local rn : word 1 of `rn'
			if "`rn'" != "" & "`rn'" != "r1" local nml "`rn'"
		}
		_dasp_tabest_keep "`nml'" "" "`tbn'"
	}
	if `pop' == 2 {
		local names : rownames `popm'
		forvalues i = 1/`=rowsof(`popm')' {
			local lab : word `i' of `names'
			_dasp_tabest_row `popm' `i' `crit' `conf' "`kind'" "`lab'"
			if `"`req'"' != "" post `P' ("`lab'") ("") (.) (1) (1) (r(e)) (r(s)) (r(lb)) (r(ub))
			_dasp_tabest_keep "`lab'" "" "`tbn'"
		}
	}
	_dasp_tab sep, bot
	global dasp_tb_names "`tbn'"
	global dasp_tb_kind "`=cond("`kind'" == "", "one", "`kind'")'"
	global dasp_tb_df "`df'"
	global dasp_tb_level "`level'"
	global dasp_tb_conf "`conf'"
	if `"`req'"' != "" {
		postclose `P'
		preserve
		quietly use `F', clear
		_dasp_gindf, level(`level') conf(`conf') `zero' `req'
		restore
	}
end

capture program drop _dasp_tabest_row
program define _dasp_tabest_row, rclass
	version 15
	args m i crit conf kind lab
	local two = ("`kind'" == "two")
	tempname e s lb ub
	scalar `e' = el(`m', `i', cond(`two', 5, 1))
	scalar `s' = el(`m', `i', cond(`two', 6, 2))
	scalar `lb' = cond("`conf'" == "ub", ., `e' - `crit'*`s')
	scalar `ub' = cond("`conf'" == "lb", ., `e' + `crit'*`s')
	if `two' _dasp_tab row `"`lab'"' el(`m',`i',1) el(`m',`i',3) `e' `s' `lb' `ub'
	else if "`kind'" == "pl" _dasp_tab row `"`lab'"' `e' `s' `lb' `ub' el(`m',`i',3)
	else _dasp_tab row `"`lab'"' `e' `s' `lb' `ub'
	return scalar e = `e'
	return scalar s = `s'
	return scalar lb = `lb'
	return scalar ub = `ub'
	return scalar pl = cond("`kind'" == "pl", el(`m', `i', 3), .)
	return scalar e1 = cond(`two', el(`m', `i', 1), .)
	return scalar s1 = cond(`two', el(`m', `i', 2), .)
	return scalar e2 = cond(`two', el(`m', `i', 3), .)
	return scalar s2 = cond(`two', el(`m', `i', 4), .)
end

* one row of the table, kept in _dasp_tb, and its name: the label made a name (strtoname), with the variable of groups as the equation when
* there are several; a name already given gets _2, _3...; the names are given back to the caller in its local tbn
capture program drop _dasp_tabest_keep
program define _dasp_tabest_keep
	version 15
	args lab eq tbn
	matrix _dasp_tb = nullmat(_dasp_tb) \ (r(e), r(s), r(lb), r(ub), r(pl), r(e1), r(s1), r(e2), r(s2))
	local nm = strtoname(`"`lab'"')
	if "`eq'" != "" local nm `eq':`nm'
	local nb `nm'
	local j 1
	while `: list nm in tbn' {
		local ++j
		local nm `nb'_`j'
	}
	c_local tbn `tbn' `nm'
end
