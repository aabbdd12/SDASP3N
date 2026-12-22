*! cpropoord: the dual pro-poor curves, with the quantiles or the generalised Lorenz curves of two distributions (DASP 3.10)
*! Conceived and programmed by Dr. Araar Abdelkrim, Universite Laval, Quebec, Canada (2006-2026)
*  The points are computed by _dasp_pp (_dasp_kern.mata: _dk_ppdual); the graph is drawn by _dasp_curve. gicur calls this program.
capture program drop cpropoord
program define cpropoord, rclass
version 15
* the estimates of the user (e()) are put aside, and given back at the end: a curve does not clear them; with xval(), the curve writes its own
tempname _ue
_estimates hold `_ue', restore nullok
global dasp_hold "`_ue'"
syntax namelist(min=2 max=2) [, FILE1(string) FILE2(string) HSize1(string) HSize2(string) COND1(string) COND2(string) ///
	CRV(int 1)  TYPE(string) NONA(string) SMOOTH(string) BAND(real -1) MIN(string) MAX(string) PARTition(string) ///
	LEVEL(real 95) CONF(string) LRES(int 0) DEC(string) SRES(string) DGRA(int 1) DHOL(int 1) SGRA(string) EGRA(string) GIC XVAL(string) *]
* options of earlier versions that did nothing: refused
foreach _o in app {
	if regexm(lower(`" `options' "'), "[ ]`_o'([(]|[ ])") {
		di as error "option `_o'() not allowed"
		exit 198
	}
}
if (!inrange(`crv', 1, 6)) {
	di as err "crv() must be 1, 2, 3 (with the quantiles) or 4, 5, 6 (with the generalised Lorenz curves)"
	exit 198
}
local order = 1 + (`crv' > 3)
local c = `crv' - 3*(`crv' > 3)
if ("`nona'" == "anon") local nona ""
if (!inlist("`nona'", "", "initial", "final")) {
	di as err "nona(`nona') is not possible: write initial or final"
	exit 198
}
if ("`smooth'" == "") local smooth yes
if (!inlist("`smooth'", "yes", "no")) {
	di as err "smooth(`smooth') is not possible: write yes or no"
	exit 198
}
* xval(): the curve at given values, with its standard error, in a table (no graph)
local xv = ("`xval'" != "")
if (`xv' & (`lres' == 1 | `"`sres'`sgra'`egra'"' != "")) {
	di as err "xval() gives a table: lres(), sres(), sgra() and egra() are for the curves"
	exit 198
}
if (`xv') {
	capture numlist "`xval'", sort range(>=0 <=1)
	if (_rc) {
		di as err "xval() must be one or more values of p, between 0 and 1"
		exit 198
	}
	local xval "`r(numlist)'"
}
if (`"`min'"' == "") local min 0
if (`"`max'"' == "") local max 1
if ("`conf'" == "") local conf ts
_dasp_cvchk, conf(`conf') dci(yes) level(`level') partition(`partition') min(`min') max(`max') low(0) upp(1)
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
_dasp_pp `namelist', what(dual) file1(`file1') file2(`file2') hsize1(`hsize1') hsize2(`hsize2') cond1(`cond1') cond2(`cond2') ///
	min(`min') max(`max') np(`np') order(`order') crv(`c') nona(`nona') smooth(`=("`smooth'" == "yes")') band(`band') level(`level') conf(`conf') `atopt'
local gr = r(gr)
return scalar gr = `gr'
preserve
quietly {
	drop _all
	mata: _dk_tosv("_pp", "_pp")
	rename (_pp1 _pp2 _pp3 _pp4 _pp5) (_corx _dif _std _lb _ub)
}
local mylist "_corx _dif _std `=cond("`conf'"=="ub", "", "_lb")' `=cond("`conf'"=="lb", "", "_ub")'"
label variable _corx "Percentiles (p)"
label variable _dif "Estimated difference"
label variable _std "Standard error"
label variable _lb "Lower bound (`level'%)"
label variable _ub "Upper bound (`level'%)"
if (`lres' == 1) _dasp_cvlist _dif, x(_corx) ste(_std) `=cond("`conf'"=="ub", "", "low(_lb)")' `=cond("`conf'"=="lb", "", "upp(_ub)")' level(`level') dec(`dec')
* the line of reference: the growth of the mean for a growth curve (crv 2 and 5), else no difference
tempvar nl
if (`c' == 2) {
	qui gen double `nl' = `gr'
	label variable `nl' "Growth of the mean"
	local rl `"ref(`nl') refleg ropts(lcolor(navy) lpattern(longdash) `hor_line_opts')"'
}
else {
	qui gen double `nl' = 0
	label variable `nl' "No difference"
	if (`dhol' == 1) local rl `"ref(`nl') ropts(`hor_line_opts')"'
}
local e = cond(`order' == 1, "Q", "GL")
local f1 "`e'{subscript:1}(p)"
local f2 "`e'{subscript:2}(p)"
local fo = cond(`c' == 1, "`f2' - `f1'", cond(`c' == 2, "`f2'/`f1' - 1", "`f2'/`f1' - μ{subscript:2}/μ{subscript:1}"))
local yt = cond(`c' == 1, "Difference", cond(`c' == 2, "Growth rate", "Difference of growth"))
if ("`gic'" != "") local ti "Growth incidence curve"
else local ti "`=cond("`nona'" == "", "", "Non-anonymous ")'`=cond(`c' == 3, "relative", "absolute")' pro-poor curve"
local ti = upper(substr("`ti'", 1, 1)) + substr("`ti'", 2, .)
local st "`=cond("`nona'" == "", "", "Reference: the `nona' period; ")'`=cond("`gic'" != "", "", "`=cond("`nona'" == "", "O", "o")'rder s = `order': ")'`fo'"
if (`xv') {
	mata: _dk_keep("_xvd", st_data(., ("_corx", "_dif", "_std", "_lb", "_ub")))
	_dasp_xvtab _xvd, cmd(cpropoord) names(`"Difference"') values(`xval') xname(p) what(`=subinstr(subinstr(subinstr("`fo'", "{subscript:", "_", .), "}", "", .), uchar(956), "m", .)') title(`ti') level(`level') conf(`conf') dec(`dec')
	return add
	exit
}
* no standard error (nona at the order 1 without smooth): the curve alone
qui count if _std < .
local band = cond(r(N), "low(_lb) upp(_ub)", "")
if (`dgra' != 0 | `"`sgra'`egra'"' != "") {
	_dasp_curve _dif, dif x(_corx) `band' conf(`conf') level(`level') title("`ti'") subtitle("`st'") ///
		ytitle("`yt'") xtitle("Percentiles (p)") min(`min') max(`max') `rl' sgra(`"`sgra'"') egra(`"`egra'"') ///
		aopts(`conf_area_opts') bopts(`conf_line_opts') lopts(`dif_line_opts') opts(`options')
}
if (`"`sres'"' != "") {
	keep `mylist'
	label data "`=cond("`gic'" != "", "gicur", "cpropoord")': the points of the curve"
	qui save `"`sres'"', replace
}
end
