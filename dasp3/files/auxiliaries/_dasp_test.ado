*! _dasp_test: the test of a value, for datest and for the option test() of the differences (DASP 3.10)
*! Conceived and programmed by Dr. Araar Abdelkrim, Universite Laval, Quebec, Canada (2006-2026)
capture program drop _dasp_test
program define _dasp_test, rclass
* est(), se(): the estimate and its standard error; value(): the value tested; df(): the degrees of freedom of Student, without it the normal distribution
* h1(): the test concerned, by H1: ne (or !=), two-tailed; gt (or >), right-tailed; lt (or <), left-tailed; without it, conf(): ts, lb or ub, in the same order
* what(): the text of the first line; name(): "diff", in H0 and H1; subject(): "the true difference", in the judgement
version 15
syntax, EST(real) SE(real) VALUE(real) [DF(string) SLEVEL(real 5) CONF(string) H1(string) WHAT(string) NAME(string) SUBJECT(string)]
if ("`h1'" != "") local conf = cond(inlist("`h1'", "gt", ">"), "lb", cond(inlist("`h1'", "lt", "<"), "ub", "ts"))
if ("`conf'" == "") local conf ts
if ("`name'" == "") local name "diff"
if ("`subject'" == "") local subject "the true difference"
local W 84
local st = ("`df'" != "")
local z = cond(`st', "t", "z")
local Z = cond(`st', "T", "Z")
local law "normal distribution"
if (`st') local law = "Degrees of freedom = " + strofreal(`df')
local a = `slevel'/100
_dasp_test_num v `value'
if (`se' >= . | `se' <= 0) {
	di as text " Test of H0: `name' = `v': no test, the standard error is 0 or missing."
	exit
}
local t = (`est' - `value')/`se'
if (`st') {
	local pl = 1 - ttail(`df', `t')
	local pu = ttail(`df', `t')
}
else {
	local pl = normal(`t')
	local pu = normal(-`t')
}
local p = min(1, 2*min(`pl', `pu'))
local k = cond("`conf'" == "ub", 1, cond("`conf'" == "lb", 3, 2))
local tail : word `k' of Left-tailed Two-tailed Right-tailed
local h0 : word `k' of ">=" "==" "<="
local h1 : word `k' of "<" "!=" ">"
local how : word `k' of "lower than" "different from" "greater than"
local pk : word `k' of `pl' `p' `pu'
local tt = strtrim(string(`t', "%9.4f"))
di as text " `what'" _col(`=`W' - 4 - strlen("`tt'") + 1') "`z' = " as res "`tt'"
di as text " Level of significance: `=strofreal(`slevel')'%" _col(`=`W' - strlen("`law'") + 1') "`law'" _n
_dasp_test_row `k' "Left-tailed test" "Two-tailed test" "Right-tailed test"
_dasp_test_row `k' "H0: `name' >= `v'" "H0: `name' == `v'" "H0: `name' <= `v'"
_dasp_test_row `k' "H1: `name' <  `v'" "H1: `name' != `v'" "H1: `name' >  `v'"
_dasp_test_row `k' "Pr(`Z' < `z') = " "Pr(|`Z'| > |`z'|) = " "Pr(`Z' > `z') = " `pl' `p' `pu'
foreach q in pl p pu {
	local d`q' = cond(``q'' <= `a', "Reject H0", "Do not reject H0")
}
_dasp_test_row `k' "`dpl'" "`dp'" "`dpu'"
local j1 = cond(`pk' <= `a', "Reject H0", "Do not reject H0") + " (p-value " + strtrim(string(`pk', "%6.4f")) + cond(`pk' <= `a', " <= ", " > ") + strtrim(string(`a', "%9.0g")) + ")"
local j1 = subinstr("`j1'", " .", " 0.", .)
local j1 = "`j1': " + cond(`pk' <= `a', "we keep H1.", "not enough evidence to keep H1.")
local j2 = cond(`pk' <= `a', "There is significant evidence that `subject' is `how' `v'.", "This does not mean that H0 is true.")
di as text _n " {bf:`tail' test, H1: `name' `h1' `v'}"
di as text " {bf:`j1'}"
di as text " `j2'"
di as text "{hline `W'}"
return scalar t = `t'
return scalar p = `p'
return scalar p_l = `pl'
return scalar p_u = `pu'
return local tail "`tail' test"
return local h0 "H0: `name' `h0' `v'"
return local h1 "H1: `name' `h1' `v'"
return local judge1 "`j1'"
return local judge2 "`j2'"
return local value "`v'"
end

capture program drop _dasp_test_num
program define _dasp_test_num
* a number as Stata writes it, with the 0 before the point, in the local `name'
version 15
args name x f
if ("`f'" == "") local f %10.0g
local s = strtrim(string(`x', "`f'"))
if (substr("`s'", 1, 1) == ".") local s "0`s'"
if (substr("`s'", 1, 2) == "-.") local s = "-0" + substr("`s'", 2, .)
c_local `name' "`s'"
end

capture program drop _dasp_test_row
program define _dasp_test_row
* three texts, each in the middle of a column of 28 characters, the k-th in bold and in blue (a link to the explanation: SMCL has no other blue); with three numbers, each one after its text
version 15
args k a b c x y z
local n = cond("`x'" != "", 6, 0)
local i 0
foreach u in a b c {
	local ++i
	local at = 28*(`i' - 1) + 1 + max(0, floor((28 - strlen("``u''") - `n')/2))
	local o = cond(`i' == `k', "{bf:{help datest##test:", "")
	local e = cond(`i' == `k', "}}", "")
	di as text _col(`at') "`o'``u''`e'" _c
	if (`n') {
		local q = string(`: word `i' of `x' `y' `z'', "%6.4f")
		di as res "`o'`q'`e'" _c
	}
}
di
end
