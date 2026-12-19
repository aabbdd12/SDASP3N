/*************************************************************************/
/* DASP  : Distributive Analysis Stata Package  (version 3.10)           */
/*************************************************************************/
/* Conceived and programmed by Dr. Araar Abdelkrim                       */
/* Universite Laval, Quebec, Canada                                      */
/* email : aabd@ecn.ulaval.ca                                            */
/*************************************************************************/
/* module  : hidja.ado                                                   */
/* Horizontal inequity: the decomposition of the redistributive effect   */
/* of Duclos, Jalbert and Araar (2003)                                   */
/*************************************************************************/

cap program drop hidja
program define hidja, rclass
version 15
syntax varlist(min=2 max=2 numeric) [if] [in] [, HSize(varname numeric) HGroup(varname numeric) RHO(real 2) ///
       EPSilon(real 0.5) BANDwidth(real -1) RELAX(real 0) DEGree(int 3) SE(string) NREP(int 200) SEED(string) ///
       LEVEL(real 95) CONF(string) DEC(int 6) NODOTS]

tokenize `varlist'
local X `1'
local N `2'
if `rho' < 1 {
    di as err "rho() must be 1 or more (1: the ranks do not count; 2: the usual Gini index)."
    exit 198
}
if `epsilon' < 0 {
    di as err "epsilon() must be 0 or more."
    exit 198
}
if !(`relax' >= 0 & `relax' < 1) {
    di as err "relax() must be between 0 (strict horizontal inequity) and 1 (1 not included)."
    exit 198
}
if !inlist(`degree', 0, 1, 2, 3) {
    di as err "degree() is the degree of the local polynomial: 0, 1, 2 or 3 (3 by default)."
    exit 198
}
if "`se'" == "" local se "boot"
if !inlist("`se'", "boot", "none") {
    di as err "se() is boot (bootstrap of the sampling design, the default) or none."
    exit 198
}
if "`se'" == "none" local nrep 0
if `nrep' == 1 | `nrep' < 0 {
    di as err "nrep() must be 2 or more (200 by default), or 0 for no standard error."
    exit 198
}
if "`conf'" == "" local conf "ts"
if !inlist("`conf'", "ts", "lb", "ub") {
    di as err "conf() is ts (two-sided), lb (lower-bounded) or ub (upper-bounded)."
    exit 198
}
if !(`level' > 0 & `level' < 100) {
    di as err "level() must be between 0 and 100."
    exit 198
}
if "`hgroup'" != "" _dasp_hgnum `hgroup'
_dasp_kern

qui svyset
local hweight "`r(wvar)'"

preserve
marksample touse
if "`hsize'" != "" markout `touse' `hsize'
if "`hgroup'" != "" markout `touse' `hgroup'
if "`hweight'" != "" markout `touse' `hweight'
qui count if `touse'
if r(N) < 3 error 2001
foreach v in `X' `N' {
    qui count if `v' <= 0 & `touse'
    if r(N) & `epsilon' >= 1 {
        di as err "With epsilon() of 1 or more, all the incomes must be positive: `v' has " r(N) " values of 0 or less."
        exit 459
    }
    qui count if `v' < 0 & `touse'
    if r(N) di as txt "Note: `v' has " r(N) " negative values. As with the Atkinson index, they count as 0 in the welfare."
}
* the observations that are left out keep their place in the sampling design, with a weight of 0
tempvar hs
qui gen double `hs' = cond(`touse', 1, 0)
if "`hsize'" != "" qui replace `hs' = `hsize' if `touse'
qui replace `X' = 0 if !`touse'
qui replace `N' = 0 if !`touse'

tempname G R
if "`hgroup'" != "" {
    qui tab `hgroup' if `touse', matrow(`G')
}
if "`seed'" != "" set seed `seed'
local djafail 0
local dots = ("`nodots'" == "" & `nrep' > 0)
if `dots' di as txt _n "Bootstrap of the sampling design, `nrep' replications (one dot: 10)"
mata: _dk_hidja("`X'", "`N'", "`hs'", "`hgroup'", "`G'", `rho', `epsilon', ///
      `=cond(`bandwidth' > 0, "`bandwidth'", ".")', `relax', `degree', `nrep', `dots', "`R'")
if `djafail' {
    di as txt "Note: for this sampling design (replicate weights, post-stratification, calibration or several stages with"
    di as txt "      a finite population correction), hidja gives the estimates only."
    local nrep 0
    mata: _dk_hidja("`X'", "`N'", "`hs'", "`hgroup'", "`G'", `rho', `epsilon', ///
          `=cond(`bandwidth' > 0, "`bandwidth'", ".")', `relax', `degree', 0, 0, "`R'")
}
qui count if `touse'
local nobs = r(N)
local ngr = colsof(`R') / 2
local p = 2 * `ngr' - 1

local nX : variable label `X'
local nN : variable label `N'
di as txt _n "{col 5}Horizontal inequity: Duclos, Jalbert and Araar (2003)"
di as txt "{col 5}Gross income    (X) :  `X'" cond("`nX'" != "", "  (`nX')", "")
di as txt "{col 5}Net income      (N) :  `N'" cond("`nN'" != "", "  (`nN')", "")
if "`hsize'" != "" di as txt "{col 5}Household size      :  `hsize'"
if "`hweight'" != "" di as txt "{col 5}Sampling weight     :  `hweight'"
if "`hgroup'" != "" di as txt "{col 5}Group variable      :  `hgroup'"
di as txt "{col 5}Observations        :  `nobs'"
marksample _all, novarlist
qui count if `_all' & !`touse'
local nmiss = r(N)
if `nmiss' > 0 di as text "{col 5}Warning             : " `nmiss' " observation" cond(`nmiss' == 1, "", "s") " with missing values left out"
di as txt "{col 5}Parameters          :  epsilon = " %-5.2f `epsilon' "  rho = " %-5.2f `rho'
di as txt "{col 5}Expected net income :  " cond(`degree' == 0, "local mean", "local polynomial of degree `degree'") ///
   ", bandwidth = " %7.5f `R'[16, `p'] " x mean of X"
if `relax' > 0 di as txt "{col 5}Horizontal inequity :  relaxed, lambda = " %4.2f `relax'
if `nrep' > 0 di as txt "{col 5}Standard errors     :  Rao-Wu bootstrap of the sampling design, `nrep' replications"

local names `""I(X)" "I(N)" "I(N|rank of X)" "I(E[N|X])" "Redistributive effect dI" "Vertical equity V" "Horizontal inequity H" "Reranking R" "mu_F" "mu_NR" "mu_NH" "Cost of inequality dC" "Vertical V*" "Horizontal H*" "Reranking R*""'
local cv = invnormal(cond("`conf'" == "ts", 1 - (100 - `level') / 200, `level' / 100))
local w 34
local line "{col 3}{hline `w'}{c +}{hline 64}"
di as txt "{col 3}{hline `w'}{c TT}{hline 64}"
di as txt "{col 3}" %~`w's "Component" "{c |}" %16s "Estimate" %16s "STE" %16s "LB" %16s "UB"
forvalues i = 1 / 15 {
    if `i' == 1 local t "Inequality (Gini-Atkinson index)"
    if `i' == 5 local t "dI = V - H - R"
    if `i' == 9 local t "Mean-equivalent incomes (mean = 1)"
    if `i' == 12 local t "dC = V* - H* - R*"
    if inlist(`i', 1, 5, 9, 12) {
        di as txt "`line'"
        di as res "{col 3}" %-`w's "`t'"
    }
    local nm : word `i' of `names'
    _hidja_row `R' `i' `p' `cv' `conf' `dec' `w' "`nm'"
}
di as txt "{col 3}{hline `w'}{c BT}{hline 64}"

