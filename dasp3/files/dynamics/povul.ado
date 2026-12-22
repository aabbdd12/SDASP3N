*! version 1.0.0  DASP 3.10
*! povul: vulnerability to poverty from one survey (Chaudhuri, Jalan and Suryahadi, 2002)
*!  step 1: ln(welfare) explained by the characteristics of the household
*!  step 2: the squared error explained by the same characteristics: the risk
*!  step 3 (default): both regressions again, with weights (feasible GLS, Amemiya)
*!  vulnerability: V = normal((ln z - x b) / sqrt(x t))
*!  vmodel(kernel): the variance of the shock is the kernel mean of e^2 among the households
*!  whose expected welfare x b is close, instead of a linear function of x
*!  vmodel(empirical): V is the share of the shocks of the neighbours (kernel on x b) that would
*!  put the household below the line, without the normal curve
*! Standard errors: analytic, by linearization of the whole procedure with the survey design.

capture program drop povul
program define povul, rclass
version 15
* the estimates of the user (e()) are put aside: given back at the end, unless the command leaves its own; the tables drawn are kept for e()
local _full0 `"`0'"'
tempname _ue
_estimates hold `_ue', restore nullok
global dasp_hold "`_ue'"
syntax varlist(min=2 numeric fv), PLine(real) [HSize(varname numeric) HGroup(varname numeric) ///
       TWOstage VLine(real -1) TEST(varname numeric) VGEN(name) DREGres DEC(integer 4) ///
       VModel(string) BWidth(real -1) COMpare FGT]

gettoken dep xvars : varlist
_fv_check_depvar `dep'
if `pline' <= 0 {
    di as error "pline() must be positive: the model explains the logarithm of welfare"
    exit 198
}
if `vline' != -1 & (`vline' <= 0 | `vline' >= 1) {
    di as error "vline() is a probability: between 0 and 1"
    exit 198
}
if "`vgen'" != "" confirm new variable `vgen'
if "`vmodel'" == "" local vmodel "linear"
if length("`vmodel'") >= 3 & strpos("linear", "`vmodel'") == 1 local vmodel "linear"
if length("`vmodel'") >= 3 & strpos("kernel", "`vmodel'") == 1 local vmodel "kernel"
if length("`vmodel'") >= 3 & strpos("empirical", "`vmodel'") == 1 local vmodel "empirical"
if !inlist("`vmodel'", "linear", "kernel", "empirical") {
    di as error "vmodel() is linear, kernel or empirical"
    exit 198
}
local vmod = ("`vmodel'" == "kernel")
local vemp = ("`vmodel'" == "empirical")
if `vemp' & "`compare'" != "" {
    di as error "compare goes with vmodel(linear) or vmodel(kernel)"
    exit 198
}

if `bwidth' != -1 & `bwidth' <= 0 {
    di as error "bwidth() must be positive"
    exit 198
}
if `bwidth' != -1 & !`vmod' & !`vemp' & "`compare'" == "" {
    di as error "bwidth() goes with vmodel(kernel), vmodel(empirical) or compare"
    exit 198
}

local fgls = ("`twostage'" == "")
tempvar touse
mark `touse'
markout `touse' `dep' `hsize' `hgroup' `test'
fvrevar `xvars', list
markout `touse' `r(varlist)'
qui svyset
local svyon = ("`r(settings)'" != ", clear")
foreach dv in `r(wvar)' `r(strata1)' `r(su1)' `r(fpc1)' {
    capture confirm variable `dv'
    if !_rc markout `touse' `dv'
}
qui count if !`touse'
local nmiss = r(N)
qui count if `touse' & `dep' <= 0
local nneg = r(N)
qui replace `touse' = 0 if `dep' <= 0
qui count if `touse'
if r(N) == 0 {
    di as error "no observation without missing values"
    exit 2000
}
local nobs = r(N)
qui count
local nout = r(N) - `nobs'

preserve
qui keep if `touse'
if !`svyon' qui svyset _n, vce(linearized)
qui svyset
local wvar "`r(wvar)'"
tempvar hs w om lny poor e2 obs
qui gen double `hs' = 1
if "`hsize'" != "" qui replace `hs' = `hsize'
qui gen double `w' = 1
if "`wvar'" != "" qui replace `w' = `wvar'
qui gen double `om' = `w' * `hs'
qui gen double `lny' = ln(`dep')
qui gen byte `poor' = (`dep' < `pline')
qui gen long `obs' = _n

/* ------------------------------------------- the terms of the model, as Stata expands them */
qui regress `lny' `xvars' [aw = `om']
tempname bb om1
matrix `bb' = e(b)
local cn : colnames `bb'
_ms_omit_info `bb'
matrix `om1' = r(omit)
* fvrevar on the whole list (term by term, 2.region alone would be taken as the base);
* its variables follow the columns of e(b): keep those regress did not leave out
fvrevar `xvars'
local all `r(varlist)'
if `: word count `all'' != `: word count `cn'' - 1 {
    di as error "povul: the terms of the model could not be matched; please report it"
    exit 198
}
local X ""
local i = 0
foreach c of local cn {
    local ++i
    if `om1'[1, `i'] == 0 & "`c'" != "_cons" local X "`X' `: word `i' of `all''"
}
if "`X'" == "" {
    di as error "the model has no variable left"
    exit 198
}

/* ---------------------------------------------------------------- the groups */
tempvar gcode
qui gen long `gcode' = 0
local ng = 0
if "`hgroup'" != "" {
    qui levelsof `hgroup', local(gl)
    local ng : word count `gl'
    local i = 0
    foreach g of local gl {
        local ++i
        qui replace `gcode' = `i' if `hgroup' == `g'
    }
}
tempvar ptest
if "`test'" != "" qui gen byte `ptest' = (`test' < `pline')

/* ------------------------------------------------------------------ Mata does the work */
_dasp_kern
tempvar V
qui gen double `V' = .
local nu = 11 + 4 * `ng'
local f1 = 10 + 4 * `ng'
local f2 = 11 + 4 * `ng'
forvalues j = 1/`nu' {
    tempvar u`j'
    qui gen double `u`j'' = 0
    local ulist "`ulist' `u`j''"
}
tempname R
tempvar kw
qui gen double `kw' = .
tempname SE
mata: _povul_fit("`lny'", "`X'", "`om'", "`hs'", "`poor'", "`gcode'", `ng', ln(`pline'), `fgls', `vline', "`V'", "`ulist'", "`R'", `vmod' + 2 * `vemp', `bwidth', "`kw'")
local nneg2 = r(nnegvar)
local h = r(h)
local limit = r(limit)
local vbw = r(vbandwidth)
local ebw = r(ebandwidth)

