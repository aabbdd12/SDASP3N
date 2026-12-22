*! bian: benefit incidence analysis (DASP 3.10)
*! Conceived and programmed by Dr. Araar Abdelkrim, Universite Laval, Quebec, Canada (2006-2026)
*  The statistics and their standard errors are computed by _dk_bian (_dasp_kern.mata); the quantile groups are made by quantind.

#delim ;
capture program drop quantind;
program define quantind, rclass sortpreserve;
version 9.2;
syntax varlist(min=1)[,  fw(varname) quant_rep(int 4)];
tokenize `varlist';
qui sort `1', stable;
tempvar perc;
qui     gen `perc' =  sum(`fw');
qui replace `perc' = `perc'/`perc'[_N];
cap drop _qgr;
gen _qgr=1;
local pas = 1/`quant_rep';
local step1=0;
local step2=`pas';
forvalues i=1/`quant_rep'{;
qui replace _qgr=`i' if ((`perc'>`step1') & (`perc'<=`step2'));
local step1=`step2';
local step2=`step1'+`pas';
};
end;
#delim cr

capture program drop bian
program define bian, rclass
version 15
* the estimates of the user (e()) are put aside: given back at the end, unless the command leaves its own; the tables drawn are kept for e()
local _full0 `"`0'"'
tempname _ue
_estimates hold `_ue', restore nullok
global dasp_hold "`_ue'"
_dasp_tab keep
syntax varlist(min=1) [, HGroup(varname) HSize(varname) SGroup(string) DEC(int 3) DTAB1(int 1) DTAB2(int 1) DTAB3(int -1) ///
	MAINLAB(string) APProach(int 1) BGEN(int 0) ///
	FRQ1(varname) SZ1(varname) IN1(varname) DIN1(varname) LBS1(string) ///
	FRQ2(varname) SZ2(varname) IN2(varname) DIN2(varname) LBS2(string) ///
	FRQ3(varname) SZ3(varname) IN3(varname) DIN3(varname) LBS3(string) ///
	FRQ4(varname) SZ4(varname) IN4(varname) DIN4(varname) LBS4(string) ///
	FRQ5(varname) SZ5(varname) IN5(varname) DIN5(varname) LBS5(string) ///
	FRQ6(varname) SZ6(varname) IN6(varname) DIN6(varname) LBS6(string) ///
	NBSEC(int 1) DSTE(int 0) LEVEL(real 95) DGRA(numlist int >=1 <=4) DCI(string) SGRA(string) EGRA(string) *]