if "`hgroup'" != "" {
    di as txt _n "{col 5}The decomposition by group (standard errors below)"
    di as txt "{col 3}{hline 24}{c TT}{hline 72}"
    di as txt "{col 3}" %-24s "Group" "{c |}" %12s "I(X)" %12s "I(N)" %12s "dI" %12s "V" %12s "H" %12s "R"
    di as txt "{col 3}{hline 24}{c +}{hline 72}"
    forvalues k = 1 / `ngr' {
        local lb "Population"
        if `k' < `ngr' {
            local v = `G'[`k', 1]
            local lb : label (`hgroup') `v'
            if "`lb'" == "`v'" local lb "`hgroup' = `v'"
        }
        else di as txt "{col 3}{hline 24}{c +}{hline 72}"
        di as txt "{col 3}" %-24s abbrev("`lb'", 24) "{c |}" _c
        foreach i in 1 2 5 6 7 8 {
            di as res %12.`dec'f `R'[`i', 2 * `k' - 1] _c
        }
        di
        if `nrep' > 0 {
            di as txt "{col 3}" %-24s "" "{c |}" _c
            foreach i in 1 2 5 6 7 8 {
                di as txt %12.`dec'f `R'[`i', 2 * `k'] _c
            }
            di
        }
    }
    di as txt "{col 3}{hline 24}{c BT}{hline 72}"
}
di as txt "{col 3}I(N|rank of X): net incomes with the ranks of the gross incomes.  E[N|X]: expected net income, given the gross income."
di as txt "{col 3}Check of the smoothing: H with epsilon = 0 is " as res %9.6f `R'[17, `p'] as txt " (0 when the expected net incomes are well estimated)."

local rows ""
forvalues i = 1 / 15 {
    local r : word `i' of I_X I_N I_NP I_NE dI V H R muF muNR muNH dC Vs Hs Rs
    local rows `rows' `r'
    return scalar `r' = `R'[`i', `p']
    if `nrep' > 0 return scalar se_`r' = `R'[`i', `p' + 1]
}
return scalar band = `R'[16, `p']
return scalar check = `R'[17, `p']
return scalar N = `nobs'
tempname est ste
matrix `est' = J(`ngr', 15, .)
matrix `ste' = J(`ngr', 15, .)
forvalues k = 1 / `ngr' {
    forvalues i = 1 / 15 {
        matrix `est'[`k', `i'] = `R'[`i', 2 * `k' - 1]
        matrix `ste'[`k', `i'] = `R'[`i', 2 * `k']
    }
}
matrix colnames `est' = `rows'
matrix colnames `ste' = `rows'
local rn ""
forvalues k = 1 / `=`ngr' - 1' {
    local rn `rn' g`=`G'[`k', 1]'
}
matrix rownames `est' = `rn' Population
matrix rownames `ste' = `rn' Population
return matrix est = `est'
if `nrep' > 0 return matrix ste = `ste'
restore
end

cap program drop _hidja_row
program define _hidja_row
args R i p cv conf dec w nm
tempname e s
scalar `e' = cond(abs(`R'[`i', `p']) < 1e-12, 0, `R'[`i', `p'])
scalar `s' = `R'[`i', `p' + 1]
local lb = `e' - `cv' * `s'
local ub = `e' + `cv' * `s'
di as txt "{col 3}" %-`w's "  `nm'" "{c |}" as res %16.`dec'f `e' _c
if `s' >= . di
else {
    di as res %16.`dec'f `s' _c
    if "`conf'" == "ub" di as res %16s "." _c
    else di as res %16.`dec'f `lb' _c
    if "`conf'" == "lb" di as res %16s "."
    else di as res %16.`dec'f `ub'
}
end
