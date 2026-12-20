*! _dasp_dbd: the grid of the bi-dimensional FGT indices of dombdpov, in one pass of Mata (DASP 3.10)
*! Same estimates and standard errors as the loop of svy: ratio at each point of the grid (Taylor linearization
*! of the ratio, strata, primary units, fpc), computed for all the points at once.
*! mode(one): one distribution; ___zz, ___va at the positions of the loop (a gap after each line of the grid).
*! mode(two): two distributions of the same data; __zz = P2 - P1, __st its standard error, __lb, __ub with tt().
*! mode(diff): two independent distributions (___zz1, ___va1 then ___zz, ___va): __zz = P2 - P1, the bounds with zzz().
*! r(ok) = 0 when the design is not one the pass reproduces exactly: the caller then runs the loop of svy: ratio.

capture program drop _dasp_dbd
program define _dasp_dbd, rclass
version 15
syntax [varlist(default=none numeric)], MODE(string) PART1(int) PART2(int) [H1(varname) H2(varname) ///
	AL1(real 0) AL2(real 0) TT(real 0) ZZZ(real 0) TGR(int 1) NOR1(int 1) NOR2(int 1)]
if "`mode'" == "diff" {
	mata: _dbd_diff(`part1', `part2', `zzz', `tgr')
	return scalar ok = 1
	exit
}
return scalar ok = 0
if "$DASP_DBD_SLOW" == "1" exit
qui svyset
local vce "`r(vce)'"
local single "`r(singleunit)'"
local post "`r(poststrata)'"
local cal "`r(calmethod)'"
local stages = r(stages)
local wtype "`r(wtype)'"
local w "`r(wvar)'"
local su "`r(su1)'"
local st "`r(strata1)'"
local fpc "`r(fpc1)'"
if "`vce'" != "linearized" | "`single'" != "missing" | "`post'" != "" | "`cal'" != "" exit
if `stages' > 1 & "`fpc'" != "" exit
if "`wtype'" != "" & "`wtype'" != "pweight" exit
if "`su'" == "_n" local su ""
mata: st_local("ok", strofreal(_dbd_grid("`varlist'", "`h1'", "`h2'", `al1', `al2', `part1', `part2', ///
	"`mode'", "`w'", "`su'", "`st'", "`fpc'", `tt', `tgr', `nor1', `nor2')))
return scalar ok = `ok'
end

mata:
mata set matastrict off

/* The values of a variable of the design as numbers (a string variable gets codes). */
real colvector _dbd_codes(string scalar v, real scalar n)
{
	string colvector s
	string colvector u
	real colvector c
	real scalar k
	if (st_isstrvar(v)) {
		s = st_sdata(., v)
		u = uniqrows(s)
		c = J(n, 1, .)
		for (k = 1; k <= rows(u); k++) {
			if (u[k] != "") c[selectindex(s :== u[k])] = J(sum(s :== u[k]), 1, k)
		}
		return(c)
	}
	return(st_data(., v))
}

/* The functions of the two dimensions at every point of the grid: ((z - x)/z)^alpha if x < z, else 0. */
real matrix _dbd_g(real colvector x, real rowvector z, real scalar al, real scalar nor)
{
	real matrix C, G, Zm, Xm
	Zm = J(rows(x), 1, z); Xm = J(1, cols(z), x)
	C = (Zm :> Xm)
	if (al == 0) return(C)
	G = (nor ? (Zm :- Xm) :/ Zm : Zm :- Xm) :^ al
	return(editmissing(G :* C, 0))
}

/* The PSU totals of the linearized ratio at every point of the grid, summed into the stratified variance. */
real scalar _dbd_grid(string scalar vars, string scalar h1, string scalar h2, real scalar al1, real scalar al2,
	real scalar p1, real scalar p2, string scalar mode, string scalar w, string scalar su, string scalar st,
	string scalar fpc, real scalar tt, real scalar tgr, real scalar nor1, real scalar nor2)
{
	real colvector H1, H2, W, PSU, STR, F, sel, o, t1, t2
	real matrix X, A1, B1, A2, B2, R1, R2, N1, N2, T, S1, S2, V, D, E, SD, LB, UB
	real scalar n, X1, X2, i, j, k, a, b, two, nh, fh, start, single, pos, opos
	string rowvector vl
	vl = tokens(vars)
	two = (mode == "two")
	n = st_nobs()
	t1 = st_data(1::p1, "_td1")'
	t2 = st_data(1::p2, "_td2")'
	X = st_data(., vl)
	H1 = st_data(., h1)
	H2 = (two ? st_data(., h2) : J(n, 1, 0))
	W = (w != "" ? st_data(., w) : J(n, 1, 1))
	PSU = (su != "" ? _dbd_codes(su, n) : (1::n))
	STR = (st != "" ? _dbd_codes(st, n) : J(n, 1, 1))
	F = (fpc != "" ? st_data(., fpc) : J(n, 1, 0))
	/* a point at zero with a negative welfare and alpha > 0: the loop drops that observation at that point only */
	if ((nor1 & al1 > 0 & min(t1) <= 0 & min(X[., 1]) < 0) | (nor2 & al2 > 0 & min(t2) <= 0 & min(X[., 2]) < 0)) return(0)
	if (two) {
		if ((nor1 & al1 > 0 & min(t1) <= 0 & min(X[., 3]) < 0) | (nor2 & al2 > 0 & min(t2) <= 0 & min(X[., 4]) < 0)) return(0)
	}
	sel = (H1 :< .) :& (W :< .) :& (PSU :< .) :& (STR :< .) :& (F :< .)
	if (two) sel = sel :& (H2 :< .)
	sel = selectindex(sel)
	if (rows(sel) == 0) return(0)
	X = X[sel, .]; H1 = H1[sel]; H2 = H2[sel]; W = W[sel]; PSU = PSU[sel]; STR = STR[sel]; F = F[sel]
	o = order((STR, PSU), (1, 2))
	X = X[o, .]; H1 = H1[o]; H2 = H2[o]; W = W[o]; PSU = PSU[o]; STR = STR[o]; F = F[o]
	n = rows(W)
	/* the estimates: numerators of all the points in one product */
	A1 = (W :* H1) :* _dbd_g(X[., 1], t1, al1, nor1)
	B1 = _dbd_g(X[., 2], t2, al2, nor2)
	X1 = sum(W :* H1)
	R1 = (A1' * B1) / X1
	if (two) {
		A2 = (W :* H2) :* _dbd_g(X[., 3], t1, al1, nor1)
		B2 = _dbd_g(X[., 4], t2, al2, nor2)
		X2 = sum(W :* H2)
		R2 = (A2' * B2) / X2
	}
	/* the variance: PSU totals of the linearized scores, centred in each stratum */
	V = J(p1, p2, 0); single = 0
	i = 1
	while (i <= n) {
		k = i
		while (k < n) {
			if (STR[k + 1] != STR[i]) break
			k++
		}
		/* the stratum: observations i..k */
		nh = 0; S1 = J(p1, p2, 0); S2 = J(p1, p2, 0); E = J(0, 0, .)
		a = i
		while (a <= k) {
			b = a
			while (b < k) {
				if (PSU[b + 1] != PSU[a]) break
				b++
			}
			T = (A1[a::b, .]' * B1[a::b, .] - R1 * sum(W[a::b] :* H1[a::b])) / X1
			if (two) T = (A2[a::b, .]' * B2[a::b, .] - R2 * sum(W[a::b] :* H2[a::b])) / X2 - T
			if (nh == 0) E = T
			D = T - E
			S1 = S1 + D; S2 = S2 + D :^ 2
			nh++
			a = b + 1
		}
		if (nh == 1) single = 1
		else {
			fh = F[i]
			fh = (fh == 0 ? 0 : (fh <= 1 ? fh : nh / fh))
			V = V + (1 - fh) * nh / (nh - 1) * (S2 - S1 :^ 2 / nh)
		}
		i = k + 1
	}
	if (single) V = J(p1, p2, .)
	/* the results at their places */
	if (!two) {
		for (a = 1; a <= p1; a++) {
			for (b = 1; b <= p2; b++) {
				pos = (a - 1) * (p2 + 1) + b; opos = (a - 1) * p2 + b
				st_store(pos, "___zz", R1[a, b]); st_store(pos, "___va", V[a, b])
				st_store(opos, ("__xx", "__yy"), (t1[a], t2[b]))
				st_sstore(pos, ("_xx", "_yy"), (strofreal(t1[a]), strofreal(t2[b])))
			}
		}
		return(1)
	}
	D = R2 - R1; SD = sqrt(V); LB = D - tt * SD; UB = D + tt * SD
	for (a = 1; a <= p1; a++) {
		for (b = 1; b <= p2; b++) {
			pos = (a - 1) * (p2 + 1) + b; opos = (a - 1) * p2 + b
			st_store(opos, ("__xx", "__yy", "__zz", "__st", "__lb", "__ub"), (t1[a], t2[b], D[a, b], SD[a, b], LB[a, b], UB[a, b]))
			st_sstore(pos, ("_xx", "_yy"), (strofreal(t1[a]), strofreal(t2[b])))
			st_sstore(pos, ("_zz", "_lb", "_ub"), _dbd_txt((D[a, b], LB[a, b], UB[a, b]), tgr))
		}
	}
	return(1)
}

/* The texts of the coordinates file: the value rounded, or its sign for the map (tgr(2)). */
string rowvector _dbd_txt(real rowvector v, real scalar tgr)
{
	if (tgr == 2) return(strofreal(-1 :* (v :< 0) + (v :>= 0)))
	return(strofreal(round(v, 1e-13), "%18.0g"))
}

/* Two independent distributions: the difference P2 - P1 and its bounds, at every point of the grid. */
void _dbd_diff(real scalar p1, real scalar p2, real scalar zzz, real scalar tgr)
{
	real scalar a, b, pos, opos, d, s, l, u
	for (a = 1; a <= p1; a++) {
		for (b = 1; b <= p2; b++) {
			pos = (a - 1) * (p2 + 1) + b; opos = (a - 1) * p2 + b
			d = _st_data(pos, st_varindex("___zz")) - _st_data(pos, st_varindex("___zz1"))
			s = sqrt(_st_data(pos, st_varindex("___va1")) + _st_data(pos, st_varindex("___va")))
			l = d + zzz * s; u = d - zzz * s
			st_store(opos, ("__zz", "__st", "__lb", "__ub"), (d, s, l, u))
			st_sstore(pos, ("_zz", "_lb", "_ub"), _dbd_txt((d, l, u), tgr))
		}
	}
}
end