/* compare: the other model of the variance, on the same sample; the difference of the two
   estimates is linearized by the difference of their u, and the design gives its variance */
if "`compare'" != "" {
    local ulist2 ""
    forvalues j = 1/`nu' {
        tempvar v`j'
        qui gen double `v`j'' = 0
        local ulist2 "`ulist2' `v`j''"
    }
    tempvar V2 kw2
    qui gen double `V2' = .
    qui gen double `kw2' = .
    tempname R2
    mata: _povul_fit("`lny'", "`X'", "`om'", "`hs'", "`poor'", "`gcode'", `ng', ln(`pline'), `fgls', `vline', "`V2'", "`ulist2'", "`R2'", 1 - `vmod', `bwidth', "`kw2'")
    if !`vmod' local vbw = r(vbandwidth)
    local nneg3 = r(nnegvar)
    local dlist ""
    forvalues j = 1/11 {
        local k = cond(`j' <= 9, `j', `j' + 4 * `ng')
        tempvar dd`j'
        if `vmod' qui gen double `dd`j'' = `u`k'' - `v`k''
        else      qui gen double `dd`j'' = `v`k'' - `u`k''
        local dlist "`dlist' `dd`j''"
    }
    qui svy: total `dlist'
    tempname VD CM
    matrix `VD' = e(V)
    local dfc = e(df_r)
    matrix `CM' = J(11, 6, .)
    forvalues j = 1/11 {
        local k = cond(`j' <= 9, `j', `j' + 4 * `ng')
        if `vmod' {
            matrix `CM'[`j', 1] = `R2'[1, `k']
            matrix `CM'[`j', 2] = `R'[1, `k']
        }
        else {
            matrix `CM'[`j', 1] = `R'[1, `k']
            matrix `CM'[`j', 2] = `R2'[1, `k']
        }
        matrix `CM'[`j', 3] = `CM'[`j', 2] - `CM'[`j', 1]
        local sd = sqrt(`VD'[`j', `j'])
        if `sd' > 1e-12 {
            matrix `CM'[`j', 4] = `sd'
            matrix `CM'[`j', 5] = `CM'[`j', 3] / `sd'
            matrix `CM'[`j', 6] = 2 * ttail(`dfc', abs(`CM'[`j', 5]))
        }
    }
}

/* --------------------------------------------- standard errors: the design does the rest */
qui svy: total `ulist'
local df = e(df_r)
tempname VV
matrix `VV' = e(V)
matrix `SE' = J(1, `nu', .)
forvalues j = 1/`nu' {
    matrix `SE'[1, `j'] = sqrt(`VV'[`j', `j'])
}

/* -------------------------------------------------------------------- the regressions */
if "`dregres'" != "" {
    di
    di as text " Step 1: ln(`dep') explained by the characteristics"
    regress `lny' `xvars' [aw = `om']
    tempvar ee d1 d2
    qui predict double `ee', residuals
    qui gen double `e2' = `ee'^2
    if `vmod' | `vemp' {
        if `fgls' {
            tempvar w3
            qui gen double `w3' = `om' * `kw'
            di
            di as text " Step 3: ln(`dep') again, weighted by 1 / (kernel variance of step 2)"
            regress `lny' `xvars' [aw = `w3']
        }
        if `vmod' di as text " (The variance of the shock is a kernel mean of the squared errors: no regression.)"
        else di as text " (The shocks are those of the neighbours, by a kernel: no regression.)"
    }
    else {
    di
    di as text " Step 2: the squared error explained by the same characteristics (the risk)"
    regress `e2' `xvars' [aw = `om']
    }
    if `fgls' & !`vmod' & !`vemp' {
        qui predict double `d1', xb
        tempvar w3 w4
        qui gen double `w3' = `om' / `d1'^2 if `d1' > 0
        di
        di as text " Step 3: the risk again, weighted by 1 / (step-2 variance)^2"
        regress `e2' `xvars' [aw = `w3'] if `d1' > 0
        qui predict double `d2', xb
        qui gen double `w4' = `om' / `d2' if `d1' > 0 & `d2' > 0
        di
        di as text " Step 4: ln(`dep') again, weighted by 1 / (step-3 variance)"
        regress `lny' `xvars' [aw = `w4'] if `d1' > 0 & `d2' > 0
    }
    di as text " (The standard errors of these regressions are Stata's; the tables below use the design.)"
}

