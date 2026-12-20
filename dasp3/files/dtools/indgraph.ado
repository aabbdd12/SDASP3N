*! indgraph: the estimates of an index, with their confidence intervals, in a graph (DASP 3.10)
*! indgraph ci est lb ub [est lb ub ...] [if] [in], names(varname) [options]
*! indgraph bar|hbar est1 [est2 ...] [if] [in], names(varname) [bounds(lb1 ub1 ...) options]     one bar for each group, or one for each group and each series
*! indgraph ci|bar|hbar using file1 [file2 ...], [options]      the files come from the option sres() of ipov, ineq, imean, iprop and ipola
*! Programmed by Dr. Araar Abdelkrim, Universite Laval
capture program drop indgraph
program define indgraph, rclass
version 15
gettoken type 0 : 0, parse(" ,")
if (!inlist(`"`type'"', "ci", "bar", "hbar")) {
	di as err "the type of the graph comes first: ci (the estimate and its confidence interval), hbar (horizontal bars) or bar (vertical bars)"
	exit 198
}
gettoken u rest : 0, parse(" ,")
local opts "SERies(string asis) INAME(string) XTITLe(string asis) LEVel(string) GCOL(string) KEEPorder noVALues SGRA(string) EGRA(string) INTErval ZERO POSitive *"
if (`"`u'"' == "using") {
	local nf 0
	local f ""
	while (1) {
		gettoken f rest : rest, parse(" ,")
		if (inlist(`"`f'"', "", ",")) continue, break
		local ++nf
		local f`nf' `"`f'"'
	}
	if (`nf' == 0 | `nf' > 4) {
		di as err "using: give one to four files, made with the option sres()"
		exit 198
	}
	local 0 `", `rest'"'
	syntax [, `opts']
	local ser0 ""
	forvalues s = 1/`nf' {
		tempfile t`s'
		preserve
		quietly {
			use `"`f`s''"', clear
			cap confirm variable nam gvar code kind est lb ub
			if (_rc) {
				di as err `"`f`s'': not a file of the option sres()"'
				exit 198
			}
			if (`s' == 1) {
				foreach c in iname fac level conf zero positive {
					local `c'_ `"`: char _dta[dasp_`c']'"'
				}
			}
			else {
				local same = 1
				foreach c in fac level conf {
					if (`"`: char _dta[dasp_`c']'"' != `"``c'_'"') local same 0
				}
				if (`"`: char _dta[dasp_iname]'"' != `"`iname_'"') local iname_ "Index"
				if (!`same') {
					noi di as err "the files do not have the same index, level or type of interval: they cannot be in one graph"
					exit 198
				}
			}
			* a group is found again by its variable and its code; without a code, by its name
			gen str100 key = cond(kind == 2, "2", cond(missing(code), lower(nam), gvar + " " + string(code)))
			gen long o`s' = _n
			rename (est lb ub) (e`s' l`s' u`s')
			keep key nam kind sec o`s' e`s' l`s' u`s'
			save `t`s''
		}
		restore
		local z = regexr(regexr(`"`f`s''"', "\.dta$", ""), "^.*[/\\]", "")
		local ser0 `"`ser0' "`z'""'
	}
	preserve
	quietly {
		use `t1', clear
		forvalues s = 2/`nf' {
			merge 1:1 key using `t`s'', nogenerate update
		}
		gen long o_ = o1
		forvalues s = 2/`nf' {
			replace o_ = 1000*`s' + o`s' if missing(o_)
		}
		sort o_
	}
	local ns `nf'
	local total ""
	if (`"`iname'"' == "") local iname `"`iname_'"'
	local fac `fac_'
	local conf `conf_'
	local level `level_'
	local zero `zero_'
	local positive `positive_'
}
else {
	syntax varlist(numeric) [if] [in], NAMes(varname) [TOTal(string) BOUnds(varlist numeric) `opts']
	local nv : word count `varlist'
	if ("`type'" == "ci") {
		if (mod(`nv', 3) | `nv' > 12) {
			di as err "ci: give three variables for each series: the estimate, the lower bound and the upper bound (four series at most)"
			exit 198
		}
		local ns = `nv'/3
	}
	else {
		local ns = `nv'
		local nb : word count `bounds'
		if (`ns' > 6 | (`nb' > 0 & `nb' != 2*`ns')) {
			di as err "`type': one variable for each series, six at most; bounds() needs two variables for each series: the lower and the upper bound"
			exit 198
		}
		if (`nb' > 0) local interval interval
		* the same order as for ci: the estimate, its lower bound, its upper bound
		local all ""
		forvalues s = 1/`ns' {
			local all "`all' `:word `s' of `varlist''"
			if (`nb' > 0) local all "`all' `:word `=2*`s'-1' of `bounds'' `:word `=2*`s'' of `bounds''"
			else local all "`all' . ."
		}
		local varlist "`all'"
	}
	marksample touse, novarlist
	local ser0 ""
	local k 0
	foreach v in `varlist' {
		if (mod(`k', 3) == 0) {
			local z : variable label `v'
			if (`"`z'"' == "") local z "`v'"
			local ser0 `"`ser0' "`z'""'
		}
		local ++k
	}
	preserve
	quietly {
		keep if `touse'
		count
		if (r(N) == 0) error 2000
		if (r(N) > 60) {
			noi di as err "`r(N)' observations: one observation is one line of the graph (60 at most)"
			exit 198
		}
		tempvar nm
		capture confirm string variable `names'
		if (!_rc) gen str80 `nm' = `names'
		else {
			gen str80 `nm' = ""
			forvalues i = 1/`=_N' {
				local z : label (`names') `=`names'[`i']'
				replace `nm' = `"`z'"' in `i'
			}
		}
		forvalues s = 1/`ns' {
			local j = 3*(`s' - 1)
			tempvar a`s' b`s' c`s'
			gen double `a`s'' = `:word `=`j'+1' of `varlist''
			gen double `b`s'' = `:word `=`j'+2' of `varlist''
			gen double `c`s'' = `:word `=`j'+3' of `varlist''
			local keep "`keep' `a`s'' `b`s'' `c`s''"
		}
		keep `nm' `keep'
		rename `nm' nam
		forvalues s = 1/`ns' {
			rename (`a`s'' `b`s'' `c`s'') (e`s' l`s' u`s')
		}
		gen byte kind = cond(nam == `"`total'"' & nam != "", 2, 1)
		gen byte sec = 1
	}
	local fac 1
	local conf ts
}
if (`"`series'"' == "") local series `"`ser0'"'
if (`"`xtitle'"' != "") local options `"xtitle(`xtitle') `options'"'
local n = _N
_dasp_gind, ns(`ns') series(`series') iname(`"`iname'"') fac(`fac') level(`level') conf(`conf') gcol(`gcol') `keeporder' `values' type(`type') `zero' `positive' `interval' sgra(`"`sgra'"') egra(`"`egra'"') `options'
restore
return scalar N = `n'
end
