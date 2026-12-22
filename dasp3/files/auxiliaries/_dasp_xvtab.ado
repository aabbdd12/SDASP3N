*! _dasp_xvtab: the curves at given values, with the option xval(): a table and the results (DASP 3.10)
*! _dasp_xvtab M1 [M2 ...], names(`"n1"' `"n2"') values(numlist) xname(p) what(L(p)) [title() group(var) pop band(H) nose ...]
*  Each matrix is one curve: one row for each value; the columns: the value, the estimate, its standard error, the lower and the upper
*  bound. With pop, the first matrix is the curve of the population: it comes last in the table. One table for each value. r(est), r(se), r(lb), r(ub): one row for each curve, one column for each value. share: the bounds are kept between 0 and 1.
capture program drop _dasp_xvtab
program define _dasp_xvtab, rclass
version 15
syntax namelist, NAMes(string asis) VALues(numlist) XName(string) WHAT(string) [TITle(string) GRoup(string) POP BAND(string) NOSE ///
	HSize(string) RANK(string) LEVel(real 95) CONF(string) DEC(string) NOTEL(string) NOTEV(string) SHARE CMD(string)]
if ("`conf'" == "") local conf ts
local K : word count `namelist'
local nv : word count `values'
* the names of the curves, in the order of the matrices
forvalues k = 1/`K' {
	gettoken n`k' names : names
}
* the points kept by the routines of Mata (_dk_keep), or Stata matrices: copied into Stata matrices
local mm ""
foreach M of local namelist {
	tempname T
	mata: if (asarray_contains(*_dk_kp(), "`M'")) { st_matrix("`T'", _dk_kept("`M'")); _dk_dropk("`M'"); } else st_matrix("`T'", st_matrix("`M'"))
	local mm `mm' `T'
}
local namelist `mm'
* the values, written with their 0: 0.3, not .3
local vs ""
foreach v of local values {
	local s = string(`v', "%18.0g")
	if (substr("`s'", 1, 1) == ".") local s "0`s'"
	if (substr("`s'", 1, 2) == "-.") local s "-0`=substr("`s'", 2, .)'"
	local vs `vs' `s'
}
local values `vs'
qui svyset
local w "`r(wvar)'"
di _n as result "{col 5}Estimate         :  `what'`=cond("`title'" != "", ", `title'", "")'"
di as text "{col 5}Values of `=substr("`xname'" + 7*" ", 1, 7)':  `values'"
if ("`hsize'" != "") di as text "{col 5}Household size   :  `hsize'"
if ("`w'" != "") di as text "{col 5}Sampling weight  :  `w'"
if ("`rank'" != "") di as text "{col 5}Ranking variable :  `rank'"
if ("`group'" != "") di as text "{col 5}Group variable   :  `group'"
if (`"`notel'"' != "") di as text `"{col 5}`notel'{col 22}:  `notev'"'
* the decimals: 4; 2 for large numbers, as lres(1); more for the numbers below 0.01 (a density)
if ("`dec'" == "") {
	local m 0
	foreach M of local namelist {
		mata: st_local("m", strofreal(max((`m', max(abs(st_matrix("`M'")[., 2]))))))
	}
	local dec = cond(`m' >= 1000 & `m' < ., 2, cond(`m' > 0 & `m' < 0.01, min(12, 4 - floor(log10(`m'))), 4))
}
local f %18.`dec'f
local se = ("`nose'" == "")
local bd = ("`band'" != "")
tempname E S L U
matrix `E' = J(`K', `nv', .)
matrix `S' = `E'
matrix `L' = `E'
matrix `U' = `E'
local cn ""
forvalues j = 1/`nv' {
	local v : word `j' of `values'
	local cn `"`cn' "`xname'=`v'""'
	* one table for each value
	if (`nv' > 1) di _n as res "  `xname' = `v'"
	_dasp_tab new, col(`=2 + 3*`se' + `bd'') group(`group') level(`level')
	_dasp_tab numfmt . `f' `=cond(`se', "`f' `f' `f'", "")' `=cond(`bd', "%12.4gc", "")'
	_dasp_tab titles "`=cond("`group'" != "", "Group", "Variable")'" "Estimate" `=cond(`se', `""STE" "LB" "UB""', "")' `=cond(`bd', "Bandwidth", "")'
	forvalues i = 1/`K' {
		* the population comes last
		local k = cond("`pop'" != "", cond(`i' == `K', 1, `i' + 1), `i')
		if ("`pop'" != "" & `i' == `K' & `K' > 1) _dasp_tab sep, mid
		local M : word `k' of `namelist'
		matrix `E'[`i', `j'] = `M'[`j', 2]
		local b = cond(`bd', "`band'[1,`k']", "")
		if (`se') {
			matrix `S'[`i', `j'] = `M'[`j', 3]
			matrix `L'[`i', `j'] = cond("`conf'" == "ub", ., `M'[`j', 4])
			matrix `U'[`i', `j'] = cond("`conf'" == "lb", ., `M'[`j', 5])
			* share: the bounds of a share are between 0 and 1
			if ("`share'" != "") {
				matrix `L'[`i', `j'] = cond(`L'[`i', `j'] < ., max(0, `L'[`i', `j']), .)
				matrix `U'[`i', `j'] = cond(`U'[`i', `j'] < ., min(1, `U'[`i', `j']), .)
			}
			_dasp_tab row `"`n`k''"' `E'[`i',`j'] `S'[`i',`j'] `L'[`i',`j'] `U'[`i',`j'] `b'
		}
		else _dasp_tab row `"`n`k''"' `E'[`i',`j'] `b'
	}
	_dasp_tab sep, bot
}
* the results in e() (_dasp_epost), with the standard errors: one estimate for each value and each curve, in the order of the tables;
* with several values, each value is an equation (p_0_3:Rural). The degrees of freedom: those whose critical value gives the bounds.
if (`se' & "`cmd'" != "") {
	capture matrix drop _dasp_tb
	local tbn ""
	local crit .
	forvalues j = 1/`nv' {
		local v : word `j' of `values'
		local eq = cond(`nv' > 1, strtoname("`xname'_`v'"), "")
		forvalues i = 1/`K' {
			local k = cond("`pop'" != "", cond(`i' == `K', 1, `i' + 1), `i')
			matrix _dasp_tb = nullmat(_dasp_tb) \ (`E'[`i', `j'], `S'[`i', `j'], `L'[`i', `j'], `U'[`i', `j'], ., ., ., ., .)
			local s = `S'[`i', `j']
			if (`crit' >= . & `s' > 0 & `s' < .) {
				local u = `U'[`i', `j']
				local l = `L'[`i', `j']
				if (`u' < . & ("`share'" == "" | `u' < 1)) local crit = (`u' - `E'[`i', `j'])/`s'
				else if (`l' < . & ("`share'" == "" | `l' > 0)) local crit = (`E'[`i', `j'] - `l')/`s'
			}
			local nm = strtoname(`"`n`k''"')
			if ("`eq'" != "") local nm `eq':`nm'
			local nb `nm'
			local q 1
			while `: list nm in tbn' {
				local ++q
				local nm `nb'_`q'
			}
			local tbn `tbn' `nm'
		}
	}
	local df .
	if (`crit' < .) {
		local a = cond("`conf'" == "ts", (100 - `level')/200, (100 - `level')/100)
		local lo 1
		local hi 100000000
		while (`hi' - `lo' > 1) {
			local mid = floor((`lo' + `hi')/2)
			if (invttail(`mid', `a') > `crit') local lo = `mid'
			else local hi = `mid'
		}
		local df = cond(abs(invttail(`lo', `a') - `crit') <= abs(invttail(`hi', `a') - `crit'), `lo', `hi')
	}
	global dasp_tb_names "`tbn'"
	global dasp_tb_kind "one"
	global dasp_tb_df "`df'"
	global dasp_tb_level "`level'"
	global dasp_tb_conf "`conf'"
	_dasp_epost `cmd', title(`"`what'"') xval(`values')
	* the e() of the user, put aside by the curve, is not given back: the curve has written its own
	if ("$dasp_hold" != "") capture _estimates drop $dasp_hold
}
local rn ""
forvalues i = 1/`K' {
	local k = cond("`pop'" != "", cond(`i' == `K', 1, `i' + 1), `i')
	local rn `"`rn' `"`=subinstr(subinstr(`"`n`k''"', ".", " ", .), ":", "", .)'"'"'
}
foreach M in E S L U {
	matrix rownames ``M'' = `rn'
	matrix colnames ``M'' = `cn'
}
return matrix est = `E'
if (`se') {
	return matrix se = `S'
	return matrix lb = `L'
	return matrix ub = `U'
}
return local xval "`values'"
end
