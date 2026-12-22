*! _dasp_mean: the computations and the tables of imean, iprop, dimean and diprop (DASP 3.10)
*! _dasp_mean cmd names, options          The estimates are ratios of totals, with the standard errors of svy: ratio (_dk_mratio in _dasp_kern.mata).
capture program drop _dasp_mean
program define _dasp_mean, eclass
version 15
gettoken cmd 0 : 0
local two = inlist("`cmd'", "dimean", "diprop")
local prop = inlist("`cmd'", "iprop", "diprop")
if (!`two') syntax varlist(min=1 numeric) [, HSize(varname numeric) HGroup(varlist) CONF(string) LEVEL(real 95) DEC(int -1) GINDS(string asis)]
else syntax namelist(min=1) [, FILE1(string) FILE2(string) HSize1(string) HSize2(string) COND1(string) COND2(string) HGroup(string) ///
	CONF(string) LEVEL(real 95) TEST(string) DEC(int -1) DSTE(int 1) GINDS(string asis)]
if ("`conf'" == "") local conf ts
if (!inlist("`conf'", "ts", "lb", "ub")) {
	di as err "conf(`conf') is not possible: write ts (two-sided), lb (lower bound) or ub (upper bound)"
	exit 198
}
if (!inrange(`level', 10, 99.99)) {
	di as err "level() must be between 10 and 99.99"
	exit 198
}
_dasp_kern
if (!`two') {
	local names `varlist'
	if (`prop') {
		local hgroup `varlist'
		local names ""
	}
	local dists 1
}
else {
	local y1 : word 1 of `namelist'
	local y2 : word 2 of `namelist'
	if (`prop') {
		if ("`y2'" == "") local y2 `y1'
		if ("`y2'" != "`y1'") {
			di as err "diprop needs one variable: the variable of the categories, with the same name in the two distributions"
			exit 198
		}
		local hgroup `y1'
	}
	if ("`y2'" == "" | `: word count `namelist'' > 2) {
		di as err "dimean needs two variables: the one of the first distribution, then the one of the second distribution"
		exit 198
	}
	/* The two distributions are copied in two frames, dropped at the end of the command (an error too). */
	local fn1 `"`file1'"'
	local fn2 `"`file2'"'
	tempname _dasp_f1 _dasp_f2
	tempfile _dasp_m1 _dasp_m2
	_dasp_files `_dasp_f1' `_dasp_f2' `"`_dasp_m1'"' `"`_dasp_m2'"' `"`file1'"' `"`file2'"' "`y1' `hsize1' `hgroup'" "`y2' `hsize2' `hgroup'"
	local one = ((`"`file1'"' == "" & `"`file2'"' == "") | (`"`file1'"' == `"`file2'"'))
	local dists = cond(`one', 1, 2)
}
if ("`hgroup'" != "" & !`prop' & !`two' & `: word count `names'' > 1) {
	di as text "With hgroup(), only the first variable is used: `: word 1 of `names''"
	local names : word 1 of `names'
}
* ------------------------------------------------------------------------------------------------ the estimates of each distribution, or of the two on one sample
local df 0
local G : word count `hgroup'
forvalues d = 1/`dists' {
	preserve
	if (`two') {
		if (`"`file`d''"' != "") _dasp_use `"`file`d''"'
	}
	if ("`hgroup'" != "") _dasp_hgnum `hgroup'
	local W`d' ""
	quietly {
		svyset
		if ("`r(settings)'" == ", clear") svyset _n, vce(linearized)
		local W`d' "`r(wvar)'"
		_dasp_df
		local df`d' = r(N_units) - r(N_strata)
		local df = `df' + `df`d''
		* s1, s2: the size of the household, 0 outside the condition
		local js = cond(`two' & `dists' == 1, "1 2", "`d'")
		foreach j of local js {
			tempvar s`j'
			gen double `s`j'' = 1
			local h = cond(`two', "`hsize`j''", "`hsize'")
			if ("`h'" != "") replace `s`j'' = `h'
			if (`two') {
				if (`"`cond`j''"' != "") {
					capture replace `s`j'' = `s`j''*(`cond`j'')
					if (_rc) {
						noi di as err `"cond`j'(`cond`j''): this condition cannot be computed"'
						exit 198
					}
					count if `s`j'' != 0 & `s`j'' < .
					if (r(N) == 0) {
						noi di as err "cond`j'(): no observation of distribution `j'"
						exit 2000
					}
				}
			}
		}
		* the codes of the groups (of the categories)
		forvalues g = 1/`G' {
			levelsof `: word `g' of `hgroup'', local(lv)
			local c`g' : list c`g' | lv
		}
	}
	if (`dists' == 2 & `d' == 1) {
		restore
		* the codes of the second distribution too: a category can be absent from one of them
		preserve
		_dasp_use `"`file2'"'
		forvalues g = 1/`G' {
			qui levelsof `: word `g' of `hgroup'', local(lv)
			local o1 : list c`g' - lv
			local o2 : list lv - c`g'
			forvalues i = 1/2 {
				if ("`o`i''" != "") di as text "Note: `: word `g' of `hgroup'' = `o`i'': only in the `=cond(`i' == 1, "first", "second")' distribution"
			}
			local c`g' : list c`g' | lv
			local c`g' : list sort c`g'
		}
		restore
		preserve
		_dasp_use `"`file1'"'
		_dasp_mean_est, two(`two') prop(`prop') js(1) y1(`y1') y2(`y2') h1(`hsize1') h2(`hsize2') c1(`cond1') c2(`cond2') g(`hgroup') codes(`c1'|`c2'|`c3'|`c4'|`c5') out(_dasp_M1)
		restore
		continue
	}
	if (`dists' == 2) _dasp_mean_est, two(1) prop(`prop') js(2) y1(`y1') y2(`y2') h1(`hsize1') h2(`hsize2') c1(`cond1') c2(`cond2') g(`hgroup') codes(`c1'|`c2'|`c3'|`c4'|`c5') out(_dasp_M2)
	else if (`two') _dasp_mean_est, two(1) prop(`prop') js(1 2) y1(`y1') y2(`y2') h1(`hsize1') h2(`hsize2') c1(`cond1') c2(`cond2') g(`hgroup') codes(`c1'|`c2'|`c3'|`c4'|`c5') out(_dasp_M1)
	else _dasp_mean_est, two(0) prop(`prop') js(1) y1(`names') h1(`hsize') g(`hgroup') codes(`c1'|`c2'|`c3'|`c4'|`c5') out(_dasp_M1)
	* the variables of groups with their codes only: for the labels of the table
	if (`G') {
		quietly {
			keep `hgroup'
			keep in 1
			local m 1
			forvalues g = 1/`G' {
				local m = max(`m', `: word count `c`g''')
			}
			set obs `m'
			forvalues g = 1/`G' {
				local v : word `g' of `hgroup'
				recast double `v'
				replace `v' = .
				local i 0
				foreach c of local c`g' {
					local ++i
					replace `v' = `c' in `i'
				}
			}
		}
	}
	tempfile labs
	if (`G') qui save `labs'
	restore
}
if (`dists' == 2) {
	mata: _dk_difmat("_dasp_M1", "_dasp_M2")
	capture matrix drop _dasp_M2
}
* ------------------------------------------------------------------------------------------------ the tables
local nr = rowsof(_dasp_M1)
if (`dec' < 0) {
	mata: st_local("m", strofreal(max(abs(st_matrix("_dasp_M1")))))
	local dec = cond(`m' >= 1000, 2, 4)
}
local c1t "{col 5}"
local c2t "{col 26}:  "
local what = cond(`prop', "proportion (share of the population)", "mean" + cond("`hgroup'" != "" & !`two', " of `names'", ""))
di _n as result "`c1t'Estimate`c2t'`what'"
if (!`two') {
	if ("`hsize'" != "") di as text "`c1t'Household size`c2t'`hsize'"
	if ("`W1'" != "") di as text "`c1t'Sampling weight`c2t'`W1'"
	if ("`hgroup'" != "" & !`prop') di as text "`c1t'Group variable(s)`c2t'`hgroup'"
}
else {
	forvalues j = 1/2 {
		local f ""
		if (`"`fn`j''"' != "" & substr(`"`fn`j''"', 1, 2) != "__") local f `" (`fn`j'')"'
		di as text `"`c1t'Distribution `j'`c2t'`y`j''"' `"`=cond(`"`cond`j''"' != "", " if `cond`j''", "")'`f'`=cond("`hsize`j''" != "", ", size: `hsize`j''", "")'`=cond("`W`=min(`j', `dists')''" != "", ", weight: `W`=min(`j', `dists')''", "")'"'
	}
}
* one matrix for each variable of groups, and the population
local k 0
local mats ""
forvalues g = 1/`G' {
	local n : word count `c`g''
	matrix _ms_`g' = _dasp_M1[`=`k' + 1'..`=`k' + `n'', 1...]
	local mats `mats' _ms_`g'
	local k = `k' + `n'
}
if (!`prop') {
	matrix _ms_pop = _dasp_M1[`=`k' + 1'..`nr', 1...]
	if (!`two' & !`G') matrix rownames _ms_pop = `names'
	local mats `mats' _ms_pop
}
global dasp_gind ""
if (`"`ginds'"' != "") {
	local gn = cond(`prop', cond(`two', "Difference in the proportions (points of %)", "Proportion (%)"), cond(`two', "Difference in the mean", "Mean" + cond(`: word count `names'' == 1, " of `names'", "")))
	global dasp_gind `"iname("`gn'") `=cond(`prop', cond(`two', "fac(100)", "fac(100) positive"), "")' `ginds'"'
}
preserve
if (`G') qui use `labs', clear
local gro = (`G' > 0)
if (!`two') _dis_dasp_table `mats', df1(`df') level(`level') conf(`conf') hgroup(`hgroup') dec1(`dec') dec2(`dec') gro(`gro') pop(`=cond(`prop', 0, cond(`G', 1, 2))')
else if (`G' | `"`ginds'"' != "") {
	if (`prop') _dasp_tabest `mats', kind(two) df(`df') level(`level') conf(`conf') hgroup(`hgroup') dec1(`dec') dec2(`dec') gro(1) pop(0)
	else _dis_dasp_table_2d `mats', df(`df') level(`level') conf(`conf') hgroup(`hgroup') dec1(`dec') dec2(`dec') gro(`gro') test(`test') index(mean)
}
else {
	tempvar a b
	if (c(k) == 0 & _N == 0) qui set obs 1
	qui gen byte `a' = 0
	qui gen byte `b' = 0
	_dasp_dif_table `a' `b', name1("mean_D1") name2("mean_D2") m1(`=_dasp_M1[1, 1]') m2(`=_dasp_M1[1, 3]') s1(`=_dasp_M1[1, 2]') s2(`=_dasp_M1[1, 4]') ///
	df1(`df1') df2(`df`dists'') dif(`=_dasp_M1[1, 5]') sdif(`=_dasp_M1[1, 6]') level(`level') conf(`conf') indep(`=(`dists' == 1)') test(`test') dec(`dec')
}
restore
global dasp_gind ""
* ------------------------------------------------------------------------------------------------ the results kept in e()
local rn ""
forvalues g = 1/`G' {
	foreach c of local c`g' {
		local rn `rn' `: word `g' of `hgroup''_`=subinstr(subinstr("`c'", "-", "m", .), ".", "_", .)'
	}
}
if (!`prop') local rn `rn' `=cond(`two' | `G', "population", "`names'")'
matrix rownames _dasp_M1 = `rn'
* imean and iprop: the estimates of the table in e() (_dasp_epost); dimean and diprop, the matrices of before
if (!`two') {
	quietly count
	_dasp_epost `cmd', n(`r(N)') title(`=cond(`prop', "Proportion", "Mean")')
}
else {
	global dasp_tb_df1 "`df1'"
	global dasp_tb_df2 "`df`dists''"
	_dasp_epost `cmd', title(`=cond(`prop', "Difference between two distributions: proportion", "Difference between two distributions: mean")')
}
tempname A B C T
local tt = invttail(`df', (100 - `level')/100/cond("`conf'" == "ts", 2, 1))
if (!`two') {
	matrix `A' = _dasp_M1[1..., 1]
	matrix `B' = _dasp_M1[1..., 2]
	matrix colnames `A' = est
	matrix colnames `B' = std
	ereturn matrix est = `A'
	ereturn matrix std = `B'
}
else {
	forvalues j = 1/3 {
		matrix `T' = _dasp_M1[1..., `=2*`j' - 1'..`=2*`j'']
		local dj = cond(`dists' == 1 | `j' == 3, "`df'", "`df`=min(`j', `dists')''")
		local tj = invttail(`dj', (100 - `level')/100/cond("`conf'" == "ts", 2, 1))
		mata: _dk_addci("`T'", `tj')
		matrix rownames `T' = `rn'
		matrix colnames `T' = est std lb ub
		ereturn matrix `=word("d1 d2 di", `j')' = `T'
	}
}
ereturn scalar df = `df'
capture matrix drop _dasp_M1
capture matrix drop _ms_pop
forvalues g = 1/`G' {
	capture matrix drop _ms_`g'
}
end

* the matrix of the estimates: one row for each group of each variable of groups, then the population (or one row for each variable, or each category)
capture program drop _dasp_mean_est
program define _dasp_mean_est
version 15
syntax , TWO(int) PROP(int) JS(string) OUT(string) [Y1(string) Y2(string) H1(string) H2(string) C1(string) C2(string) G(string) CODES(string)]
quietly {
	svyset
	if ("`r(settings)'" == ", clear") svyset _n, vce(linearized)
	foreach j of local js {
		tempvar s`j'
		gen double `s`j'' = 1
		if ("`h`j''" != "") replace `s`j'' = `h`j''
		if (`"`c`j''"' != "") replace `s`j'' = `s`j''*(`c`j'')
		local v`j' ""
		local rest `"`codes'"'
		foreach v of local g {
			gettoken cs rest : rest, parse("|")
			while ("`cs'" == "|") {
				gettoken cs rest : rest, parse("|")
			}
			foreach c of local cs {
				tempvar n x
				gen double `n' = `s`j''*(`v' == `c')
				if (`prop') gen double `x' = `s`j''
				else {
					gen double `x' = `n'
					replace `n' = `n'*`=word("`y`j''", 1)'
				}
				local v`j' `v`j'' `n' `x'
			}
		}
		if (!`prop') {
			foreach y of local y`j' {
				tempvar n
				gen double `n' = `s`j''*`y'
				local v`j' `v`j'' `n' `s`j''
			}
		}
	}
}
if ("`js'" == "1 2") mata: _dk_mratio(tokens("`v1'"), tokens("`v2'"), "`out'")
else mata: _dk_mratio(tokens("`v`js''"), J(1, 0, ""), "`out'")
end
