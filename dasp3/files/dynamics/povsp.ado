*! version 1.0.0  DASP 3.10
*! povsp: poverty over time counted by periods (the spells approach)
*!  - how many times each person is poor (0 to T)
*!  - chronic poverty by a counting rule or by a spell rule
*!  - the chances to leave and to enter poverty, by duration and by pair of visits
*!  - the moves between two visits: poor / not poor, and the quantile groups
*! Standard errors: linearization with the survey design (svyset), as the other DASP commands.

capture program drop povsp
program define povsp, rclass
version 15
* the estimates of the user (e()) are put aside: given back at the end, unless the command leaves its own; the tables drawn are kept for e()
local _full0 `"`0'"'
tempname _ue
_estimates hold `_ue', restore nullok
global dasp_hold "`_ue'"
syntax varlist(min=2 numeric), PLine(real) [HSize(varname numeric) HGroup(varname numeric) ///
       RULE(string) HAZard TRans(numlist min=2 max=2 integer >=1) NQ(integer 4) DEC(integer 4) ///
       GRaph(numlist integer >=1 <=4)]

preserve

local T : word count `varlist'
tokenize `varlist'

/* ---------------------------------------------------------------- the rule */
if `"`rule'"' == "" local rule "count `=floor(`T'/2)+1'"
local rkind : word 1 of `rule'
local rlen  : word 2 of `rule'
local rkind = lower("`rkind'")
if !inlist("`rkind'", "count", "spell") | "`rlen'" == "" | `: word count `rule'' != 2 {
    di as error "rule() takes count # or spell #, for example rule(count 4) or rule(spell 3)"
    exit 198
}
capture confirm integer number `rlen'
if _rc | `rlen' < 1 | `rlen' > `T' {
    di as error "rule(): the number of periods must be an integer between 1 and `T'"
    exit 198
}
if "`trans'" != "" {
    local ta : word 1 of `trans'
    local tb : word 2 of `trans'
    if `ta' > `T' | `tb' > `T' | `ta' == `tb' {
        di as error "trans(): two different periods between 1 and `T' (their place in the list)"
        exit 198
    }
}
* graph(3) draws the chances of Table 4: it asks for them
if strpos(" `graph' ", " 3 ") local hazard "hazard"
if `nq' < 2 | `nq' > 20 {
    di as error "nq() must be between 2 and 20"
    exit 198
}

/* ------------------------------------------- a balanced panel: every period */
tempvar miss
qui gen byte `miss' = 0
foreach v of local varlist {
    qui replace `miss' = 1 if missing(`v')
}
if "`hsize'"  != "" qui replace `miss' = 1 if missing(`hsize')
if "`hgroup'" != "" qui replace `miss' = 1 if missing(`hgroup')
* the variables of the survey design: the svy commands leave out what they miss
qui svyset
foreach dv in `r(wvar)' `r(strata1)' `r(su1)' `r(fpc1)' {
    capture confirm variable `dv'
    if !_rc qui replace `miss' = 1 if missing(`dv')
}
qui count if `miss'
local nmiss = r(N)
qui drop if `miss'
qui count
if r(N) == 0 {
    di as error "no observation without missing values"
    exit 2000
}
local nobs = r(N)

/* ------------------------------------------------------- the survey design */
qui svyset
if "`r(settings)'" == ", clear" qui svyset _n, vce(linearized)
qui svyset
local wvar "`r(wvar)'"
tempvar hs w
qui gen double `hs' = 1
if "`hsize'" != "" qui replace `hs' = `hsize'
qui gen double `w' = `hs'
if "`wvar'" != "" qui replace `w' = `hs' * `wvar'