tokenize `varlist'
local welfare `1'
if (!inlist(`approach', 1, 2)) {
	di as err "approach() must be 1 (frequencies) or 2 (frequencies and public expenditures)"
	exit 198
}
if (!inlist("`sgroup'", "", "qrt", "qnt", "dcl")) {
	di as err "sgroup(`sgroup') is not possible: write qrt, qnt or dcl"
	exit 198
}
if (!inlist("`dci'", "", "yes", "no")) {
	di as err "dci(`dci') is not possible: write yes or no"
	exit 198
}
* the sectors: frq1, frq2, ... without a gap
local nbsec 0
forvalues i = 1/6 {
	if ("`frq`i''" != "") {
		if (`nbsec' != `i' - 1) {
			di as err "You have to define the varname of frq`=`nbsec' + 1'."
			exit 198
		}
		local nbsec = `i'
	}
}
if (`nbsec' == 0) {
	di as err "frq1() is required: the number of users of the service in the household"
	exit 198
}
forvalues i = 1/`nbsec' {
	if (`approach' == 2 & "`din`i''" == "") {
		di as err "din`i'() is required with approach(2): the public expenditure of the sector (or of the area)"
		exit 198
	}
	if ("`lbs`i''" == "") local lbs`i' "Sector_`i'"
}
if (`dtab3' == -1) local dtab3 = (`approach' == 2)
* the observations with a missing value are left out, with a warning
tempvar touse
qui gen byte `touse' = 1
qui svyset
local design `"`r(wvar)' `r(strata1)' `r(su1)' `r(fpc1)'"'
foreach v in `design' `welfare' `hgroup' `hsize' `frq1' `sz1' `in1' `din1' `frq2' `sz2' `in2' `din2' `frq3' `sz3' `in3' `din3' ///
	`frq4' `sz4' `in4' `din4' `frq5' `sz5' `in5' `din5' `frq6' `sz6' `in6' `din6' {
	capture confirm variable `v', exact
	if (!_rc) qui replace `touse' = 0 if missing(`v')
}
qui count if !`touse'
if (r(N) > 0) {
	local s = cond(r(N) == 1, "", "s")
	dis as text "Warning : " as result r(N) as text " observation`s' with missing values left out"
}
qui count if `touse'
if (r(N) == 0) {
	di as error "no observation without missing values"
	exit 2000
}
_dasp_wvar
local hweight `"`e(wvar)'"'
cap ereturn clear
tempvar fw
qui gen double `fw' = cond(`touse', 1, 0)
if ("`hweight'" != "") qui replace `fw' = `fw' * `hweight' if `touse'
* the groups
local common = ("`hgroup'" != "" | "`hsize'" != "")
if ("`hgroup'" != "") {
	tempvar gr
	qui egen `gr' = group(`hgroup') if `touse'
	qui levelsof `hgroup' if `touse', local(levs)
	local Q : word count `levs'
	local lv : value label `hgroup'
	local j 0
	foreach v of local levs {
		local ++j
		local grlab`j' "Group `v'"
		if ("`lv'" != "") local grlab`j' : label `lv' `v'
	}
	local tn1 ""
	forvalues i = 1/`nbsec' {
		local gv`i' `gr'
	}
}
else {
	local Q 5
	if ("`sgroup'" == "qrt") local Q 4
	if ("`sgroup'" == "dcl") local Q 10
	local tn1 = cond(`Q' == 4, "Quartile", cond(`Q' == 5, "Quintile", "Decile"))
	forvalues j = 1/`Q' {
		local grlab`j' "`tn1' `j'"
	}
	if ("`hsize'" != "") {
		tempvar fwp gp
		qui gen double `fwp' = `fw' * `hsize'
		quantind `welfare', fw(`fwp') quant_rep(`Q')
		qui gen `gp' = _qgr
		drop _qgr
		forvalues i = 1/`nbsec' {
			local gv`i' `gp'
		}
	}
	else {
		forvalues i = 1/`nbsec' {
			tempvar fw`i' g`i'
			qui gen double `fw`i'' = `fw' * `=cond("`sz`i''" != "", "`sz`i''", "`frq`i''")'
			quantind `welfare', fw(`fw`i'') quant_rep(`Q')
			qui gen `g`i'' = _qgr
			drop _qgr
			local gv`i' `g`i''
		}
	}
}
local gnames ""
forvalues j = 1/`Q' {
	local gnames `"`gnames' `"`grlab`j''"'"'
}
* the statistics (Mata)
local F ""
local E ""
local G ""
local R ""
local X ""
forvalues i = 1/`nbsec' {
	local F `"`F' "`frq`i''""'
	local E `"`E' "`=cond("`sz`i''" != "", "`sz`i''", "`frq`i''")'""'
	local G `"`G' "`gv`i''""'
	local R `"`R'`=cond(`i' > 1, ",", "")' "`in`i''""'
	local X `"`X'`=cond(`i' > 1, ",", "")' "`=cond(`approach' == 2, "`din`i''", "")'""'
}
local gen = (`bgen' == 1 & `approach' == 2)
if (`gen') {
	forvalues i = 1/`nbsec' {
		cap drop _B_Sec_`i'
		cap drop _UB_Sec_`i'
		qui gen double _B_Sec_`i' = .
		qui gen double _UB_Sec_`i' = .
	}
	cap drop _B_All
	qui gen double _B_All = .
}
local yv ""
if ("`hsize'" != "" & `approach' == 2 & `common') {
	tempvar yv
	qui gen double `yv' = `welfare' * `hsize'
}
_dasp_kern
mata: _dk_bian((`=subinstr(`"`F'"', `"" ""', `"", ""', .)'), (`=subinstr(`"`E'"', `"" ""', `"", ""', .)'), ///
	(`=subinstr(`"`G'"', `"" ""', `"", ""', .)'), (`R'), (`X'), `Q', `approach', `common', "`touse'", `gen', "`yv'")
* the tables
local all = cond(`common' & `nbsec' > 1, 1, 0)
local tq = cond("`tn1'" != "", " `tn1'", "")
if (`dtab1' == 1 | `dtab2' == 1 | `dtab3' == 1) {
	disp in green "{hline 80}"
	disp _col(20) "Benefit Incidence Analysis`=cond(`"`mainlab'"' != "", ": `mainlab'", "")'"
	disp in green "{hline 80}"
	if ("`hweight'" != "") di as text "{col 5}Sampling weight    :  `hweight'"
	if ("`hgroup'" != "") di as text "{col 5}Groups             :  `hgroup'"
	else if ("`hsize'" != "") di as text "{col 5}Groups             :  `=lower("`tn1'")'s of the persons (ranked by `welfare'; size of the household: `hsize')"
	else di as text "{col 5}Groups             :  `=lower("`tn1'")'s of the eligible members of each sector (ranked by `welfare')"
}
if (`dtab1' == 1) {
	_bian_tab _bi_sh _bi_ssh, title("Share by`tq' Groups.") nbsec(`nbsec') q(`Q') dec(`dec') dste(`dste') hgroup(`hgroup') level(`level') ///
		lbs1(`lbs1') lbs2(`lbs2') lbs3(`lbs3') lbs4(`lbs4') lbs5(`lbs5') lbs6(`lbs6') ///
		gnames(`gnames')
	_bian_tab _bi_cr _bi_scr, title("Rate of Participation by`tq' Groups.") nbsec(`nbsec') q(`Q') dec(`dec') dste(`dste') hgroup(`hgroup') level(`level') ///
		lbs1(`lbs1') lbs2(`lbs2') lbs3(`lbs3') lbs4(`lbs4') lbs5(`lbs5') lbs6(`lbs6') ///
		gnames(`gnames')
}
if (`approach' == 2 & `dtab2' == 1) {
	_bian_tab _bi_abe _bi_sabe, title("Average Benefits by`tq' Groups: (at the level of eligible members)") nbsec(`nbsec') q(`Q') dec(`dec') dste(`dste') ///
		hgroup(`hgroup') level(`level') lbs1(`lbs1') lbs2(`lbs2') lbs3(`lbs3') lbs4(`lbs4') lbs5(`lbs5') lbs6(`lbs6') ///
		gnames(`gnames')
	_bian_tab _bi_abu _bi_sabu, title("Average Benefits by`tq' Groups: (at the level of members that use the public service)") nbsec(`nbsec') q(`Q') dec(`dec') ///
		dste(`dste') hgroup(`hgroup') level(`level') lbs1(`lbs1') lbs2(`lbs2') lbs3(`lbs3') lbs4(`lbs4') lbs5(`lbs5') lbs6(`lbs6') ///
		gnames(`gnames')
}
if (`approach' == 2 & `dtab3' == 1) {
	_bian_tab _bi_pb _bi_spb, title("Proportion of Benefits by`tq' Groups and by Sectors.") nbsec(`nbsec') all(`all') q(`Q') dec(`dec') dste(`dste') ///
		hgroup(`hgroup') level(`level') lbs1(`lbs1') lbs2(`lbs2') lbs3(`lbs3') lbs4(`lbs4') lbs5(`lbs5') lbs6(`lbs6') ///
		gnames(`gnames')
}
* the figures
if ("`dgra'" != "") {
	local nf : word count `dgra'
	local k 0
	foreach f of local dgra {
		local ++k
		if (inlist(`f', 3, 4) & `approach' != 2) {
			di as err "dgra(`f') needs approach(2)"
			continue
		}
		if (`f' == 4 & "`yv'" == "") {
			di as err "dgra(4) needs hsize(): the benefits are compared with the expenditure of the households"
			continue
		}
		local m = cond(`f' == 1, "sh", cond(`f' == 2, "cr", cond(`f' == 3, "abe", "be")))
		local sv ""
		local ev ""
		if (`"`sgra'"' != "") local sv = cond(`nf' > 1, subinstr(`"`sgra'"', ".gph", "", .) + "_`f'.gph", `"`sgra'"')
		if (`"`egra'"' != "") {
			local ev `"`egra'"'
			if (`nf' > 1) {
				local ext = substr(`"`egra'"', strrpos(`"`egra'"', "."), .)
				local ev = substr(`"`egra'"', 1, strrpos(`"`egra'"', ".") - 1) + "_`f'" + "`ext'"
			}
		}
		_bian_fig, fig(`f') m(_bi_`m') s(_bi_s`m') nbsec(`=cond(`f' == 4, 1, `nbsec')') q(`Q') qname(`tn1') mainlab(`mainlab') ///
			dci(`dci') level(`level') sgra(`sv') egra(`ev') hgroup(`hgroup') ///
			lbs1(`lbs1') lbs2(`lbs2') lbs3(`lbs3') lbs4(`lbs4') lbs5(`lbs5') lbs6(`lbs6') ///
			gnames(`gnames') `options'
	}
}
* the results
foreach m in sh cr abe abu pb be {
	local n = cond("`m'" == "sh", "share", cond("`m'" == "cr", "rate", cond("`m'" == "be", "bexp", "`m'")))
	capture confirm matrix _bi_`m'
	if (!_rc) {
		return matrix `n' = _bi_`m'
		return matrix se_`n' = _bi_s`m'
	}
}
* the estimates of the tables, in e()
_dasp_epost bian, tables title(`"bian"') cmdline(`"bian `_full0'"')
end

* one table of bian: the matrix of the estimates (rows: the groups, then all; columns: the sectors) and the one of their standard errors
capture program drop _bian_tab
program define _bian_tab
version 15
syntax namelist(min=2 max=2) [, TITLE(string) NBSEC(int 1) ALL(int 0) Q(int 5) DEC(int 3) DSTE(int 0) HGROUP(string) LEVEL(real 95) ///
	LBS1(string) LBS2(string) LBS3(string) LBS4(string) LBS5(string) LBS6(string) GNAMES(string asis) *]
tokenize `namelist'
local M `1'
local S `2'
local nc = `nbsec' + `all'
local w "20|"
local f "%16.0g"
local t `""Groups  ""'
forvalues i = 1/`nbsec' {
	local w "`w' 16"
	local f "`f' %16.`dec'f"
	local t `"`t' "`lbs`i''""'
}
if (`all') {
	local w "`w' 16"
	local f "`f' %16.`dec'f"
	local t `"`t' "All sectors""'
}
_dasp_tab new, col(`=`nc' + 1') group(`hgroup') level(`level')
_dasp_tab width `w'
_dasp_tab numfmt `f'
di _n as result "{col `=`nc' + 1'}`title'"
_dasp_tab sep, top
_dasp_tab titles `t'
_dasp_tab sep, mid
local nc1 = `nc' + 1
forvalues j = 1/`=`q' + 1' {
	if (`j' == `q' + 1) _dasp_tab sep, mid
	local r ""
	local e ""
	forvalues c = 1/`nc' {
		local r "`r' `M'[`j',`c']"
		local e "`e' `S'[`j',`c']"
	}
	local name "All"
	if (`j' <= `q') local name : word `j' of `gnames'
	_dasp_tab numcolor white `=itrim(substr("yellow yellow yellow yellow yellow yellow yellow yellow", 1, 7*`nc'))'
	_dasp_tab row "`name'" `r'
	if (`dste' == 1) {
		_dasp_tab numcolor white `=itrim(substr("green green green green green green green green", 1, 6*`nc'))'
		_dasp_tab row "" `e'
	}
}
_dasp_tab sep, bot
end

* one figure of bian: bars by group (one series by sector), with the confidence interval of each bar (dci(yes))
capture program drop _bian_fig
program define _bian_fig
version 15
syntax [, FIG(int 1) M(string) S(string) NBSEC(int 1) Q(int 5) QNAME(string) MAINLAB(string) DCI(string) LEVEL(real 95) SGRA(string) ///
	EGRA(string) HGROUP(string) LBS1(string) LBS2(string) LBS3(string) LBS4(string) LBS5(string) LBS6(string) GNAMES(string asis) *]
tempname V E
matrix `V' = `m'
matrix `E' = `s'
local pc = cond(inlist(`fig', 1, 2, 4), 100, 1)
local z = invnormal(1 - (1 - `level'/100)/2)
local bw = 0.8/`nbsec'
_dasp_gcol vivid
forvalues i = 1/6 {
	local c`i' "`r(c`i')'"
}
preserve
quietly {
	drop _all
	set obs `=`q'*`nbsec''
	gen g = mod(_n - 1, `q') + 1
	gen s = int((_n - 1)/`q') + 1
	gen double x = g + (s - (`nbsec' + 1)/2)*`bw'
	gen double v = .
	gen double lb = .
	gen double ub = .
	forvalues i = 1/`=_N' {
		local gi = g[`i']
		local si = s[`i']
		replace v = `pc'*`V'[`gi', `si'] in `i'
		replace lb = `pc'*(`V'[`gi', `si'] - `z'*`E'[`gi', `si']) in `i'
		replace ub = `pc'*(`V'[`gi', `si'] + `z'*`E'[`gi', `si']) in `i'
	}
}
local g ""
local lg ""
forvalues i = 1/`nbsec' {
	local g `"`g' (bar v x if s == `i', barwidth(`=`bw'*0.92') color("`c`i''") lwidth(none))"'
	local lg `"`lg' `i' "`lbs`i''""'
}
if ("`dci'" == "yes") local g `"`g' (rcap ub lb x, lcolor(gs5) lwidth(thin))"'
local xl ""
forvalues j = 1/`q' {
	local n "`j'"
	if ("`hgroup'" != "") local n : word `j' of `gnames'
	local xl `"`xl' `j' `"`n'"'"'
}
local xt = cond("`hgroup'" == "", "`qname's (poorest to richest)", "Groups")
if (`fig' == 1) {
	local ti "Share of the users by group"
	local yt "Share (%)"
	local yl = cond("`hgroup'" == "", "yline(`=100/`q'', lpattern(dash) lcolor(gs8))", "")
}
if (`fig' == 2) {
	local ti "Rate of participation by group"
	local yt "Users over eligible members (%)"
}
if (`fig' == 3) {
	local ti "Average benefit by eligible member"
	local yt "Benefit"
}
if (`fig' == 4) {
	local ti "The benefits of all the sectors, in % of the expenditure"
	local yt "% of the expenditure of the group"
	local lg `"1 "All sectors""'
}
local sub = cond(`"`mainlab'"' != "", `"subtitle(`"`mainlab'"')"', "")
local leg = cond(`nbsec' > 1, `"legend(order(`lg') rows(1))"', "legend(off)")
twoway `g', `leg' title(`"`ti'"') `sub' ytitle(`"`yt'"', margin(r=2)) xtitle(`"`xt'"') xlabel(`xl', noticks) `yl' ///
	ylabel(#5, angle(horizontal)) yscale(range(0)) plotregion(margin(b=0)) graphregion(fcolor(white) margin(medlarge)) `options'
if (`"`sgra'"' != "") graph save `"`sgra'"', replace
if (`"`egra'"' != "") {
	qui graph export `"`egra'"', replace
	di as text `"(graph exported: `egra')"'
}
restore
end
