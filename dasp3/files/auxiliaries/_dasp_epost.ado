*! _dasp_epost: the results of a command of DASP in e(), from its table drawn by _dasp_tabest (DASP 3.10)
*! _dasp_epost cmd [, n(#) title(text) index(text) xval(values) tables cmdline(text)]
*!   tables: the estimates of the tables drawn since _dasp_tab keep (the other commands; see _dt_collect in _dasp_tab.ado); without
*!   standard errors there, no e(); the e() that the command left before (without e(cmd)) stays; the e() of the user put aside by the
*!   command (global dasp_hold) is not given back
*!   e(b)      the estimates, in the order of the table; the names: the variables, the groups by their labels (equations: the
*!             variables of groups, when there are several), Population. Two distributions: the equations d1, d2 and diff
*!   e(se)     their standard errors
*!   e(table)  one column for each estimate; rows b se t pvalue ll ul df crit, as the r(table) of Stata
*!   e(est) e(std)  one distribution: the estimates and the standard errors in one column
*!   e(pline)  with the poverty lines of the table (ipov)
*!   e(N) e(df_r) e(level) e(conf) e(cmd) e(title) e(index)
*! The rows were kept by _dasp_tabest in the matrix _dasp_tb (est se lb ub pline est1 se1 est2 se2), with the globals dasp_tb_*;
*! for two distributions, est se lb ub are those of the difference, and dasp_tb_df1, dasp_tb_df2 the degrees of freedom of each one.
capture program drop _dasp_epost
program define _dasp_epost, eclass
	version 15
	syntax name(name=cmd) [, N(real -1) TITLE(string) INDEX(string) XVAL(string) TABLES CMDLINE(string asis)]
	if ("`tables'" != "") {
		capture matrix drop _dasp_tb
		_dasp_tab collect
		capture confirm matrix _dasp_tb
		if _rc {
			* no table of estimates: the e() that the command left stays; else the e() of the user comes back
			* (e(wvar) alone: left by _dasp_wvar, not a result)
			local em : e(macros)
			local _wv wvar
			local em : list em - _wv
			if ("`e(cmd)'" == "" & trim(`"`: e(scalars)' `em' `: e(matrices)'"') != "" & "$dasp_hold" != "") capture _estimates drop $dasp_hold
			exit
		}
		* the degrees of freedom, when the tables have no bounds: those of the survey design (or N - 1)
		if ("$dasp_tb_df" == "") {
			tempname rh
			_return hold `rh'
			capture quietly _dasp_df
			if (_rc == 0) global dasp_tb_df = r(N_units) - r(N_strata)
			else {
				quietly count
				global dasp_tb_df = r(N) - 1
			}
			_return restore `rh'
		}
		* the e() that the command left (no e(cmd): set by the command itself) stays
		local kk 0
		if ("`e(cmd)'" == "") {
			foreach s in `: e(scalars)' {
				local ++kk
				tempname K`kk'
				scalar `K`kk'' = e(`s')
				local kn`kk' `s'
				local kt`kk' s
			}
			local em : e(macros)
			local _wv wvar
			local em : list em - _wv
			foreach s of local em {
				local ++kk
				local K`kk' `"`e(`s')'"'
				local kn`kk' `s'
				local kt`kk' m
			}
			foreach s in `: e(matrices)' {
				local ++kk
				tempname K`kk'
				matrix `K`kk'' = e(`s')
				local kn`kk' `s'
				local kt`kk' x
			}
		}
	}
	capture confirm matrix _dasp_tb
	if _rc exit
	tempname T b se tab est std pl
	matrix `T' = _dasp_tb
	local names "$dasp_tb_names"
	local kind "$dasp_tb_kind"
	local df = real("$dasp_tb_df")
	local df1 = real("$dasp_tb_df1")
	local df2 = real("$dasp_tb_df2")
	local level = real("$dasp_tb_level")
	local conf "$dasp_tb_conf"
	capture matrix drop _dasp_tb
	foreach g in names kind df df1 df2 level conf {
		global dasp_tb_`g' ""
	}
	if missing(`df1') local df1 = `df'
	if missing(`df2') local df2 = `df'
	local K = rowsof(`T')
	local two = ("`kind'" == "two")
	* the columns of e(b): (estimate, standard error, lower bound, upper bound, degrees of freedom) of each one
	local cols ""
	if `two' {
		local cn ""
		foreach d in d1 d2 diff {
			foreach nm of local names {
				local cn `cn' `d':`=subinstr("`nm'", ":", "_", .)'
			}
		}
		matrix `b' = `T'[1..., 6]' , `T'[1..., 8]' , `T'[1..., 1]'
		matrix `se' = `T'[1..., 7]' , `T'[1..., 9]' , `T'[1..., 2]'
	}
	else {
		local cn "`names'"
		matrix `b' = `T'[1..., 1]'
		matrix `se' = `T'[1..., 2]'
	}
	local C = colsof(`b')
	matrix colnames `b' = `cn'
	matrix colnames `se' = `cn'
	matrix rownames `b' = y1
	matrix rownames `se' = se
	* e(table): as the r(table) of Stata; the bounds are those of the table (one bound only with conf(lb) or conf(ub)); for the two
	* distributions, each one with its degrees of freedom
	local a = cond("`conf'" == "ts", (100 - `level')/200, (100 - `level')/100)
	matrix `tab' = J(8, `C', .)
	forvalues c = 1/`C' {
		local e = `b'[1, `c']
		local s = `se'[1, `c']
		local k = `c' - `K'*floor((`c' - 1)/`K')
		local part = ceil(`c'/`K')
		local d = cond(!`two' | `part' == 3, `df', cond(`part' == 1, `df1', `df2'))
		local crit = invttail(`d', `a')
		matrix `tab'[1, `c'] = `e'
		matrix `tab'[2, `c'] = `s'
		if (`s' > 0 & `s' < .) {
			matrix `tab'[3, `c'] = `e'/`s'
			matrix `tab'[4, `c'] = 2*ttail(`d', abs(`e'/`s'))
		}
		if ((!`two' | `part' == 3) & (`T'[`k', 3] < . | `T'[`k', 4] < .)) {
			matrix `tab'[5, `c'] = `T'[`k', 3]
			matrix `tab'[6, `c'] = `T'[`k', 4]
		}
		else {
			matrix `tab'[5, `c'] = cond("`conf'" == "ub", ., `e' - `crit'*`s')
			matrix `tab'[6, `c'] = cond("`conf'" == "lb", ., `e' + `crit'*`s')
		}
		matrix `tab'[7, `c'] = `d'
		matrix `tab'[8, `c'] = `crit'
	}
	matrix rownames `tab' = b se t pvalue ll ul df crit
	matrix colnames `tab' = `cn'
	if (!`two') {
		matrix `est' = `T'[1..., 1]
		matrix `std' = `T'[1..., 2]
		matrix rownames `est' = `names'
		matrix rownames `std' = `names'
		matrix colnames `est' = est
		matrix colnames `std' = std
	}
	if ("`kind'" == "pl") {
		matrix `pl' = `T'[1..., 5]'
		matrix colnames `pl' = `names'
		matrix rownames `pl' = pline
	}
	if (`n' >= 0) ereturn post `b', obs(`n') dof(`df')
	else ereturn post `b', dof(`df')
	ereturn matrix se = `se'
	ereturn matrix table = `tab'
	if (!`two') {
		ereturn matrix est = `est'
		ereturn matrix std = `std'
	}
	if ("`kind'" == "pl") ereturn matrix pline = `pl'
	ereturn scalar level = `level'
	ereturn local conf "`conf'"
	if (`"`index'"' != "") ereturn local index "`index'"
	if ("`xval'" != "") ereturn local xval "`xval'"
	if (`"`cmdline'"' != "") ereturn local cmdline `cmdline'
	if ("`tables'" != "") {
		* the e() that the command left; e(est), e(std) of the command win over those made from the tables
		forvalues k = 1/`kk' {
			if inlist("`kn`k''", "b", "V", "se", "table", "N", "df_r", "level", "conf", "cmd") | inlist("`kn`k''", "title", "index", "xval", "cmdline", "properties") continue
			if ("`kt`k''" == "s") ereturn scalar `kn`k'' = `K`k''
			if ("`kt`k''" == "m") ereturn local `kn`k'' `"`K`k''"'
			if ("`kt`k''" == "x") ereturn matrix `kn`k'' = `K`k''
		}
	}
	* the e() of the user, put aside by the command, is not given back: the command has written its own
	if ("$dasp_hold" != "") capture _estimates drop $dasp_hold
	if (`"`title'"' != "") ereturn local title "`title'"
	ereturn local cmd "`cmd'"
end