/* ------------------------------------------ poor at each period, runs of time */
forvalues t = 1/`T' {
    tempvar p`t' r`t' q`t' L`t'
    qui gen byte `p`t'' = (``t'' < `pline')
}
* r: visits in a row in poverty up to t; q: visits in a row out of poverty up to t
qui gen int `r1' = `p1'
qui gen int `q1' = 1 - `p1'
forvalues t = 2/`T' {
    local s = `t' - 1
    qui gen int `r`t'' = cond(`p`t'', `r`s'' + 1, 0)
    qui gen int `q`t'' = cond(`p`t'', 0, `q`s'' + 1)
}
* L: the length of the spell each poor period belongs to
qui gen int `L`T'' = `r`T''
forvalues t = `=`T'-1'(-1)1 {
    local u = `t' + 1
    qui gen int `L`t'' = cond(`p`t'' & `p`u'', `L`u'', `r`t'')
}
tempvar k cp ever
qui gen int `k' = 0
qui gen int `cp' = 0
forvalues t = 1/`T' {
    qui replace `k' = `k' + `p`t''
    if "`rkind'" == "spell" qui replace `cp' = `cp' + (`p`t'' & `L`t'' >= `rlen')
}
if "`rkind'" == "count" qui replace `cp' = `k' * (`k' >= `rlen')

/* ----------------------------------------------------- the variables of the ratios */
* every rate is a ratio of two totals: svy: ratio gives its linearized standard error
local eqs ""
forvalues j = 0/`T' {
    tempvar a`j'
    qui gen double `a`j'' = `hs' * (`k' == `j')
    local eqs "`eqs' (k`j': `a`j''/`hs')"
}
tempvar nev som alw kh th chp chq kq
qui gen double `nev' = `hs' * (`k' == 0)
qui gen double `som' = `hs' * (`k' > 0 & `k' < `T')
qui gen double `alw' = `hs' * (`k' == `T')
qui gen double `kh'  = `hs' * `k'
qui gen double `th'  = `hs' * `T'
qui gen double `chp' = `hs' * (`cp' > 0)
qui gen double `chq' = `hs' * `cp'
local eqs "`eqs' (never: `nev'/`hs') (sometimes: `som'/`hs') (always: `alw'/`hs') (rate: `kh'/`th')"
local eqs "`eqs' (chronic_persons: `chp'/`hs') (chronic_periods: `chq'/`kh')"

di
di as text "{hline 78}"
di as text " Poverty over time, counted by periods (povsp)"
di as text "{hline 78}"
di as text " Poverty line          :" _col(30) as result %12.2f `pline'
di as text " # of periods          :" _col(30) as result %12.0f `T'
di as text " # of observations     :" _col(30) as result %12.0f `nobs'
if `nmiss' > 0 di as text " Warning : " `nmiss' " observation" cond(`nmiss' == 1, "", "s") " with missing values left out"
if "`wvar'" != "" di as text " Sampling weight       :" _col(30) as result %12s "`wvar'"
if "`hsize'" != "" di as text " Household size        :" _col(30) as result %12s "`hsize'"

/* ---------------------------------------------------------------- table 1 */
qui svy: ratio `eqs'
tempname b V
matrix `b' = e(b)
matrix `V' = e(V)
local df = e(df_r)

local pe = cond(`rlen' == 1, "period", "periods")
local rl = cond("`rkind'" == "count", "poor `rlen' `pe' or more", "in a spell of `rlen' `pe' or more")
di
di as text " Table 1: how many times poor"
_povsp_head "Times poor" "Estimate" "STE"
forvalues j = 0/`T' {
    local lab "`j'"
    if `j' == 0  local lab "0 (never)"
    if `j' == `T' local lab "`T' (always)"
    _povsp_row "`lab'" `b' `V' `=`j'+1' `dec'
}
di as text "{hline 21}{c +}{hline 30}"
local c = `T' + 2
_povsp_row "Never poor" `b' `V' `c' `dec'
_povsp_row "Sometimes poor" `b' `V' `=`c'+1' `dec'
_povsp_row "Always poor" `b' `V' `=`c'+2' `dec'
di as text "{hline 21}{c +}{hline 30}"
_povsp_row "Poverty rate" `b' `V' `=`c'+3' `dec'
di as text "{hline 21}{c BT}{hline 30}"
di as text " Poverty rate: the share of the periods spent in poverty, all persons and periods together."

di
di as text " Table 2: chronic poverty by a rule (`rl')"
_povsp_head "Share of" "Estimate" "STE"
_povsp_row "the persons" `b' `V' `=`c'+4' `dec'
_povsp_row "the poverty periods" `b' `V' `=`c'+5' `dec'
di as text "{hline 21}{c BT}{hline 30}"
if "`rkind'" == "count" di as text " A person is chronically poor when poor in `rlen' of the `T' periods or more."
else di as text " A poverty period is chronic when it belongs to a spell of `rlen' `pe' in a row or more."

tempname T1 T2
matrix `T1' = J(`T'+5, 2, .)
forvalues i = 1/`=`T'+5' {
    matrix `T1'[`i', 1] = `b'[1, `i']
    matrix `T1'[`i', 2] = sqrt(`V'[`i', `i'])
}
local rn ""
forvalues j = 0/`T' {
    local rn "`rn' k`j'"
}
matrix rownames `T1' = `rn' never sometimes always rate
matrix colnames `T1' = est ste
matrix `T2' = (`b'[1, `T'+6], sqrt(`V'[`T'+6, `T'+6]) \ `b'[1, `T'+7], sqrt(`V'[`T'+7, `T'+7]))
matrix rownames `T2' = persons periods
matrix colnames `T2' = est ste

