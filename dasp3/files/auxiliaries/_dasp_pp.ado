*! _dasp_pp: the points of the pro-poor curves of cpropoorp, cpropoord and gicur (DASP 3.10)
*! _dasp_pp y1 y2, what(prim|dual) [file1() file2() hsize1() hsize2() cond1() cond2() min() max() np() order() app() cons() crv() nona() smooth() band() level() conf()]
*! The matrix _pp: the point (z or p), the curve, its standard error, the lower and the upper bound; r(gr): the growth of the mean.
*! One sample (one file, or the data in memory): one design, the bounds with Student; two files: two samples, the variances
*! are added, the bounds with the normal law. The computations are in _dasp_kern.mata (_dk_ppprim, _dk_ppdual).
capture program drop _dasp_pp
program define _dasp_pp, rclass
version 15
syntax namelist(min=2 max=2), WHAT(string) [FILE1(string) FILE2(string) HSize1(string) HSize2(string) COND1(string) COND2(string) ///
	MIN(real 0) MAX(real 1) NP(int 101) ORDER(int 1) APP(string) CONS(real 0) CRV(int 1) NONA(string) SMOOTH(int 1) BAND(real -1) ///
	LEVEL(real 95) CONF(string) AT(string)]
tokenize `namelist'
local y1 `1'
local y2 `2'
if ("`conf'" == "") local conf ts
tempname f1 f2 S
tempfile m1 m2
_dasp_files `f1' `f2' `"`m1'"' `"`m2'"' `"`file1'"' `"`file2'"' "`y1' `hsize1'" "`y2' `hsize2'"
local lvl = (100 - `level')/100
if ("`conf'" == "ts") local lvl = `lvl'/2
local al = `order' - 1
local bd = cond(`band' > 0, `band', .)
_dasp_kern
preserve
local same = ((`"`file1'"' == "" & `"`file2'"' == "") | `"`file1'"' == `"`file2'"')
* the points
local Z `"(strtoreal(strofreal(`min' :+ (0..`np'-1) :* ((`max' - `min')/(`np' - 1)), "%21.15g")))"'
* xval(): the values asked, a row
if ("`at'" != "") local Z `"(st_matrix("`at'")')"'
if (`same') {
	if (`"`file1'"' != "") _dasp_use `"`file1'"'
	forvalues j = 1/2 {
		_dasp_pphs `j' "`hsize`j''" `"`cond`j''"'
	}
	quietly {
		svyset
		if ("`r(settings)'" == ", clear") svyset _n, vce(linearized)
		local w "`r(wvar)'"
		_dasp_df
		local crit = invttail(r(N_units) - r(N_strata), `lvl')
		forvalues j = 1/2 {
			tempvar fw`j'
			gen double `fw`j'' = __ths`j'
			if ("`w'" != "") replace `fw`j'' = `fw`j''*`w'
		}
	}
	if ("`what'" == "prim") mata: _dk_ppprim(0, "`y1'", "__ths1", "`y2'", "__ths2", "`fw2'", `Z', `al', "`app'", `cons', `crit', "", "`S'")
	else mata: _dk_ppdual(0, "`y1'", "__ths1", "`fw1'", "`y2'", "__ths2", "`fw2'", `Z'', `order', `crv', "`nona'", `smooth', `bd', `crit', "", "`S'")
}
else {
	if ("`nona'" != "") di as text "(two files: two samples; each distribution is ranked by itself)"
	local crit = invnormal(1 - `lvl')
	tempname S1
	forvalues j = 1/2 {
		if (`j' == 2) {
			restore
			preserve
		}
		_dasp_use `"`file`j''"'
		_dasp_pphs `j' "`hsize`j''" `"`cond`j''"'
		quietly {
			svyset
			if ("`r(settings)'" == ", clear") svyset _n, vce(linearized)
			local w "`r(wvar)'"
			tempvar fw`j'
			gen double `fw`j'' = __ths`j'
			if ("`w'" != "") replace `fw`j'' = `fw`j''*`w'
		}
		if (`j' == 1) {
			if ("`what'" == "prim") mata: _dk_ppprim(1, "`y1'", "__ths1", "", "", "", `Z', `al', "`app'", `cons', 0, "", "`S1'")
			else mata: _dk_ppdual(1, "`y1'", "__ths1", "`fw1'", "", "", "", `Z'', `order', `crv', "", 1, ., 0, "", "`S1'")
		}
		else {
			if ("`what'" == "prim") mata: _dk_ppprim(2, "", "", "`y2'", "__ths2", "`fw2'", `Z', `al', "`app'", `cons', `crit', "`S1'", "`S'")
			else mata: _dk_ppdual(2, "", "", "", "`y2'", "__ths2", "`fw2'", `Z'', `order', `crv', "", 1, ., `crit', "`S1'", "`S'")
		}
	}
}
restore
mata: _dk_keep("_pp", _dk_kept("`S'")); _dk_dropk("`S'"); _dk_dropk("`S1'")
if ("`what'" == "dual") return scalar gr = `gr'
end

* the size variable of distribution j, times its condition: __ths1, __ths2
capture program drop _dasp_pphs
program define _dasp_pphs
version 15
args j hs cond
capture drop __ths`j'
quietly gen double __ths`j' = 1
if ("`hs'" != "") quietly replace __ths`j' = `hs'
if (`"`cond'"' != "") {
	tempvar c
	quietly gen double `c' = (`cond')
	quietly replace __ths`j' = __ths`j'*`c'
	quietly count if `c' != 0 & `c' < .
	if (r(N) == 0) {
		di as error "With the condition(s) of distribution `j', the number of observations is 0."
		exit 2000
	}
}
end
