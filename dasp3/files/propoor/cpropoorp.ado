*! cpropoorp: the primal pro-poor curves, the difference of two FGT curves (DASP 3.10)
*! Conceived and programmed by Dr. Araar Abdelkrim, Universite Laval, Quebec, Canada (2006-2026)
*  The points are computed by _dasp_pp (_dasp_kern.mata: _dk_ppprim); the graph is drawn by _dasp_curve.
capture program drop cpropoorp
program define cpropoorp, rclass
version 15
* the estimates of the user (e()) are put aside, and given back at the end: a curve does not clear them; with xval(), the curve writes its own
tempname _ue
_estimates hold `_ue', restore nullok
global dasp_hold "`_ue'"
syntax namelist(min=2 max=2) [, FILE1(string) FILE2(string) HSize1(string) HSize2(string) COND1(string) COND2(string) ///
	ORDER(real 1) APP(string) CONS(real 0) MIN(string) MAX(string) PARTition(string) LEVEL(real 95) CONF(string) ///
	LRES(int 0) DEC(string) SRES(string) DGRA(int 1) DHOL(int 1) SGRA(string) EGRA(string) XVAL(string) *]
* options of earlier versions that did nothing: refused
foreach _o in type {
	if regexm(lower(`" `options' "'), "[ ]`_o'([(]|[ ])") {
		di as error "option `_o'() not allowed"
		exit 198
	}
}
if ("`app'" == "") local app abs
if (!inlist("`app'", "abs", "rel")) {
	di as err "app(`app') is not possible: write abs (absolute) or rel (relative)"
	exit 198
}
if (`order' < 1 | `order' != int(`order')) {
	di as err "order() must be 1, 2, 3...: the order s of the curve, whose FGT index has alpha = s - 1"
	exit 198
}
if ("`app'" == "rel" & `cons' != 0) di as text "(cons() is for the absolute curve: it is not used with app(rel))"
* xval(): the curve at given values, with its standard error, in a table (no graph)
local xv = ("`xval'" != "")
if (`xv' & (`lres' == 1 | `"`sres'`sgra'`egra'"' != "")) {
	di as err "xval() gives a table: lres(), sres(), sgra() and egra() are for the curves"
	exit 198
}
if (`xv') {
	capture numlist "`xval'", sort range(>=0)
	if (_rc) {
		di as err "xval() must be one or more poverty lines, 0 or more"
		exit 198
	}
	local xval "`r(numlist)'"
	if (`"`max'"' == "") local max = max(1, `: word `: word count `xval'' of `xval'')
}
if (`"`min'"' == "") local min 0
if (`"`max'"' == "") {
	* without max(): the highest of the 95th percentiles of the two distributions, a round number
	_dasp_qmax `namelist', file1(`"`file1'"') file2(`"`file2'"') hsize1(`hsize1') hsize2(`hsize2') cond1(`"`cond1'"') cond2(`"`cond2'"')
	local max = r(max)
}
if ("`conf'" == "") local conf ts
_dasp_cvchk, conf(`conf') dci(yes) level(`level') partition(`partition') min(`min') max(`max')
local part = r(part)
if (`part' == 0) {
	di as err "partition() must be a number with the confidence intervals"
	exit 198
}
local np = `part' + 1
local atopt ""
if (`xv') {
	local np : word count `xval'
	tempname AT
	matrix `AT' = (`=subinstr("`xval'", " ", "\", .)')
	local atopt "at(`AT')"
}
_get_gropts, graphopts(`options') getallowed(conf_area_opts conf_line_opts dif_line_opts hor_line_opts)
local options `"`s(graphopts)'"'
foreach o in conf_area_opts conf_line_opts dif_line_opts hor_line_opts {
	local `o' `"`s(`o')'"'
}
_dasp_pp `namelist', what(prim) file1(`file1') file2(`file2') hsize1(`hsize1') hsize2(`hsize2') cond1(`cond1') cond2(`cond2') ///
	min(`min') max(`max') np(`np') order(`order') app(`app') cons(`cons') level(`level') conf(`conf') `atopt'
preserve
quietly {
	drop _all
	mata: _dk_tosv("_pp", "_pp")
	rename (_pp1 _pp2 _pp3 _pp4 _pp5) (_pline _dif _std _lb _ub)
}
local mylist "_pline _dif _std `=cond("`conf'"=="ub", "", "_lb")' `=cond("`conf'"=="lb", "", "_ub")'"
label variable _pline "Poverty line (z)"
label variable _dif "Estimated difference"
label variable _std "Standard error"
label variable _lb "Lower bound (`level'%)"
label variable _ub "Upper bound (`level'%)"
if (`lres' == 1) _dasp_cvlist _dif, x(_pline) ste(_std) `=cond("`conf'"=="ub", "", "low(_lb)")' `=cond("`conf'"=="lb", "", "upp(_ub)")' level(`level') dec(`dec')
tempvar nl
qui gen double `nl' = 0
label variable `nl' "No difference"
local al = `order' - 1
local p2 = cond("`app'" == "abs", cond(`cons' == 0, "z", "z + `cons'"), "z μ{subscript:2}/μ{subscript:1}")
if (`xv') {
	mata: _dk_keep("_xvd", st_data(., ("_pline", "_dif", "_std", "_lb", "_ub")))
	_dasp_xvtab _xvd, cmd(cpropoorp) names(`"Difference"') values(`xval') xname(z) what(`=cond("`app'" == "abs", cond(`cons' == 0, "P_2(z)", "P_2(z + `cons')"), "P_2(z m2/m1)")' - P_1(z), `=uchar(945)' = `al') title(`=cond("`app'" == "abs", "Absolute", "Relative")' pro-poor curve) level(`level') conf(`conf') dec(`dec')
	return add
	exit
}
if (`dgra' != 0 | `"`sgra'`egra'"' != "") {
	_dasp_curve _dif, dif x(_pline) low(_lb) upp(_ub) conf(`conf') level(`level') title("`=cond("`app'" == "abs", "Absolute", "Relative")' pro-poor curve") ///
		subtitle("Order s = `order': P{subscript:2}(`p2') - P{subscript:1}(z), with α = `al'") ytitle("Difference") xtitle("Poverty line (z)") ///
		min(`min') max(`max') `=cond(`dhol' == 1, "ref(`nl')", "")' sgra(`"`sgra'"') egra(`"`egra'"') ///
		aopts(`conf_area_opts') bopts(`conf_line_opts') lopts(`dif_line_opts') ropts(`hor_line_opts') opts(`options')
}
if (`"`sres'"' != "") {
	keep `mylist'
	label data "cpropoorp: the points of the pro-poor curve"
	qui save `"`sres'"', replace
}
end