/* ------------------------------------------------------- the groups (hgroup) */
if "`hgroup'" != "" {
    qui levelsof `hgroup', local(gl)
    local ng : word count `gl'
    tempname G
    matrix `G' = J(`ng', 10, .)
    local geqs "(never: `nev'/`hs') (sometimes: `som'/`hs') (always: `alw'/`hs') (rate: `kh'/`th') (chronic: `chp'/`hs')"
    di
    di as text " Table 3: by group (`hgroup')"
    di as text "{hline 21}{c TT}{hline 56}"
    di as text %20s "Group" " {c |}" %11s "Never" %11s "Sometimes" %11s "Always" %11s "Rate" %12s "Chronic"
    di as text "{hline 21}{c +}{hline 56}"
    local i = 0
    local gn ""
    foreach g of local gl {
        local ++i
        qui svy, subpop(if `hgroup' == `g'): ratio `geqs'
        tempname gb gV
        matrix `gb' = e(b)
        matrix `gV' = e(V)
        local lab : label (`hgroup') `g'
        local lab = substr(`"`lab'"', 1, 19)
        local line ""
        forvalues m = 1/5 {
            matrix `G'[`i', 2*`m'-1] = `gb'[1, `m']
            matrix `G'[`i', 2*`m']   = sqrt(`gV'[`m', `m'])
        }
        di as text %20s `"`lab'"' " {c |}" as result %11.`dec'f `gb'[1,1] %11.`dec'f `gb'[1,2] %11.`dec'f `gb'[1,3] %11.`dec'f `gb'[1,4] %12.`dec'f `gb'[1,5]
        forvalues m = 1/5 {
            local s`m' = "(" + strtrim(string(sqrt(`gV'[`m',`m']), "%9.`dec'f")) + ")"
        }
        di as text %20s "" " {c |}" %11s "`s1'" %11s "`s2'" %11s "`s3'" %11s "`s4'" %12s "`s5'"
        local gn "`gn' g`g'"
    }
    di as text "{hline 21}{c BT}{hline 56}"
    di as text " Standard errors in parentheses. Chronic: share of the persons, by the rule of table 2."
    matrix rownames `G' = `gn'
    matrix colnames `G' = never se_never sometimes se_sometimes always se_always rate se_rate chronic se_chronic
    return matrix groups = `G'
}

