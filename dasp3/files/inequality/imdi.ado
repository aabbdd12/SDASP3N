*! imdi: hybrid multidimensional inequality index, Araar (2009) (DASP 3.10)
* For each dimension: w_k * [ lambda_k * Gini + (1 - lambda_k) * concentration index, the persons ranked by the total ]
* The standard errors: linearisation of the index (the averages, the shares and the ranks are estimated), then the survey design
capture program drop imdi
program define imdi, eclass
	version 15
* the estimates of the user (e()) are put aside: given back at the end, unless the command leaves its own; the tables drawn are kept for e()
local _full0 `"`0'"'
tempname _ue
_estimates hold `_ue', restore nullok
global dasp_hold "`_ue'"
_dasp_tab keep
	syntax varlist(min=1 max=12 numeric) [, ETHIC(string) HSize(varname) HGroup(varname) LAMBDA(string) ///
		lam1(string) lam2(string) lam3(string) lam4(string) lam5(string) lam6(string) ///
		lam7(string) lam8(string) lam9(string) lam10(string) lam11(string) lam12(string) ///
		ISHARE(string) TYPE(string) LEVEL(real 95) CONF(string) DEC(int 6) ]
	* the observations with a missing value are left out, with a warning; the command then runs on the others
	quietly _dasp_left `varlist' `hsize' `hgroup', count
	if r(N) > 0 {
		preserve
		_dasp_left `varlist' `hsize' `hgroup'
		imdi `0'
		capture _estimates drop `_ue'
		exit
	}