/* --------------------------------------------------------------------------- display */
di
di as text "{hline 78}"
di as text " Vulnerability to poverty (povul)"
di as text "{hline 78}"
di as text " Welfare               :" _col(26) as result %28s "`dep'"
di as text " Poverty line          :" _col(26) as result %28s strtrim(string(`pline', "%12.2f"))
di as text " # of observations     :" _col(26) as result %28s strtrim(string(`nobs', "%12.0f"))
if "`wvar'" != "" di as text " Sampling weight       :" _col(26) as result %28s "`wvar'"
if "`hsize'" != "" di as text " Household size        :" _col(26) as result %28s "`hsize'"
local mname = cond(`fgls', "three steps (FGLS)", "two steps")
di as text " Estimation            :" _col(26) as result %28s "`mname'"
if `vmod' | `vemp' {
    local vbs = cond(`vmod', "kernel", "empirical") + ", bandwidth " + strtrim(string(`vbw', "%9.4f"))
    di as text " Variance of the shock :" _col(26) as result %28s "`vbs'"
}
else      di as text " Variance of the shock :" _col(26) as result %28s "linear in x"
if `vemp' {
    local ebs = strtrim(string(`ebw', "%9.4f"))
    di as text " Bandwidth of the shock:" _col(26) as result %28s "`ebs'"
}
if `nmiss' > 0 di as text " Warning : " `nmiss' " observation" cond(`nmiss' == 1, "", "s") " with missing values left out"
if `nneg' > 0 di as text " (`nneg' observations with welfare <= 0 are left out: the model uses its logarithm)"
if `nneg2' > 0 di as text " (`nneg2' observations with a predicted variance <= 0: no vulnerability for them)"

local lab_lim = cond(`vline' == -1, "the poverty rate", "vline()")
di
di as text " Table 1: vulnerability, with the poverty rate of the same period"
_povul_head "" "Estimate" "STE"
_povul_row "Mean vulnerability" `R' `SE' 1 `dec'
_povul_row "Poverty rate" `R' `SE' 2 `dec'
di as text "{hline 37}{c +}{hline 30}"
_povul_row "Vulnerable (V >= limit)" `R' `SE' 3 `dec'
_povul_row "  expected below the line" `R' `SE' 4 `dec'
_povul_row "  by the risk only" `R' `SE' 5 `dec'
di as text "{hline 37}{c BT}{hline 30}"
if !`vemp' {
di as text " Limit: " as result %6.4f `limit' as text " (`lab_lim'). Expected below the line: V >= 0.5 too."
di as text " By the risk only: vulnerable, but the expected welfare is above the line."
}
else {
di as text " Limit: " as result %6.4f `limit' as text " (`lab_lim')."
di as text " Second row: V >= 0.5 too, more likely poor than not (with the shocks of the"
di as text " neighbours, this is not exactly an expected welfare below the line)."
di as text " By the risk only: vulnerable, and V < 0.5."
}
if `limit' >= .5 di as text " (The limit is 0.5 or more: every vulnerable person has an expected welfare below the line.)"

di
di as text " Table 2: poor and vulnerable, four groups (share of the persons)"
_povul_head "" "Estimate" "STE"
_povul_row "Neither poor nor vulnerable" `R' `SE' 6 `dec'
_povul_row "Vulnerable, not poor" `R' `SE' 7 `dec'
_povul_row "Poor, not vulnerable" `R' `SE' 8 `dec'
_povul_row "Poor and vulnerable" `R' `SE' 9 `dec'
di as text "{hline 37}{c BT}{hline 30}"

if `ng' > 0 {
    di
    di as text " Table 3: by group (`hgroup')"
    di as text "{hline 21}{c TT}{hline 52}"
    di as text %20s "Group" " {c |}" %13s "Mean V" %13s "Poverty rate" %13s "Vulnerable" %13s "V >= 0.5"
    di as text "{hline 21}{c +}{hline 52}"
    local i = 0
    foreach g of local gl {
        local ++i
        local lab : label (`hgroup') `g'
        local lab = substr(`"`lab'"', 1, 19)
        local c = 9 + 4 * (`i' - 1)
        di as text %20s `"`lab'"' " {c |}" as result %13.`dec'f `R'[1,`c'+1] %13.`dec'f `R'[1,`c'+2] %13.`dec'f `R'[1,`c'+3] %13.`dec'f `R'[1,`c'+4]
        forvalues m = 1/4 {
            local s`m' = "(" + strtrim(string(`SE'[1, `c'+`m'], "%9.`dec'f")) + ")"
        }
        di as text %20s "" " {c |}" %13s "`s1'" %13s "`s2'" %13s "`s3'" %13s "`s4'"
    }
    di as text "{hline 21}{c BT}{hline 52}"
    di as text " Standard errors in parentheses. The model and the limit are those of the whole sample."
}

/* ------------------------------------------------------- the test with a later period */
if "`test'" != "" {
    tempvar cl
    qui gen byte `cl' = 1 + (`V' >= .1) + (`V' >= .25) + (`V' >= .5) if !missing(`V')
    tempname TT
    matrix `TT' = J(4, 3, .)
    qui sum `om' if !missing(`V'), meanonly
    local W = r(sum)
    forvalues c = 1/4 {
        qui sum `om' if `cl' == `c', meanonly
        local Wc = r(sum)
        if `Wc' > 0 {
            matrix `TT'[`c', 1] = `Wc' / `W'
            qui sum `V' [aw = `om'] if `cl' == `c', meanonly
            matrix `TT'[`c', 2] = r(mean)
            qui sum `ptest' [aw = `om'] if `cl' == `c', meanonly
            matrix `TT'[`c', 3] = r(mean)
        }
    }
    tempname T4 T5
    matrix `T4' = J(4, 1, .)
    tempvar vul
    qui gen byte `vul' = (`V' >= `limit') if !missing(`V')
    local r = 0
    foreach pv in 0 1 {
        foreach vv in 0 1 {
            local ++r
            qui sum `ptest' [aw = `om'] if `poor' == `pv' & `vul' == `vv', meanonly
            if r(N) > 0 matrix `T4'[`r', 1] = r(mean)
        }
    }
    /* the check: expected (the sum of V) and observed poor, out of 100 persons, for groups made with V only */
    matrix `T5' = J(3, 3, 0)
    local r = 0
    foreach cond in "`vul' == 1" "`vul' == 0" "!missing(`V')" {
        local ++r
        qui sum `om' if `cond', meanonly
        local Wr = r(sum)
        if `Wr' > 0 & `Wr' < . {
            matrix `T5'[`r', 1] = `Wr' / `W'
            qui sum `V' [aw = `om'] if `cond', meanonly
            matrix `T5'[`r', 2] = `Wr' / `W' * r(mean)
            qui sum `ptest' [aw = `om'] if `cond', meanonly
            matrix `T5'[`r', 3] = `Wr' / `W' * r(mean)
        }
    }
    di
    di as text " Table 4: the test: vulnerability announced, and poverty observed in `test'"
    di as text "{hline 21}{c TT}{hline 45}"
    di as text %20s "Announced V" " {c |}" %15s "Persons" %15s "Announced" %15s "Observed"
    di as text "{hline 21}{c +}{hline 45}"
    local n1 "below 10%"
    local n2 "10% to 25%"
    local n3 "25% to 50%"
    local n4 "50% and more"
    forvalues c = 1/4 {
        di as text %20s "`n`c''" " {c |}" as result %15.`dec'f `TT'[`c',1] %15.`dec'f `TT'[`c',2] %15.`dec'f `TT'[`c',3]
    }
    di as text "{hline 21}{c BT}{hline 45}"
    di as text " Persons: share in the class. Announced: mean vulnerability. Observed: the"
    di as text " poverty rate in `test'."
    di
    di as text " (No standard error here: the classes come from the estimated model.)"
    di
    di as text " Poverty rate in `test', for the four groups of Table 2:"
    di as text "   neither: " as result %6.`dec'f `T4'[1,1] as text "   vulnerable, not poor: " as result %6.`dec'f `T4'[2,1]
    di as text "   poor, not vulnerable: " as result %6.`dec'f `T4'[3,1] as text "   both: " as result %6.`dec'f `T4'[4,1]
    di
    di as text " Table 4b: the poor in `test', expected and observed, out of 100 persons"
    di as text "{hline 21}{c TT}{hline 45}"
    di as text %20s "" " {c |}" %15s "Persons" %15s "Poor expected" %15s "Poor observed"
    di as text "{hline 21}{c +}{hline 45}"
    local g1 "Vulnerable"
    local g2 "Not vulnerable"
    local g3 "All"
    forvalues r = 1/3 {
        if `r' == 3 di as text "{hline 21}{c +}{hline 45}"
        di as text %20s "`g`r''" " {c |}" as result %15.1f 100*`T5'[`r',1] %15.1f 100*`T5'[`r',2] %15.1f 100*`T5'[`r',3]
    }
    di as text "{hline 21}{c BT}{hline 45}"
    di as text " Poor expected: the sum of the chances V. A vulnerable person is not a poor"
    di as text " person of tomorrow: the model says how many, not who. The check uses groups"
    di as text " made with V (the characteristics); a group cut by the poverty of the same"
    di as text " period carries its shock, which the model does not know."
    matrix rownames `TT' = c1 c2 c3 c4
    matrix colnames `TT' = persons announced observed
    matrix rownames `T4' = neither vulnerable poor both
    matrix rownames `T5' = vulnerable not_vulnerable all
    matrix colnames `T5' = persons expected observed
    return matrix test_check = `T5'
    return matrix test = `TT'
    return matrix test_groups = `T4'
}

/* ---------------------------------------------------------------- the two models */
if "`compare'" != "" {
    di
    di as text " Table 5: the two models of the variance of the shock"
    di as text "{hline 25}{c TT}{hline 52}"
    di as text %24s "" " {c |}" %9s "Linear" %9s "Kernel" %9s "Diff." %9s "STE" %8s "t" %8s "P>|t|"
    di as text "{hline 25}{c +}{hline 52}"
    local c1 "Mean vulnerability"
    local c2 "Poverty rate"
    local c3 "Vulnerable (V >= limit)"
    local c4 "  expected below line"
    local c5 "  by the risk only"
    local c6 "Neither poor nor vuln."
    local c7 "Vulnerable, not poor"
    local c8 "Poor, not vulnerable"
    local c9 "Poor and vulnerable"
    local c10 "Depth: FGT(1)"
    local c11 "Severity: FGT(2)"
    local nshow = cond("`fgt'" != "", 11, 9)
    forvalues j = 1/`nshow' {
        local d = min(`dec', 4)
        local se = cond(missing(`CM'[`j', 4]), ".", strtrim(string(`CM'[`j', 4], "%9.`d'f")))
        local tt = cond(missing(`CM'[`j', 5]), ".", strtrim(string(`CM'[`j', 5], "%8.2f")))
        local pp = cond(missing(`CM'[`j', 6]), ".", strtrim(string(`CM'[`j', 6], "%8.4f")))
        di as text %24s "`c`j''" " {c |}" as result %9.`d'f `CM'[`j', 1] %9.`d'f `CM'[`j', 2] %9.`d'f `CM'[`j', 3] %9s "`se'" %8s "`tt'" %8s "`pp'"
        if `j' == 2 | `j' == 5 | `j' == 9 di as text "{hline 25}{c +}{hline 52}"
    }
    di as text "{hline 25}{c BT}{hline 52}"
    di as text " Diff.: kernel - linear. Both models use the same sample: the standard error"
    di as text " of the difference takes their covariance into account. A difference that is"
    di as text " not significant does not prove that both models are right; a significant one"
    di as text " says that at least one of them is not."
    if `nneg3' > 0 & `vmod' di as text " (The linear model gives no vulnerability to `nneg3' observations.)"
    if `nneg2' > 0 & !`vmod' di as text " (The linear model gives no vulnerability to `nneg2' observations.)"
}