/* ------------------------------------------------------------ the chances (hazard) */
if "`hazard'" != "" {
    * by duration: among those poor (or not poor) for d visits in a row, counted from the first visit
    local heqs ""
    local hn ""
    forvalues d = 1/`=`T'-1' {
        tempvar xo`d' xd`d' eo`d' ed`d'
        qui gen double `xo`d'' = 0
        qui gen double `xd`d'' = 0
        qui gen double `eo`d'' = 0
        qui gen double `ed`d'' = 0
        forvalues t = 1/`=`T'-1' {
            local u = `t' + 1
            qui replace `xd`d'' = `xd`d'' + `hs' * (`r`t'' == `d')
            qui replace `xo`d'' = `xo`d'' + `hs' * (`r`t'' == `d' & !`p`u'')
            qui replace `ed`d'' = `ed`d'' + `hs' * (`q`t'' == `d')
            qui replace `eo`d'' = `eo`d'' + `hs' * (`q`t'' == `d' & `p`u'')
        }
    }
    * after an exit: not poor for one visit, poor the visit before
    tempvar ro rd
    qui gen double `ro' = 0
    qui gen double `rd' = 0
    forvalues t = 2/`=`T'-1' {
        local s = `t' - 1
        local u = `t' + 1
        qui replace `rd' = `rd' + `hs' * (`p`s'' & !`p`t'')
        qui replace `ro' = `ro' + `hs' * (`p`s'' & !`p`t'' & `p`u'')
    }
    tempname H
    matrix `H' = J(`T'-1, 4, .)
    forvalues d = 1/`=`T'-1' {
        foreach kind in x e {
            qui sum ``kind'd`d'' [aw = `w'], meanonly
            if r(sum) > 0 {
                qui svy: ratio (`kind'`d': ``kind'o`d''/``kind'd`d'')
                local col = cond("`kind'" == "x", 1, 3)
                matrix `H'[`d', `col']   = _b[`kind'`d']
                matrix `H'[`d', `col'+1] = _se[`kind'`d']
            }
        }
        local hn "`hn' d`d'"
    }
    matrix rownames `H' = `hn'
    matrix colnames `H' = leave se_leave enter se_enter
    di
    di as text " Table 4: the chances to leave and to enter poverty, by duration"
    di as text "{hline 21}{c TT}{hline 46}"
    di as text %20s "Visits in a row" " {c |}" %23s "Leave poverty" %23s "Enter poverty"
    di as text %20s "" " {c |}" %12s "Estimate" %11s "STE" %12s "Estimate" %11s "STE"
    di as text "{hline 21}{c +}{hline 46}"
    forvalues d = 1/`=`T'-1' {
        di as text %20s "`d'" " {c |}" as result %12.`dec'f `H'[`d',1] %11.`dec'f `H'[`d',2] %12.`dec'f `H'[`d',3] %11.`dec'f `H'[`d',4]
    }
    di as text "{hline 21}{c BT}{hline 46}"
    di as text " Leave: among the persons poor for d visits in a row, the share not poor at the next visit."
    di as text " Enter: among the persons not poor for d visits in a row, the share poor at the next visit."
    di as text " The visits in a row are counted from the first visit: a spell under way then started earlier."
    qui sum `rd' [aw = `w'], meanonly
    if r(sum) > 0 {
        qui svy: ratio (back: `ro'/`rd')
        di as text " Back into poverty one visit after leaving it:" _col(50) as result %10.`dec'f _b[back] as text "  (STE " as result %6.`dec'f _se[back] as text ")"
        return scalar back = _b[back]
        return scalar se_back = _se[back]
    }
    return matrix hazard = `H', copy

    * by pair of visits
    tempname P
    matrix `P' = J(`T'-1, 6, .)
    local pn ""
    forvalues t = 1/`=`T'-1' {
        local u = `t' + 1
        tempvar pp lp np ep
        qui gen double `pp' = `hs' * `p`t''
        qui gen double `lp' = `hs' * (`p`t'' & !`p`u'')
        qui gen double `np' = `hs' * !`p`t''
        qui gen double `ep' = `hs' * (!`p`t'' & `p`u'')
        qui svy: ratio (rt: `pp'/`hs') (lv: `lp'/`pp') (en: `ep'/`np')
        matrix `P'[`t', 1] = _b[rt]
        matrix `P'[`t', 2] = _se[rt]
        matrix `P'[`t', 3] = _b[lv]
        matrix `P'[`t', 4] = _se[lv]
        matrix `P'[`t', 5] = _b[en]
        matrix `P'[`t', 6] = _se[en]
        local pn "`pn' `=abbrev("``t''", 12)'"
    }
    matrix rownames `P' = `pn'
    matrix colnames `P' = rate se_rate leave se_leave enter se_enter
    di
    di as text " Table 5: from one visit to the next"
    di as text "{hline 27}{c TT}{hline 57}"
    di as text %26s "Visits" " {c |}" %19s "Poverty rate" %19s "Leave" %19s "Enter"
    di as text "{hline 27}{c +}{hline 57}"
    forvalues t = 1/`=`T'-1' {
        local u = `t' + 1
        local lab = abbrev("``t''", 12) + " - " + abbrev("``u''", 10)
        di as text %26s "`lab'" " {c |}" as result %10.`dec'f `P'[`t',1] as text " (" %6.`dec'f `P'[`t',2] ")" ///
           as result %10.`dec'f `P'[`t',3] as text " (" %6.`dec'f `P'[`t',4] ")" as result %10.`dec'f `P'[`t',5] as text " (" %6.`dec'f `P'[`t',6] ")"
    }
    di as text "{hline 27}{c BT}{hline 57}"
    di as text " Rate: at the first visit of the pair. Leave: share of its poor not poor at the second."
    di as text " Enter: share of its non-poor poor at the second. Standard errors in parentheses."
    return matrix pairs = `P'
}

/* ------------------------------------------------------- two visits (trans) */
if "`trans'" != "" {
    local va ``ta''
    local vb ``tb''
    tempvar s1 s2 s3 s4 pa na
    qui gen double `s1' = `hs' * (`p`ta'' & `p`tb'')
    qui gen double `s2' = `hs' * (`p`ta'' & !`p`tb'')
    qui gen double `s3' = `hs' * (!`p`ta'' & `p`tb'')
    qui gen double `s4' = `hs' * (!`p`ta'' & !`p`tb'')
    qui gen double `pa' = `hs' * `p`ta''
    qui gen double `na' = `hs' * !`p`ta''
    qui svy: ratio (c1: `s1'/`hs') (c2: `s2'/`hs') (c3: `s3'/`hs') (c4: `s4'/`hs') (r1: `s1'/`pa') (r2: `s2'/`pa') (r3: `s3'/`na') (r4: `s4'/`na')
    tempname M
    matrix `M' = J(4, 4, .)
    forvalues i = 1/4 {
        matrix `M'[`i', 1] = _b[c`i']
        matrix `M'[`i', 2] = _se[c`i']
        matrix `M'[`i', 3] = _b[r`i']
        matrix `M'[`i', 4] = _se[r`i']
    }
    matrix rownames `M' = poor_poor poor_notpoor notpoor_poor notpoor_notpoor
    matrix colnames `M' = all se_all row se_row
    di
    di as text " Table 6: the moves between `va' and `vb'"
    di as text "{hline 29}{c TT}{hline 43}"
    di as text %28s "`va'  ->  `vb'" " {c |}" %21s "Share of all" %21s "Share of the row"
    di as text "{hline 29}{c +}{hline 43}"
    local nm1 "poor -> poor"
    local nm2 "poor -> not poor"
    local nm3 "not poor -> poor"
    local nm4 "not poor -> not poor"
    forvalues i = 1/4 {
        di as text %28s "`nm`i''" " {c |}" as result %12.`dec'f `M'[`i',1] as text " (" %6.`dec'f `M'[`i',2] ")" as result %12.`dec'f `M'[`i',3] as text " (" %6.`dec'f `M'[`i',4] ")"
        if `i' == 2 di as text "{hline 29}{c +}{hline 43}"
    }
    di as text "{hline 29}{c BT}{hline 43}"
    di as text " Share of the row: among the poor (or the non-poor) at `va'. Standard errors in parentheses."
    return matrix moves = `M'

    * the quantile groups of each visit: the rank, not the standard of living
    tempvar ga gb
    qui xtile `ga' = `va' [aw = `w'], nquantiles(`nq')
    qui xtile `gb' = `vb' [aw = `w'], nquantiles(`nq')
    tempname Q
    matrix `Q' = J(`nq', `nq', .)
    forvalues i = 1/`nq' {
        qui sum `w' if `ga' == `i', meanonly
        local den = r(sum)
        forvalues j = 1/`nq' {
            qui sum `w' if `ga' == `i' & `gb' == `j', meanonly
            matrix `Q'[`i', `j'] = r(sum) / `den'
        }
    }
    local qn ""
    forvalues i = 1/`nq' {
        local qn "`qn' q`i'"
    }
    matrix rownames `Q' = `qn'
    matrix colnames `Q' = `qn'
    di
    di as text " Table 7: from a quantile group of `va' (rows) to one of `vb' (columns), share of the row"
    local wl = 9 * `nq'
    di as text "{hline 12}{c TT}{hline `wl'}"
    local hd ""
    forvalues j = 1/`nq' {
        local hd `"`hd' %9s "`j'""'
    }
    di as text %11s "Group" " {c |}" `hd'
    di as text "{hline 12}{c +}{hline `wl'}"
    forvalues i = 1/`nq' {
        local ln ""
        forvalues j = 1/`nq' {
            local ln `"`ln' %9.`dec'f `Q'[`i',`j']"'
        }
        di as text %11s "`i'" " {c |}" as result `ln'
    }
    di as text "{hline 12}{c BT}{hline `wl'}"
    di as text " Group 1: the poorest `=100/`nq''% of the persons at each visit. The groups are ranks: they move"
    di as text " with the other persons, not with the standard of living. The limits of the groups are"
    di as text " estimated from the sample: no standard error is given here."
    return matrix quantiles = `Q'
}

/* ------------------------------------------------------------------- the graphs */
if "`graph'" != "" {
    * the longest spell in poverty, for graph(2): the most periods in poverty in a row
    if strpos(" `graph' ", " 2 ") {
        tempvar mx
        qui gen int `mx' = `r1'
        forvalues t = 2/`T' {
            qui replace `mx' = max(`mx', `r`t'')
        }
        local leqs ""
        forvalues j = 0/`T' {
            tempvar lg`j'
            qui gen double `lg`j'' = `hs' * (`mx' == `j')
            local leqs "`leqs' (l`j': `lg`j''/`hs')"
        }
        qui svy: ratio `leqs'
        * from 1 to T: the never poor (0) are in graph(1)
        tempname GL
        matrix `GL' = J(`T', 2, .)
        forvalues j = 1/`T' {
            matrix `GL'[`j', 1] = `j'
            matrix `GL'[`j', 2] = 100 * _b[l`j']
        }
    }
    * the rate at each visit, for graph(4)
    if strpos(" `graph' ", " 4 ") {
        local reqs ""
        forvalues t = 1/`T' {
            tempvar pr`t'
            qui gen double `pr`t'' = `hs' * `p`t''
            local reqs "`reqs' (v`t': `pr`t''/`hs')"
        }
        qui svy: ratio `reqs'
        tempname RT
        matrix `RT' = J(`T', 4, .)
        local tq = invttail(`df', .025)
        forvalues t = 1/`T' {
            matrix `RT'[`t', 1] = `t'
            matrix `RT'[`t', 2] = 100 * _b[v`t']
            matrix `RT'[`t', 3] = 100 * (_b[v`t'] - `tq' * _se[v`t'])
            matrix `RT'[`t', 4] = 100 * (_b[v`t'] + `tq' * _se[v`t'])
        }
        local xl ""
        forvalues t = 1/`T' {
            local xl `"`xl' `t' "``t''""'
        }
    }
    tempname G1 G2
    matrix `G1' = J(`T' + 1, 2, .)
    forvalues j = 0/`T' {
        matrix `G1'[`j' + 1, 1] = `j'
        matrix `G1'[`j' + 1, 2] = 100 * `T1'[`j' + 1, 1]
    }
    if "`hazard'" != "" {
        matrix `G2' = J(`T' - 1, 3, .)
        forvalues d = 1/`=`T'-1' {
            matrix `G2'[`d', 1] = `d'
            matrix `G2'[`d', 2] = 100 * `H'[`d', 1]
            matrix `G2'[`d', 3] = 100 * `H'[`d', 3]
        }
    }
    foreach gr of local graph {
        qui clear
        if `gr' == 1 {
            qui svmat double `G1', names(c)
            qui sum c2 if c1 == 0, meanonly
            local never : di %4.1f r(mean)
            twoway (bar c2 c1 if c1 > 0, barwidth(.7) color(navy) lwidth(none)) ///
                (scatter c2 c1 if c1 > 0, msymbol(none) mlabel(c2) mlabformat(%4.1f) mlabposition(12) mlabcolor(black) mlabsize(small)) ///
                , note("Never poor: `=trim("`never'")'%", size(small)) xlabel(1(1)`T', noticks) xtitle("Number of periods in poverty") ytitle("Proportion (in %)", margin(r=2)) ///
                  ylabel(#5, angle(horizontal)) yscale(range(0)) plotregion(margin(b=0)) graphregion(fcolor(white) margin(medlarge)) ///
                  title("How many times poor") legend(off) name(povsp_1, replace)
        }
        if `gr' == 2 {
            qui svmat double `GL', names(c)
            twoway (bar c2 c1, barwidth(.7) color(maroon) lwidth(none)) ///
                (scatter c2 c1, msymbol(none) mlabel(c2) mlabformat(%4.1f) mlabposition(12) mlabcolor(black) mlabsize(small)) ///
                , xlabel(1(1)`T', noticks) xtitle("Maximum number of successive periods in poverty") ytitle("Proportion (in %)", margin(r=2)) ///
                  ylabel(#5, angle(horizontal)) yscale(range(0)) plotregion(margin(b=0)) graphregion(fcolor(white) margin(medlarge)) ///
                  title("The longest spell in poverty") legend(off) name(povsp_2, replace)
        }
        if `gr' == 3 {
            qui svmat double `G2', names(c)
            twoway (connected c2 c1, color(maroon)) (connected c3 c1, color(navy) msymbol(square)) ///
                , xlabel(1(1)`=`T'-1', labsize(small) nogrid) xtitle("Visits in a row (in poverty, or out of it)") ///
                  ylabel(, labsize(small) angle(horizontal) nogrid) yscale(range(0)) ///
                  ytitle("Chance at the next visit, in %", margin(r=2)) title("The chances to leave and to enter poverty") ///
                  graphregion(fcolor(white) margin(medlarge)) ///
                  legend(order(1 "Leave poverty" 2 "Enter poverty") rows(1) size(small)) name(povsp_3, replace)
        }
        if `gr' == 4 {
            qui svmat double `RT', names(c)
            twoway (rcap c3 c4 c1, color(gs8)) (connected c2 c1, color(navy)) ///
                , xlabel(`xl', angle(45) labsize(small) nogrid) xtitle("") ytitle("Poverty rate, in %", margin(r=2)) ///
                  ylabel(, labsize(small) angle(horizontal) nogrid) yscale(range(0)) graphregion(fcolor(white) margin(medlarge)) ///
                  title("The poverty rate at each visit") legend(order(2 "Poverty rate" 1 "95% confidence interval") rows(1) size(small)) ///
                  name(povsp_4, replace)
        }
    }
}