_dasp_ethic "`ethic'" `0'
	if "`hgroup'" != "" _dasp_hgnum `hgroup'
	if "`type'" == "" local type rel
	if !inlist("`type'", "rel", "abs") {
		display as err "type(`type') is not a type of index: write rel (relative) or abs (absolute)"
		exit 198
	}
	if "`ishare'" == "" local ishare no
	if !inlist("`ishare'", "yes", "no") {
		display as err "ishare(`ishare'): write yes (the weight of a dimension is its share in the total) or no (each dimension has the same weight)"
		exit 198
	}
	if "`conf'" == "" local conf ts
	* the parameters lambda_k: lam1(), lam2()... if they are given, lambda() for the others, 0.5 by default
	if "`lambda'" == "" local lambda 0.5
	local nd : word count `varlist'
	forvalues k = 1/12 {
		if "`lam`k''" == "" local lam`k' `lambda'
		if !inrange(real("`lam`k''"), 0, 1) {
			display as err "`lam`k'' : the parameters lambda() and lam1(), lam2()... are numbers between 0 and 1"
			exit 198
		}
		if `k' <= `nd' local lams `lams' `lam`k''
	}
	quietly svyset
	if "`r(settings)'" == ", clear" quietly svyset _n, vce(linearized)
	_dasp_wvar
	local hweight `"`e(wvar)'"'
	quietly _dasp_df
	local df = r(N_units) - r(N_strata)

	preserve
	tempvar hs hg sw z
	quietly generate double `hs' = 1
	if "`hsize'" != "" quietly replace `hs' = `hsize'
	quietly generate double `sw' = 1
	if "`hweight'" != "" quietly replace `sw' = `hweight'
	quietly generate double `hg' = `hs'
	local vals
	if "`hgroup'" != "" quietly levelsof `hgroup', local(vals)
	local ng : word count `vals'
	tempname G P C r
	if `ng' > 0 matrix `G' = J(`ng', 2, .)
	matrix `P' = J(1, 2, .)
	matrix `C' = J(`ng' + 1, `nd', .)
	forvalues i = 1/`=`ng' + 1' {
		if `i' <= `ng' {
			local x : word `i' of `vals'
			quietly replace `hg' = `hs' * (`hgroup' == `x')
		}
		else quietly replace `hg' = `hs'
		capture drop `z'
		mata: _dasp_imdi("`varlist'", "`hg'", "`sw'", "`lams'", "`type'" == "abs", "`ishare'" == "yes", "`z'", "`r'")
		quietly svy: ratio `z' / `hg'
		local se = sqrt(el(e(V), 1, 1))
		if `i' <= `ng' {
			matrix `G'[`i', 1] = `r'[1, 1]
			matrix `G'[`i', 2] = `se'
		}
		else {
			matrix `P'[1, 1] = `r'[1, 1]
			matrix `P'[1, 2] = `se'
		}
		forvalues k = 1/`nd' {
			matrix `C'[`i', `k'] = 100 * `r'[1, `k' + 1] / `r'[1, 1]
		}
	}
	ereturn clear

	local lshow `lams'
	if "`: list uniq lams'" == "`lam1'" local lshow `lam1'
	display _n as text "{col 5}Index            :  " cond("`type'" == "abs", "Absolute hybrid multidimensional inequality", "Hybrid multidimensional inequality") " index (Araar 2009)"
	display as text "{col 5}Dimensions       :  `nd', " cond("`ishare'" == "yes", "weighted by their shares in the total", "with the same weight")
	display as text "{col 5}Lambda           :  `lshow'"
	if "`hsize'" != ""   display as text "{col 5}Household size   :  `hsize'"
	if "`hweight'" != "" display as text "{col 5}Sampling weight  :  `hweight'"
	if "`hgroup'" != ""  display as text "{col 5}Group variable   :  `hgroup'"
	local mats `P'
	if `ng' > 0 local mats `G' `P'
	_dasp_tabest `mats', kind(one) df(`df') level(`level') conf(`conf') hgroup(`hgroup') dec1(`dec') dec2(`dec') pop(1) gro(`=`ng' > 0')

	display _n as text "{col 5}Relative contributions (in %)"
	tempvar nm
	quietly set obs `=max(_N, `ng' + 1)'
	quietly generate `nm' = ""
	local rn
	forvalues i = 1/`=`ng' + 1' {
		local lab Population
		if `i' <= `ng' {
			local x : word `i' of `vals'
			local lab : label (`hgroup') `x'
			if `"`lab'"' == "`x'" local lab "Group_`hgroup'_`x'"
			local rn `rn' g`x'
		}
		quietly replace `nm' = `"`lab'"' in `i'
	}
	local cv
	local ct
	forvalues k = 1/`nd' {
		tempvar c`k'
		quietly generate double `c`k'' = .
		forvalues i = 1/`=`ng' + 1' {
			quietly replace `c`k'' = `C'[`i', `k'] in `i'
		}
		local cv `cv' `c`k''
		local ct `"`ct' "`: word `k' of `varlist''""'
	}
	_dasp_tab vars `cv', names(`nm') first(`=cond(`ng' > 0, "Group", " ")') rows(`=`ng' + 1') fmt(%18.2f) titles(`ct') group(`hgroup')

	tempname est std
	if `ng' > 0 matrix `P' = `G' \ `P'
	matrix `est' = `P'[1..., 1]
	matrix `std' = `P'[1..., 2]
	foreach m in est std {
		matrix rownames ``m'' = `rn' Population
	}
	matrix colnames `est' = Estimate
	matrix colnames `std' = STE
	matrix rownames `C' = `rn' Population
	matrix colnames `C' = `varlist'
	ereturn matrix contrib = `C'
	ereturn matrix std = `std'
	ereturn matrix est = `est'
* the estimates of the tables, in e()
_dasp_epost imdi, tables title(`"The hybrid index of multidimensional inequality"') cmdline(`"imdi `_full0'"')
end

version 15
mata:
mata set matastrict on
// the absolute concentration index of x, the persons ranked by r, and the influence of each person on it
real scalar _dasp_imdi_c(real colvector x, real colvector r, real colvector f, real colvector u)
{
	real colvector p, fs, xs, F, G, v, g
	real matrix T
	real scalar n, mu, B, j, a, b
	n = rows(x); p = order((r, (1::n)), (1, 2)); fs = f[p]/sum(f); xs = x[p]
	g = fs:*xs; mu = sum(g); F = runningsum(fs); F = 2*F - fs; G = runningsum(g); G = 2*G - g      // two times the mean rank, and two times the x of the persons below
	T = panelsetup(r[p], 1)
	for (j=1; j<=rows(T); j++) {                                                                   // the same rank for the same value of r
		a = T[j,1]; b = T[j,2]
		if (a == b | st_global("DASP_ETHIC") != "balanced") continue
		F[|a \ b|] = J(b-a+1, 1, (F[a] - fs[a] + F[b] + fs[b])/2)
		G[|a \ b|] = J(b-a+1, 1, (G[a] - g[a] + G[b] + g[b])/2)
	}
	B = sum(g:*F)
	v = (xs:*F) + (J(n, 1, 2*mu) - G) - J(n, 1, 2*B) - (xs - J(n, 1, mu))
	u = J(n, 1, 0); u[p] = v
	return(B - mu)
}
void _dasp_imdi(string scalar xn, string scalar hn, string scalar wn, string scalar lam, real scalar isabs, real scalar share, string scalar zn, string scalar rn)
{
	real matrix X; real colvector h, f, T, x, u1, u2, u, z; real rowvector L, c
	real scalar D, d, mu, mt, A
	X = st_data(., tokens(xn)); h = st_data(., hn); f = h:*st_data(., wn); D = cols(X)
	L = strtoreal(tokens(lam)); c = J(1, D, 0); z = J(rows(X), 1, 0)
	T = rowsum(X); mt = sum(f:*T)/sum(f)
	for (d=1; d<=D; d++) {
		x = X[,d]; mu = sum(f:*x)/sum(f)
		A = L[d]*_dasp_imdi_c(x, x, f, u1) + (1 - L[d])*_dasp_imdi_c(x, T, f, u2)
		u = L[d]*u1 + (1 - L[d])*u2
		if (isabs & !share) { c[d] = A/D;       u = u/D; }
		if (isabs & share)  { c[d] = A*mu/mt;   u = u*mu/mt + A*(x :- mu)/mt - A*mu/mt^2*(T :- mt); }
		if (!isabs & !share) { c[d] = A/mu/D;   u = (u/mu - A/mu^2*(x :- mu))/D; }
		if (!isabs & share) { c[d] = A/mt;      u = u/mt - A/mt^2*(T :- mt); }
		z = z + u
	}
	(void) st_addvar("double", zn); st_store(., zn, h:*z)
	st_matrix(rn, (sum(c), c))
}
end