/* ------------------------------------------- depth and severity of the vulnerability */
if "`fgt'" != "" {
di
di as text " Depth and severity of the vulnerability: the FGT of the chance of not being"
di as text " poor, the line being 1 - limit. FGT(a) = mean, over all the persons, of"
di as text " ((V - limit)/(1 - limit))^a, counted 0 when V <= limit; FGT(0) is the share"
di as text " of the vulnerable."
_povul_head "" "Estimate" "STE"
_povul_row "Vulnerable: FGT(0)" `R' `SE' 3 `dec'
_povul_row "Depth: FGT(1)" `R' `SE' `f1' `dec'
_povul_row "Severity: FGT(2)" `R' `SE' `f2' `dec'
di as text "{hline 37}{c BT}{hline 30}"
}

/* ------------------------------------------------------------------------- results */
tempname RR
matrix `RR' = (`R'[1, 1..9], `R'[1, `f1'..`f2'] \ `SE'[1, 1..9], `SE'[1, `f1'..`f2'])
matrix colnames `RR' = mean rate vulnerable low_mean risk_only neither vul_notpoor poor_notvul poor_vul fgt1 fgt2
matrix rownames `RR' = est ste
if `ng' > 0 {
    tempname GR
    matrix `GR' = J(`ng', 8, .)
    local gn ""
    local i = 0
    foreach g of local gl {
        local ++i
        local c = 9 + 4 * (`i' - 1)
        forvalues m = 1/4 {
            matrix `GR'[`i', 2*`m'-1] = `R'[1, `c'+`m']
            matrix `GR'[`i', 2*`m']   = `SE'[1, `c'+`m']
        }
        local gn "`gn' g`g'"
    }
    matrix rownames `GR' = `gn'
    matrix colnames `GR' = mean se_mean rate se_rate vulnerable se_vulnerable high se_high
    return matrix groups = `GR'
}
if "`vgen'" != "" {
    mata: _povul_V = st_data(., ("`obs'", "`V'"))
}
restore
if "`vgen'" != "" {
    qui gen double `vgen' = .
    tempvar id
    qui gen long `id' = sum(`touse') if `touse'
    mata: _povul_put("`vgen'", "`id'", _povul_V)
    label variable `vgen' "Vulnerability to poverty (povul)"
    mata: mata drop _povul_V
}
return scalar N = `nobs'
return scalar pline = `pline'
return scalar limit = `limit'
return scalar bandwidth = `h'
if `vmod' | `vemp' return scalar vbandwidth = `vbw'
if `vemp' return scalar ebandwidth = `ebw'
return local vmodel "`vmodel'"
if "`compare'" != "" {
    matrix rownames `CM' = mean rate vulnerable low_mean risk_only neither vul_notpoor poor_notvul poor_vul fgt1 fgt2
    matrix colnames `CM' = linear kernel diff ste t p
    return matrix compare = `CM'
    if !`vmod' return scalar vbandwidth = `vbw'
}
return scalar df_r = `df'
return scalar fgls = `fgls'
* the estimates in e() (_dasp_epost): the results of the table, est and ste
capture matrix drop _dasp_tb
forvalues i = 1/`=colsof(`RR')' {
    matrix _dasp_tb = nullmat(_dasp_tb) \ (`RR'[1, `i'], `RR'[2, `i'], ., ., ., ., ., ., .)
}
global dasp_tb_names : colnames `RR'
global dasp_tb_kind "one"
global dasp_tb_df "`df'"
global dasp_tb_level "95"
global dasp_tb_conf "ts"
local _N = `nobs'
return matrix results = `RR'
* the estimates of the tables, in e()
_dasp_epost povul, n(`_N') title(`"Vulnerability to poverty, from one survey"') cmdline(`"povul `_full0'"')
end

capture program drop _povul_head
program define _povul_head
args a b c
di as text "{hline 37}{c TT}{hline 30}"
di as text %36s "`a'" " {c |}" %15s "`b'" %15s "`c'"
di as text "{hline 37}{c +}{hline 30}"
end

capture program drop _povul_row
program define _povul_row
args lab R SE i dec
di as text %36s "`lab'" " {c |}" as result %15.`dec'f `R'[1, `i'] %15.`dec'f `SE'[1, `i']
end

version 15
mata:
mata set matastrict on

/* Every statistic T is linearized: T - T0 = sum over the sample of w_i * u_i,
   w the sampling weight. svy: total of the u gives the variance with the design.
   The u of the vulnerability statistics carry the estimation of the model:
   the IF of the coefficients (Pb, Pt) times the derivative of the statistic. */
void _povul_fit(string scalar sy, string scalar sx, string scalar som, string scalar shs,
                string scalar spoor, string scalar sg, real scalar ng, real scalar lz,
                real scalar fgls, real scalar vline, string scalar sV, string scalar su,
                string scalar sR, real scalar vmod, real scalar bw, string scalar skw)
{
    real colvector y, om, hs, p, g, e, e2, t1, b1, d1, k1, q, t2, d2, k2, r, b2, b, t
    real colvector s2, s, u, V, phi, keep, IFc, ker, kerh, sel, vk, wk
    real colvector um, ur, uv, ul, upv, unv
    real matrix X, iS, Pb1, Pt1, Pt2, Pb2, Pb, Pt, A, B, C, D, iS3, iS4, U, dVb, dVt
    real matrix KC, LC, PSI
    real colvector mu, Dk, sp, dVm, dVs, r3
    real scalar n, W, H, c, h, j, a, Wg, sd, iq, hv, gv, fa
    real matrix G1, G2
    real rowvector res

    y  = st_data(., sy)
    X  = (st_data(., tokens(sx)), J(rows(y), 1, 1))
    om = st_data(., som)
    hs = st_data(., shs)
    p  = st_data(., spoor)
    g  = st_data(., sg)
    n  = rows(y)

    /* step 1: ln(welfare) on the characteristics */
    iS  = invsym(cross(X, om, X))
    b1  = iS * cross(X, om, y)
    e   = y - X * b1
    e2  = e :^ 2
    Pb1 = (X :* (hs :* e)) * iS
    /* step 2: the squared error on the characteristics */
    t1  = iS * cross(X, om, e2)
    A   = cross(X, om :* (2 :* e), X)
    Pt1 = (X :* (hs :* (e2 - X * t1)) - Pb1 * A) * iS
    d1  = X * t1
    k1  = (d1 :> 0)
    hv  = .

    if (vmod) {
        /* the variance of the shock, by a kernel: the mean of e^2 among the households whose
           expected welfare x b is close (Gaussian kernel, bandwidth hv, weights om) */
        hv = (bw > 0 ? bw : _povul_silver(X * b1, om))
        if (fgls) {
            /* step 1 again, weighted by r = 1 / (kernel variance of step 1). In the
               linearization, the weights move too: dr_i = -r_i^2 ds1_i, and ds1_i comes from
               the kernel mean (each household j) and from b1; _povul_kterm gives both */
            mu  = X * b1
            _povul_ksum(mu, hv, (om, om :* e2), KC, LC)
            Dk  = KC[., 1]
            s2  = KC[., 2] :/ Dk
            sp  = (LC[., 2] - s2 :* LC[., 1]) :/ Dk
            r3  = 1 :/ s2
            st_store(., skw, r3)
            iS3 = invsym(cross(X, om :* r3, X))
            b   = iS3 * cross(X, om :* r3, y)
            q   = y - X * b
            Pb  = (X :* (hs :* r3 :* q)) * iS3
            Pb  = Pb + _povul_kterm(om :* q :* (-r3 :^ 2) :* X, X, om, hs, mu, e, e2, s2, sp, Dk,
                                    J(n, 1, 0), J(n, 1, 1), Pb1, hv) * iS3
        }
        else {
            b = b1; Pb = Pb1
        }
        mu  = X * b
        e   = y - mu
        e2  = e :^ 2
        if (vmod == 1) {
        _povul_ksum(mu, hv, (om, om :* e2), KC, LC)
        Dk  = KC[., 1]
        s2  = KC[., 2] :/ Dk
        sp  = (LC[., 2] - s2 :* LC[., 1]) :/ Dk
        keep = (s2 :> 0)
        st_numscalar("r(nnegvar)", sum(!keep))
        s   = sqrt(s2 :* keep + !keep)
        u   = (lz :- mu) :/ s
        V   = normal(u)
        phi = normalden(u)
        dVm = -phi :/ s
        dVs = -phi :* u :/ (2 :* s :^ 2)
        st_store(., sV, V :/ keep)
        V   = V :* keep
        }
        else {
            /* the empirical model: V_i = the share of the errors of the neighbours that put
               the household below the line; gv, the bandwidth that smooths the indicator in
               the linearization (Silverman's rule on the errors) */
            V    = _povul_ecdf(mu, e, om, lz, hv, Dk)
            keep = (Dk :> 0)
            st_numscalar("r(nnegvar)", sum(!keep))
            gv   = _povul_silver(select(e, keep), select(om, keep))
            st_numscalar("r(ebandwidth)", gv)
            st_store(., sV, V :/ keep)
            V    = editmissing(V, 0) :* keep
        }
        /* the model terms are added at the end, for all the statistics at once */
        dVb = J(n, cols(X), 0); dVt = dVb; Pt = dVb
    }
    else {
    if (fgls) {
        /* step 3: the squared error again, weighted by 1 / d1^2 */
        q   = k1 :/ (d1 :^ 2 + !k1)
        iS3 = invsym(cross(X, om :* q, X))
        t2  = iS3 * cross(X, om :* q, e2)
        B   = cross(X, om :* q :* (2 :* e), X)
        C   = cross(X, om :* k1 :* 2 :* (e2 - X * t2) :/ (d1 :^ 3 + !k1), X)
        Pt2 = (X :* (hs :* q :* (e2 - X * t2)) - Pb1 * B - Pt1 * C) * iS3
        d2  = X * t2
        k2  = k1 :* (d2 :> 0)
        /* step 4: ln(welfare) again, weighted by 1 / d2 */
        r   = k2 :/ (d2 + !k2)
        iS4 = invsym(cross(X, om :* r, X))
        b2  = iS4 * cross(X, om :* r, y)
        D   = cross(X, om :* k2 :* (y - X * b2) :/ (d2 :^ 2 + !k2), X)
        Pb2 = (X :* (hs :* r :* (y - X * b2)) - Pt2 * D) * iS4
        b = b2; t = t2; Pb = Pb2; Pt = Pt2; keep = k2; s2 = d2
    }
    else {
        b = b1; t = t1; Pb = Pb1; Pt = Pt1; keep = k1; s2 = d1
    }
    st_numscalar("r(nnegvar)", sum(!keep))

    /* the vulnerability and its derivatives */
    s   = sqrt(s2 :* keep + !keep)
    u   = (lz :- X * b) :/ s
    V   = normal(u)
    phi = normalden(u)
    dVb = -(phi :/ s) :* X
    dVt = -(phi :* u :/ (2 :* s :^ 2)) :* X
    st_store(., sV, V :/ keep)
    V   = V :* keep
    }
    st_numscalar("r(vbandwidth)", hv)

    /* the limit, and the bandwidth of the kernel that smooths the indicators */
    W   = sum(om :* keep)
    H   = sum(om :* keep :* p) / W
    c   = (vline == -1 ? H : vline)
    IFc = (vline == -1 ? hs :* keep :* (p :- H) :/ W : J(n, 1, 0))
    vk  = select(V, keep)
    wk  = select(om, keep)
    sd  = sqrt(variance(vk, wk))
    iq  = (_povul_q(vk, wk, .75) - _povul_q(vk, wk, .25)) / 1.349
    h   = 0.9 * min((sd, (iq > 0 ? iq : sd))) * sum(keep) ^ (-0.2)
    st_numscalar("r(h)", h)
    st_numscalar("r(limit)", c)
    ker  = keep :* normalden((V :- c) :/ h) :/ h
    kerh = keep :* normalden((V :- .5) :/ h) :/ h

    res = J(1, 11 + 4 * ng, .)
    um  = _povul_mean(res, 1, keep, om, hs, V, dVb, dVt, Pb, Pt, W)
    res[2] = H
    ur  = hs :* keep :* (p :- H) :/ W
    uv  = _povul_share(res, 3, keep, keep, om, hs, V, c, ker, dVb, dVt, Pb, Pt, W, IFc)
    /* of the vulnerable, those whose expected welfare is below the line: V >= max(limit, .5);
       when the limit is .5 or more, they are all of them, and none is vulnerable by the risk only */
    if (c < .5) ul = _povul_share(res, 4, keep, keep, om, hs, V, .5, kerh, dVb, dVt, Pb, Pt, W, J(n, 1, 0))
    else {
        ul = uv
        res[4] = res[3]
    }
    upv = _povul_share(res, 9, keep :* p, keep, om, hs, V, c, ker :* p, dVb, dVt, Pb, Pt, W, IFc)
    unv = _povul_share(res, 7, keep :* (1 :- p), keep, om, hs, V, c, ker :* (1 :- p), dVb, dVt, Pb, Pt, W, IFc)
    res[5] = res[3] - res[4]
    res[6] = 1 - H - res[7]
    res[8] = H - res[9]
    /* mean rate vulnerable low-mean risk-only neither vul-not-poor poor-not-vul poor-and-vul */
    U = (um, ur, uv, ul, uv - ul, -ur - unv, unv, ur - upv, upv, J(n, 4 * ng + 2, 0))

    for (j = 1; j <= ng; j++) {
        a   = 9 + 4 * (j - 1)
        sel = keep :* (g :== j)
        Wg  = sum(om :* sel)
        U[., a + 1] = _povul_mean(res, a + 1, sel, om, hs, V, dVb, dVt, Pb, Pt, Wg)
        res[a + 2]  = sum(om :* sel :* p) / Wg
        U[., a + 2] = hs :* sel :* (p :- res[a + 2]) :/ Wg
        U[., a + 3] = _povul_share(res, a + 3, sel, sel, om, hs, V, c, ker :* (g :== j), dVb, dVt, Pb, Pt, Wg, IFc)
        U[., a + 4] = _povul_share(res, a + 4, sel, sel, om, hs, V, .5, kerh :* (g :== j), dVb, dVt, Pb, Pt, Wg, J(n, 1, 0))
    }
    /* the FGT of the chance of not being poor, the line being 1 - c: mean of ((V - c)/(1 - c))^a, V > c;
       continuous in V for a = 1, 2, so no kernel is needed for its derivative */
    fa = 9 + 4 * ng
    G1 = _povul_fgt(res, fa + 1, 1, keep, om, hs, V, c, dVb, dVt, Pb, Pt, W, IFc)
    G2 = _povul_fgt(res, fa + 2, 2, keep, om, hs, V, c, dVb, dVt, Pb, Pt, W, IFc)
    U[., fa + 1] = G1[., 1]
    U[., fa + 2] = G2[., 1]
    if (vmod) {
        /* PSI: for each statistic, the weight of dV_i in its derivative (as in _povul_mean
           and _povul_share); the columns follow those of U */
        PSI = (om :* keep :/ W, J(n, 1, 0), om :* ker :/ W,
               (c < .5 ? om :* kerh :/ W : om :* ker :/ W), J(n, 5, 0), J(n, 4 * ng, 0), G1[., 2], G2[., 2])
        PSI[., 5] = PSI[., 3] - PSI[., 4]
        PSI[., 7] = om :* ker :* (1 :- p) :/ W
        PSI[., 6] = -PSI[., 7]
        PSI[., 9] = om :* ker :* p :/ W
        PSI[., 8] = -PSI[., 9]
        for (j = 1; j <= ng; j++) {
            a   = 9 + 4 * (j - 1)
            sel = keep :* (g :== j)
            Wg  = sum(om :* sel)
            PSI[., a + 1] = om :* sel :/ Wg
            PSI[., a + 3] = om :* ker :* (g :== j) :/ Wg
            PSI[., a + 4] = om :* kerh :* (g :== j) :/ Wg
        }
        if (vmod == 1) U = U + _povul_kterm(PSI, X, om, hs, mu, e, e2, s2, sp, Dk, dVm, dVs, Pb, hv)
        else U = U + _povul_eterm(PSI, X, om, hs, mu, e, V, Dk, lz, hv, gv, Pb)
    }
    st_store(., tokens(su), U)
    st_matrix(sR, res)
}

/* FGT(a) of the chance of not being poor: T = sum om g / W, g = ((V - c)/(1 - c))^a for V > c.
   Returns (u, psi): u the linearized variable, psi = om g'(V) / W, the weight of dV_i (for the kernel
   and empirical models, whose model terms are added at the end) */
real matrix _povul_fgt(real rowvector res, real scalar pos, real scalar al, real colvector keep,
                 real colvector om, real colvector hs, real colvector V, real scalar c, real matrix dVb,
                 real matrix dVt, real matrix Pb, real matrix Pt, real scalar W, real colvector IFc)
{
    real colvector up, r, gg, gp, gc, u
    real scalar T
    up = keep :* (V :> c)
    r  = (V :- c) :/ (1 - c)
    gg = up :* r :^ al
    gp = up :* al :* r :^ (al - 1) :/ (1 - c)
    gc = up :* al :* r :^ (al - 1) :* (V :- 1) :/ (1 - c) ^ 2
    T  = sum(om :* gg) / W
    res[pos] = T
    u  = hs :* keep :* (gg :- T) :/ W + Pb * (colsum(om :* gp :* dVb) / W)' + Pt * (colsum(om :* gp :* dVt) / W)'
    u  = u + (sum(om :* gc) / W) :* IFc
    return((u, om :* gp :/ W))
}

/* the mean of V over the persons selected by sel */
real colvector _povul_mean(real rowvector res, real scalar pos, real colvector sel,
                 real colvector om, real colvector hs, real colvector V, real matrix dVb, real matrix dVt,
                 real matrix Pb, real matrix Pt, real scalar W)
{
    real scalar T
    real rowvector gb, gt
    T  = sum(om :* sel :* V) / W
    gb = colsum(om :* sel :* dVb) / W
    gt = colsum(om :* sel :* dVt) / W
    res[pos] = T
    return(hs :* sel :* (V :- T) :/ W + Pb * gb' + Pt * gt')
}

/* the share of the persons selected by sel with V >= c, among the persons selected by den
   (sel is part of den); for its derivative, the indicator is smoothed by a kernel
   (ker = sel * K_h(V - c)) */
real colvector _povul_share(real rowvector res, real scalar pos, real colvector sel, real colvector den,
                  real colvector om, real colvector hs, real colvector V, real scalar c, real colvector ker,
                  real matrix dVb, real matrix dVt, real matrix Pb, real matrix Pt, real scalar W,
                  real colvector IFc)
{
    real scalar T, dc
    real rowvector gb, gt
    real colvector I
    I  = sel :* (V :>= c)
    T  = sum(om :* I) / W
    gb = colsum(om :* ker :* dVb) / W
    gt = colsum(om :* ker :* dVt) / W
    dc = -sum(om :* ker) / W
    res[pos] = T
    return(hs :* (I :- T :* den) :/ W + Pb * gb' + Pt * gt' + dc :* IFc)
}

/* Kernel sums, by blocks of rows (the n x n kernel is never held whole):
   KC = K C and LC = L C, with K_ij = phi((mu_j - mu_i)/h)/h and L_ij = dK_ij/dmu_i.
   The households are sorted by mu, and each block looks only at the neighbours within 8
   bandwidths: beyond, the kernel is below 1e-14 of its value at zero. */
void _povul_ksum(real colvector mu, real scalar h, real matrix C, real matrix KC, real matrix LC)
{
    /* the sums of all the pairs, without computing the pairs (_dasp_kern.mata) */
    _dk_ksum(mu, C, h, KC, LC)
    KC = KC / (h * sqrt(2 * pi()))
    LC = LC / (h ^ 2 * sqrt(2 * pi()))
}

/* The model terms of the statistics with the kernel variance. A statistic T depends on
   V_i = normal((lz - mu_i) / s_i), mu_i = x_i b, s_i^2 = N(mu_i) / D(mu_i),
   N(m) = sum_j om_j K((mu_j - m)/h) e_j^2, D(m) = sum_j om_j K((mu_j - m)/h).
   dT = sum_i psi_i (dV/dmu_i dmu_i + dV/ds2_i ds2_i), and ds2_i comes from
   (1) each household j through the kernel mean: hs_j K_ij (e_j^2 - s2_i) / D_i,
   (2) b through e_j, through mu_j in the kernel, and through the point mu_i. */
real matrix _povul_kterm(real matrix PSI, real matrix X, real colvector om, real colvector hs,
                         real colvector mu, real colvector e, real colvector e2, real colvector s2,
                         real colvector sp, real colvector D, real colvector dVm, real colvector dVs,
                         real matrix Pb, real scalar hv)
{
    real matrix CS, A, KA, LA, A1, A2, B1, B2, G
    real scalar m
    m  = cols(PSI)
    CS = PSI :* dVs
    A  = CS :/ D
    _povul_ksum(mu, hv, (A, A :* s2), KA, LA)
    A1 = KA[., (1..m)]
    A2 = KA[., ((m + 1)..(2 * m))]
    /* sum_i a_i dK_ij/dmu_j = sum_i L_ji a_i: the L of the point j */
    B1 = LA[., (1..m)]
    B2 = LA[., ((m + 1)..(2 * m))]
    G  = cross(X, PSI :* dVm) + cross(X, CS :* sp) + cross(X, om :* (-2 :* e :* A1 + e2 :* B1 - B2))
    return(Pb * G + hs :* (e2 :* A1 - A2))
}

/* V_i = sum_j K_ij om_j 1(e_j < lz - mu_i) / sum_j K_ij om_j, by blocks of rows, the
   households sorted by mu and the neighbours within 8 bandwidths (as in _povul_ksum) */
real colvector _povul_ecdf(real colvector mu, real colvector e, real colvector om, real scalar lz,
                           real scalar h, real colvector D)
{
    real scalar n, nb, i0, i1, lo, hi, w
    real matrix E
    real colvector o, ms, es, ws, r, rj, Vs, V, Ds
    n  = rows(mu)
    o  = order(mu, 1)
    ms = mu[o]
    es = e[o]
    ws = om[o]
    w  = 8 * h
    nb = max((1, floor(1e6 / n)))
    Vs = J(n, 1, .)
    Ds = Vs
    lo = 1
    hi = 1
    for (i0 = 1; i0 <= n; i0 = i0 + nb) {
        i1 = min((n, i0 + nb - 1))
        while (ms[lo] < ms[i0] - w) lo++
        while (hi < n) {
            if (ms[hi + 1] > ms[i1] + w) break
            hi++
        }
        r  = (i0::i1)
        rj = (lo::hi)
        E  = normalden((J(rows(r), 1, ms[rj]') :- ms[r]) :/ h) :* ws[rj]'
        Ds[r] = rowsum(E) :/ h
        Vs[r] = rowsum(E :* (J(rows(r), 1, es[rj]') :< (lz :- ms[r]))) :/ rowsum(E)
    }
    V = J(n, 1, .)
    D = V
    V[o] = Vs
    D[o] = Ds
    return(V)
}

/* The model terms of the statistics with the empirical model.
   V_i = N_i / D_i, N_i = sum_j om_j K_ij I_ij, D_i = sum_j om_j K_ij, I_ij = 1(e_j < lz - mu_i),
   K_ij = phi((mu_j - mu_i)/h)/h, L_ij = dK_ij/dmu_i. dT = sum_i psi_i dV_i, and dV_i comes from
   (1) each household j: hs_j K_ij (I_ij - V_i) / D_i;
   (2) b: through mu_i in K (L_ij), through mu_j in K (-L_ij), and through the indicator,
       smoothed by a kernel of bandwidth g on the errors: dI_ij = phi_g(lz - mu_i - e_j) (x_j - x_i)'db.
   With a_i = psi_i / D_i:
   CK_j = sum_i a_i K_ij (I_ij - V_i), CL_j = sum_i a_i L_ij (I_ij - V_i), CF_j = sum_i a_i K_ij F_ij,
   RL_i = sum_j om_j L_ij (I_ij - V_i), RF_i = sum_j om_j K_ij F_ij, F_ij = phi_g(lz - mu_i - e_j),
   G = sum_i a_i x_i (RL_i - RF_i) + sum_j om_j x_j (CF_j - CL_j), and the terms are Pb G + hs CK. */
real matrix _povul_eterm(real matrix PSI, real matrix X, real colvector om, real colvector hs,
                         real colvector mu, real colvector e, real colvector V, real colvector D,
                         real scalar lz, real scalar h, real scalar g, real matrix Pb)
{
    real scalar n, m, nb, i0, i1, lo, hi, w
    real colvector o, ms, es, ws, Vs, r, rj, t, RLs, RFs, RL, RF
    real matrix A, As, CKs, CLs, CFs, CK, CL, CF, Z, K, L, I, F, IV, G, AsR
    n  = rows(mu)
    m  = cols(PSI)
    A  = PSI :/ (D + (D :== 0))
    o  = order(mu, 1)
    ms = mu[o]
    es = e[o]
    ws = om[o]
    Vs = V[o]
    As = A[o, .]
    w  = 8 * h
    nb = max((1, floor(5e5 / n)))
    RLs = J(n, 1, 0)
    RFs = RLs
    CKs = J(n, m, 0)
    CLs = CKs
    CFs = CKs
    lo = 1
    hi = 1
    for (i0 = 1; i0 <= n; i0 = i0 + nb) {
        i1 = min((n, i0 + nb - 1))
        while (ms[lo] < ms[i0] - w) lo++
        while (hi < n) {
            if (ms[hi + 1] > ms[i1] + w) break
            hi++
        }
        r   = (i0::i1)
        rj  = (lo::hi)
        Z   = (J(rows(r), 1, ms[rj]') :- ms[r]) :/ h
        K   = normalden(Z) :/ h
        L   = Z :* K :/ h
        t   = lz :- ms[r]
        I   = (J(rows(r), 1, es[rj]') :< t)
        F   = normalden((t :- J(rows(r), 1, es[rj]')) :/ g) :/ g
        IV  = I :- Vs[r]
        RLs[r] = rowsum((L :* IV) :* ws[rj]')
        RFs[r] = rowsum((K :* F) :* ws[rj]')
        AsR = As[r, .]
        CKs[rj, .] = CKs[rj, .] + (K :* IV)' * AsR
        CLs[rj, .] = CLs[rj, .] + (L :* IV)' * AsR
        CFs[rj, .] = CFs[rj, .] + (K :* F)' * AsR
    }
    RL = J(n, 1, .); RL[o] = RLs
    RF = RL;         RF[o] = RFs
    CK = J(n, m, .); CK[o, .] = CKs
    CL = CK;         CL[o, .] = CLs
    CF = CK;         CF[o, .] = CFs
    G  = cross(X, A :* (RL - RF)) + cross(X, om :* (CF - CL))
    return(Pb * G + hs :* CK)
}

/* Silverman's rule, with the weights */
real scalar _povul_silver(real colvector x, real colvector w)
{
    real scalar sd, iq
    sd = sqrt(variance(x, w))
    iq = (_povul_q(x, w, .75) - _povul_q(x, w, .25)) / 1.349
    return(0.9 * min((sd, (iq > 0 ? iq : sd))) * rows(x) ^ (-0.2))
}

/* a weighted quantile: the first value where the cumulated weight reaches p */
real scalar _povul_q(real colvector x, real colvector w, real scalar p)
{
    real colvector o, cw
    o  = order(x, 1)
    cw = runningsum(w[o]) / sum(w)
    return(x[o[min(selectindex(cw :>= p))]])
}

void _povul_put(string scalar sv, string scalar sid, real matrix M)
{
    real colvector id
    real scalar i
    id = st_data(., sid)
    for (i = 1; i <= rows(id); i++) {
        if (id[i] < .) st_store(i, sv, M[id[i], 2])
    }
}
end