* the estimates in e() (_dasp_epost): the tables 1 (times:) and 2 (chronic:)
capture matrix drop _dasp_tb
local tbn ""
foreach M in `T1' `T2' {
    local eq = cond("`M'" == "`T1'", "times", "chronic")
    local rn : rownames `M'
    forvalues i = 1/`=rowsof(`M')' {
        matrix _dasp_tb = nullmat(_dasp_tb) \ (`M'[`i', 1], `M'[`i', 2], ., ., ., ., ., ., .)
        local tbn `tbn' `eq':`: word `i' of `rn''
    }
}
global dasp_tb_names "`tbn'"
global dasp_tb_kind "one"
global dasp_tb_df "`df'"
global dasp_tb_level "95"
global dasp_tb_conf "ts"
return scalar N = `nobs'
return scalar T = `T'
return scalar pline = `pline'
return scalar df_r = `df'
return matrix times = `T1'
return matrix chronic = `T2'
restore
* the estimates of the tables, in e()
_dasp_epost povsp, n(`nobs') title(`"Poverty over time, counted by periods: the spells approach"') cmdline(`"povsp `_full0'"')
end

capture program drop _povsp_head
program define _povsp_head
args a b c
di as text "{hline 21}{c TT}{hline 30}"
di as text %20s "`a'" " {c |}" %15s "`b'" %15s "`c'"
di as text "{hline 21}{c +}{hline 30}"
end

capture program drop _povsp_row
program define _povsp_row
args lab b V i dec
di as text %20s "`lab'" " {c |}" as result %15.`dec'f `b'[1, `i'] %15.`dec'f sqrt(`V'[`i', `i'])
end
