/* _dasp_kern.mata: the kernel computations of DASP in Mata (DASP 3.10), loaded by _dasp_kern.ado.
   cnpe: E[Y|X] or its derivative, by Nadaraya-Watson (nw) or local polynomial (lle) estimation, on a grid,
   at one point or at each observation (vgen), with the confidence band; the weighted quantiles of rtype(prc).
   cdensity: the kernel density or its derivative, with the corrections at the bounds of the data (renormalisation
   of order 1 to 3, reflection).
   clorenz, diclorenz, cfgt, dicfgt, cdomc, cdomc2d, itargetg, itargetc: the estimates of a curve and their
   standard errors for the sampling design, all the points in one pass; ogtpr: the optimal transfers.
   Each function does in one pass what the earlier version did with one Stata command per point. */

mata:
mata set matastrict off

/* a point of a grid: the number written with 15 significant digits (0.3, not 0.30000000000000004 = 3 x 0.1) */
real matrix _dk_dec(real matrix X)
{
	return(strtoreal(strofreal(X, "%21.15g")))
}

/* the rows where X, Y and the weight are all known: the sample of the estimation */
real colvector _dk_rows(string scalar xv, string scalar yv, string scalar wv)
{
	return(selectindex(rowmissing(st_data(., (xv, yv, wv))) :== 0))
}

/* weighted quantiles of X at the shares P (rtype(prc), a grid): X sorted, the weight cumulated, linear
   interpolation between the two neighbours; below the first share, from ff (0 when the grid starts at 0
   and the smallest X with a weight is positive, else that X) */
real colvector _dk_qgrid(real colvector X, real colvector W, real colvector P, real scalar pmin)
{
	real colvector o, xs, ws, pc, out, nz
	real scalar n, j, i, mina, ff, dp
	n = rows(X)
	o = order((X, (1::n)), (1, 2))
	xs = X[o]; ws = W[o]
	pc = runningsum(ws)
	if (pc[n] > 0) pc = pc :/ pc[n]
	nz = selectindex(ws :> 0)
	mina = (rows(nz) ? xs[nz[1]] : xs[1])
	ff = ((pmin == 0 & mina > 0) ? 0 : mina)
	out = J(rows(P), 1, .)
	i = 1
	for (j = 1; j <= rows(P); j++) {
		if (j > 1) {
			if (P[j] < P[j-1]) i = 1
		}
		while (i <= n) {
			if (pc[i] >= P[j]) break
			i++
		}
		if (i == 1) out[j] = (pc[1] > 0 ? ff + ((max((0, xs[1])) - max((0, ff))) / pc[1]) * P[j] : ff)
		else if (i > n) out[j] = xs[n]
		else {
			dp = pc[i] - pc[i-1]
			out[j] = (dp > 0 ? xs[i-1] + (xs[i] - xs[i-1]) / dp * (P[j] - pc[i-1]) : xs[i])
		}
	}
	if (pmin == 0 & mina > 0) out[1] = 0
	return(out)
}

/* the weighted quantile of X at one share v (rtype(prc), one point) */
/* approx(0): the quantiles by their definition, at the shares P: the lowest value of X whose cumulated share of the weight is P or more
   (1e-12: the rounding of the shares); at P = 0, the lowest value with a weight */
real colvector _dk_qstep(real colvector X, real colvector W, real colvector P)
{
	real colvector s, o, xs, c, out
	real scalar n, i, j
	s = selectindex(W :> 0)
	if (rows(s) == 0) return(J(rows(P), 1, .))
	o = order(X[s], 1); s = s[o]
	xs = X[s]; c = quadrunningsum(W[s]); n = rows(xs); c = c :/ c[n]
	out = J(rows(P), 1, .); i = 1
	for (j = 1; j <= rows(P); j++) {
		if (j > 1) {
			if (P[j] < P[j-1]) i = 1
		}
		while (i < n) {
			if (c[i] >= P[j] - 1e-12) break
			i++
		}
		out[j] = xs[i]
	}
	return(out)
}

real scalar _dk_qpoint(real colvector X, real colvector W, real scalar v)
{
	real colvector o, xs, pc
	real scalar n, i
	if (v == 0) return(0)
	if (v == 1) return(max(X))
	n = rows(X)
	o = order((X, (1::n)), (1, 2))
	xs = X[o]
	pc = runningsum(W[o])
	if (pc[n] > 0) pc = pc :/ pc[n]
	i = 1
	while (i <= n) {
		if (pc[i] >= v) break
		i++
	}
	if (i == 1) return(pc[1] > 0 ? (max((0, xs[1])) / pc[1]) * v : 0)
	if (i > n) return(xs[n])
	if (pc[i] == pc[i-1]) return(xs[i])
	return(xs[i-1] + (xs[i] - xs[i-1]) / (pc[i] - pc[i-1]) * (v - pc[i-1]))
}

/* E[Y|X=x] (type npr) or dE[Y|X=x]/dx (type dnp) at the points P.  nw: sum(wKY)/sum(wK) and its derivative;
   lle: weighted least squares of Y on 1, (X-x), (X-x)^2/2 with the weights wK (written with u = (X-x)/h,
   which gives the same estimates with better numbers).  out[j] = 0 for the observation j itself (loo = 1:
   the value predicted by nw at each observation, vgen) */
real colvector _dk_est(real colvector X, real colvector Y, real colvector W, real colvector P, real scalar h,
	string scalar approach, string scalar type, real colvector out)
{
	real colvector est, K, a, u, d, b
	real matrix Z, M
	real scalar j, sA, sA1, sB, sC
	est = J(rows(P), 1, .)
	for (j = 1; j <= rows(P); j++) {
		if (P[j] >= .) continue
		K = exp(-0.5 :* ((P[j] :- X) :/ h):^2)
		a = W :* K
		if (rows(out)) {
			if (out[j] < .) a[out[j]] = 0
		}
		if (approach == "nw") {
			if (type == "dnp") {
				d = (X :- P[j]) :/ (h^2)
				sA = quadsum(a :* d :* Y); sA1 = quadsum(a :* Y); sB = quadsum(a); sC = quadsum(a :* d)
				est[j] = (sA1 + sA) / sB - (sB + sC) * sA1 / sB^2
			}
			else est[j] = quadsum(a :* Y) / quadsum(a)
		}
		else {
			u = (X :- P[j]) :/ h
			Z = (J(rows(X), 1, 1), u, 0.5 :* u:^2)
			M = quadcross(Z, a, Z)
			b = invsym(M) * quadcross(Z, a, Y)
			est[j] = (type == "dnp" ? b[2] / h : b[1])
		}
	}
	return(est)
}

/* the standard error of the Nadaraya-Watson estimate (Gaussian kernel): V = sum(wK(Y-m)^2) / (sqrt(2) (sum wK)^2),
   with the sampling weight brought to a mean of one before it is multiplied by the size of the household */
real colvector _dk_se(real colvector X, real colvector Y, real colvector W, real colvector P, real scalar h)
{
	real colvector se, a
	real scalar j, s1, m
	se = J(rows(P), 1, .)
	for (j = 1; j <= rows(P); j++) {
		if (P[j] >= .) continue
		a = W :* exp(-0.5 :* ((P[j] :- X) :/ h):^2)
		s1 = quadsum(a)
		if (s1 <= 0) continue
		m = quadsum(a :* Y) / s1
		se[j] = sqrt(quadsum(a :* (Y :- m):^2) / (sqrt(2) * s1^2))
	}
	return(se)
}

/* cnpe on a grid of 101 points: the matrix mat = est (ci = 0), or (x, est, se, est - tt se, est + tt se) (ci = 1) */
/* many observations with the same x (an average by region, a size): one row for each x, with the mean of y and the sum
   of the weights, gives the same estimates */
void _dk_ties(real colvector X, real colvector Y, real colvector W)
{
	real colvector o, s
	real matrix T
	o = order(X, 1)
	T = panelsetup(X[o], 1)
	if (rows(T) > rows(X) / 2) return
	s = panelsum(W[o], T)
	Y = panelsum(W[o] :* Y[o], T) :/ (s + (s :== 0))
	X = X[o][T[., 1]]; W = s
}
void _dk_curve(string scalar xv, string scalar yv, string scalar wv, real scalar mn, real scalar mx,
	string scalar rtype, real scalar h, string scalar approach, string scalar type, real scalar ci,
	real scalar tt, string scalar mat)
{
	real colvector r, X, Y, W, P, est, se
	r = _dk_rows(xv, yv, wv)
	X = st_data(r, xv); Y = st_data(r, yv); W = st_data(r, wv)
	P = _dk_dec(mn :+ (0::100) :* ((mx - mn) / 100))
	if (rtype == "prc") P = _dk_qgrid(X, W, P, mn)
	if (!ci & rows(X) > 5000) _dk_ties(X, Y, W)
	est = _dk_est(X, Y, W, P, h, approach, type, J(0, 1, .))
	if (!ci) st_matrix(mat, est)
	else {
		se = _dk_se(X, Y, W, P, h)
		st_matrix(mat, (P, est, se, est - tt :* se, est + tt :* se))
	}
}

/* cnpe at one point xval: the estimate in the scalar sest, its standard error in sste (ci = 1) */
void _dk_point(string scalar xv, string scalar yv, string scalar wv, real scalar xval, string scalar rtype,
	real scalar h, string scalar approach, string scalar type, real scalar ci, string scalar sest, string scalar sste)
{
	real colvector r, X, Y, W
	real scalar x
	r = _dk_rows(xv, yv, wv)
	X = st_data(r, xv); Y = st_data(r, yv); W = st_data(r, wv)
	x = (rtype == "prc" ? _dk_qpoint(X, W, xval) : xval)
	st_numscalar(sest, _dk_est(X, Y, W, x, h, approach, type, J(0, 1, .)))
	if (ci) st_numscalar(sste, _dk_se(X, Y, W, x, h))
}

/* vgen: the value predicted at the X of each observation, in the new variable nv; with loo = 1 (nw), the
   observation itself is left out of its own prediction */
void _dk_vgen(string scalar xv, string scalar yv, string scalar wv, real scalar h, string scalar approach,
	string scalar type, real scalar loo, string scalar nv)
{
	real colvector r, X, Y, W, P, pos
	r = _dk_rows(xv, yv, wv)
	X = st_data(r, xv); Y = st_data(r, yv); W = st_data(r, wv)
	P = st_data(., xv)
	pos = J(rows(P), 1, .)
	if (loo) pos[r] = (1::rows(r))
	st_store(., nv, _dk_est(X, Y, W, P, h, approach, type, (loo ? pos : J(0, 1, .))))
}
/* the integral of x^k phi(x) from t1 to t2, in closed form (k = 0 to 4) */
real scalar _dk_moment(real scalar k, real scalar t1, real scalar t2)
{
	real scalar P, p1, p2
	P = normal(t2) - normal(t1)
	if (k == 0) return(P)
	p1 = normalden(t1); p2 = normalden(t2)
	if (k == 1) return(p1 - p2)
	if (k == 2) return(P - (t2 * p2 - t1 * p1))
	if (k == 3) return((t1^2 + 2) * p1 - (t2^2 + 2) * p2)
	return(3 * P - ((t2^3 + 3 * t2) * p2 - (t1^3 + 3 * t1) * p1))
}

/* the coefficients of the renormalisation at the point z (order 1 to 3), so that the kernel cut at the bounds
   ll and ul of the data keeps the right low moments: the first row of the inverse of the matrix of moments */
real rowvector _dk_renor(real scalar z, real scalar ll, real scalar ul, real scalar h, real scalar order)
{
	real scalar t1, t2, i11, i12, i22
	real matrix IM
	t1 = max((-50, (z - ul) / h)); t2 = min((50, (z - ll) / h))
	i11 = _dk_moment(0, t1, t2)
	if (order <= 1) return((i11 > 0 ? 1 / i11 : 0, 0, 0))
	i12 = _dk_moment(1, t1, t2); i22 = _dk_moment(2, t1, t2)
	if (order == 2) {
		IM = luinv((i11, i12 \ i12, i22))
		return((IM[1, 1], IM[1, 2], 0))
	}
	IM = luinv((i11, i12, i22 / 2 \ i12, i22, _dk_moment(3, t1, t2) / 2 \ i22 / 2, _dk_moment(3, t1, t2) / 2, _dk_moment(4, t1, t2) / 4))
	return((IM[1, 1], IM[1, 2], IM[1, 3]))
}

/* the density (type den) or its derivative (dde) of Y at the points P: sum of w K((z - y)/h) / (h sqrt(2 pi) Wt).
   bcor renor: the kernel times the renormalisation, 0 outside [ll, ul]; bcor reflec: the kernels reflected at ll
   and at ul are added (for dde, their derivatives) */
real colvector _dk_den(real colvector Y, real colvector W, real colvector P, real scalar h, string scalar type,
	string scalar bcor, real scalar border, real scalar ll, real scalar ul, real scalar Wt)
{
	real colvector out, lam, K, s1, a, b
	real rowvector c
	real scalar j, z, s
	out = J(rows(P), 1, .)
	for (j = 1; j <= rows(P); j++) {
		z = P[j]
		lam = (z :- Y) :/ h
		K = exp(-0.5 :* lam:^2)
		s1 = (type == "dde" ? W :* ((Y :- z) :/ h^2) :* K : W :* K)
		if (bcor == "renor") {
			c = _dk_renor(z, ll, ul, h, border)
			if (border <= 1) s1 = s1 :* c[1]
			else if (border == 2) s1 = (c[1] :+ lam :* c[2]) :* s1
			else s1 = (c[1] :+ lam :* c[2] :+ lam:^2 :/ 2 :* c[3]) :* s1
			if (z < ll | z > ul) s1 = J(rows(s1), 1, 0)
		}
		else if (bcor == "reflec") {
			a = (z :+ Y :- 2 * ll) :/ h; b = (z :+ Y :- 2 * ul) :/ h
			if (type == "dde") s1 = s1 - W :* (a :/ h) :* exp(-0.5 :* a:^2) - W :* (b :/ h) :* exp(-0.5 :* b:^2)
			else s1 = s1 + W :* exp(-0.5 :* a:^2) + W :* exp(-0.5 :* b:^2)
		}
		s = quadsum(s1)
		if (type != "dde") s = max((0, s))
		out[j] = s / (h * sqrt(2 * pi()) * Wt)
	}
	return(out)
}

/* cdensity on a grid of 101 points (in the matrix mat), or at one point (in the scalar mat) */
void _dk_dcurve(string scalar yv, string scalar wv, real scalar mn, real scalar mx, real scalar h, string scalar type,
	string scalar bcor, real scalar border, real scalar ll, real scalar ul, real scalar Wt, string scalar mat)
{
	real colvector r
	r = selectindex(rowmissing(st_data(., (yv, wv))) :== 0)
	st_matrix(mat, _dk_den(st_data(r, yv), st_data(r, wv), _dk_dec(mn :+ (0::100) :* ((mx - mn) / 100)), h, type, bcor,
		border, ll, ul, Wt))
}

void _dk_dpoint(string scalar yv, string scalar wv, real scalar x, real scalar h, string scalar type,
	string scalar bcor, real scalar border, real scalar ll, real scalar ul, real scalar Wt, string scalar sname)
{
	real colvector r
	r = selectindex(rowmissing(st_data(., (yv, wv))) :== 0)
	st_numscalar(sname, _dk_den(st_data(r, yv), st_data(r, wv), x, h, type, bcor, border, ll, ul, Wt))
}

/* ==== the curves of survey ratios ====================================================================
   At each point of a curve, the estimate is a ratio R = sum(w N) / sum(w X), or the difference or the ratio
   of two of them. Its standard error is that of svy: ratio (Taylor linearisation): the scores
   u = w (N - R X) / sum(w X) are added by primary unit, and
   V = sum over the strata of (1 - f) n/(n - 1) sum (total of the unit - mean of the stratum)^2.
   The design is read once (_dk_desget); the variances of all the points come from one matrix of scores. */

struct _dk_des {
	real scalar fast
	string scalar sg
	real colvector sel, W, o, hid, nh, fh
	real matrix pi, si
}

/* a variable of the design as numbers (codes for a string variable) */
real colvector _dk_codes(string scalar v, real scalar n)
{
	string colvector s
	real colvector o, c, out
	real scalar k
	if (!st_isstrvar(v)) return(st_data(., v))
	s = st_sdata(., v)
	o = order(s, 1)
	c = J(n, 1, 1)
	for (k = 2; k <= n; k++) c[k] = c[k-1] + (s[o[k]] != s[o[k-1]])
	out = J(n, 1, .)
	out[o] = c
	k = sum(s :== "")
	if (k) out[selectindex(s :== "")] = J(k, 1, .)
	return(out)
}

/* the design set by svyset, for the observations of keep; ci = 0: only the weight is needed.
   fast = 0 (the variance is then computed by svy: ratio at each point): replications, post-stratification,
   calibration, several stages with a finite population correction, iweights, singleunit(centered) */
struct _dk_des scalar _dk_desget(real colvector keep, real scalar ci)
{
	struct _dk_des scalar D
	string scalar w, su, st, fpc
	real colvector W, P, S, F, ok, g
	real scalar n, k
	n = st_nobs()
	stata("qui svyset")
	w = st_global("r(wvar)"); su = st_global("r(su1)"); st = st_global("r(strata1)"); fpc = st_global("r(fpc1)")
	D.sg = st_global("r(singleunit)")
	D.fast = (st_global("r(vce)") == "linearized" & st_global("r(poststrata)") == "" & st_global("r(calmethod)") == "" &
		D.sg != "centered" & (st_global("r(wtype)") == "" | st_global("r(wtype)") == "pweight"))
	k = st_numscalar("r(stages)")
	if (cols(k) == 1) {
		if (k > 1 & k < . & fpc != "") D.fast = 0
	}
	if (st_global("DASP_SVY_SLOW") == "1") D.fast = 0
	if (su == "_n") su = ""
	W = (w != "" ? st_data(., w) : J(n, 1, 1))
	ok = keep :& (W :< .)
	if (!ci | !D.fast) {
		D.sel = selectindex(ok); D.W = W[D.sel]
		return(D)
	}
	P = (su != "" ? _dk_codes(su, n) : (1::n))
	S = (st != "" ? _dk_codes(st, n) : J(n, 1, 1))
	F = (fpc != "" ? st_data(., fpc) : J(n, 1, 0))
	D.sel = selectindex(ok :& (P :< .) :& (S :< .) :& (F :< .))
	D.W = W[D.sel]
	n = rows(D.sel)
	if (n == 0) return(D)
	P = P[D.sel]; S = S[D.sel]; F = F[D.sel]
	D.o = order((S, P, (1::n)), (1, 2, 3))
	P = P[D.o]; S = S[D.o]; F = F[D.o]
	g = J(n, 1, 1)
	if (n > 1) g = runningsum(1 \ ((P[|2 \ n|] :!= P[|1 \ n-1|]) :| (S[|2 \ n|] :!= S[|1 \ n-1|])))
	D.pi = panelsetup(g, 1)
	S = S[D.pi[., 1]]; F = F[D.pi[., 1]]
	k = rows(S)
	g = J(k, 1, 1)
	if (k > 1) g = runningsum(1 \ (S[|2 \ k|] :!= S[|1 \ k-1|]))
	D.hid = g
	D.si = panelsetup(g, 1)
	D.nh = D.si[., 2] - D.si[., 1] :+ 1
	F = F[D.si[., 1]]
	D.fh = F
	if (fpc != "") {
		for (k = 1; k <= rows(F); k++) D.fh[k] = (F[k] <= 1 ? F[k] : D.nh[k] / F[k])
	}
	return(D)
}

/* the variances of the totals of the scores U (one column by point) */
real rowvector _dk_dvar(struct _dk_des scalar D, real matrix U)
{
	real matrix T, M
	real colvector c
	real rowvector V
	real scalar L, L1
	T = panelsum(U[D.o, .], D.pi)
	M = panelsum(T, D.si) :/ D.nh
	T = panelsum((T - M[D.hid, .]) :^ 2, D.si)
	c = editmissing((1 :- D.fh) :* D.nh :/ (D.nh :- 1), 0)
	V = c' * T
	L = rows(D.nh); L1 = sum(D.nh :== 1)
	if (L1) {
		if (D.sg == "certainty") return(V)
		if (D.sg == "scaled" & L > L1) return(V :* (L / (L - L1)))
		return(J(1, cols(U), .))
	}
	return(V)
}

/* EST and SE (one column by point) of what = one: N1/X1; dif: N2/X2 - N1/X1; rat: (N2/X2)/(N1/X1) */
void _dk_ratio(struct _dk_des scalar D, real matrix N1, real colvector X1, real matrix N2, real colvector X2,
	string scalar what, real scalar ci, real rowvector EST, real rowvector SE)
{
	real rowvector R1, R2, b, g, bad
	real matrix U, V
	real scalar T1, T2, m, j, rc
	string rowvector v
	m = cols(N1)
	T1 = quadsum(D.W :* X1)
	R1 = quadcross(D.W, N1) :/ T1
	if (what == "one") EST = R1
	else {
		T2 = quadsum(D.W :* X2)
		R2 = quadcross(D.W, N2) :/ T2
		EST = (what == "dif" ? R2 - R1 : R2 :/ R1)
	}
	SE = J(1, m, .)
	if (!ci) return
	if (D.fast) {
		U = D.W :* (N1 - X1 * R1) :/ T1
		if (what == "dif") U = D.W :* (N2 - X2 * R2) :/ T2 - U
		if (what == "rat") U = (D.W :* (N2 - X2 * R2) :/ T2 - EST :* U) :/ R1
		/* a ratio that does not exist (its denominator is nil): no standard error at that point only */
		bad = selectindex(EST :>= .)
		if (cols(bad)) U[., bad] = J(rows(U), cols(bad), 0)
		SE = sqrt(_dk_dvar(D, U))
		if (cols(bad)) SE[bad] = J(1, cols(bad), .)
		return
	}
	v = st_tempname(4)
	(void) st_addvar("double", v)
	st_store(D.sel, v[2], X1)
	if (what != "one") st_store(D.sel, v[4], X2)
	for (j = 1; j <= m; j++) {
		st_store(D.sel, v[1], N1[., j])
		if (what != "one") st_store(D.sel, v[3], N2[., j])
		rc = _stata("svy: ratio (a: " + v[1] + "/" + v[2] + ")" + (what == "one" ? "" : " (b: " + v[3] + "/" + v[4] + ")"), 1)
		if (rc) continue
		b = st_matrix("e(b)"); V = st_matrix("e(V)")
		if (what == "one") g = 1
		else if (what == "dif") g = (-1, 1)
		else g = (-b[2] / b[1]^2, 1 / b[1])
		EST[j] = (what == "one" ? b[1] : (what == "dif" ? b[2] - b[1] : b[2] / b[1]))
		SE[j] = sqrt(g * V * g')
	}
	st_dropvar(v)
}

/* the points of a curve are done by blocks, so that the matrices stay of a reasonable size */
real scalar _dk_block(real scalar n) return(max((1, min((101, floor(4e6 / max((n, 1))))))))

/* the rows where all the variables named are known */
real colvector _dk_known(string rowvector v)
{
	string rowvector u
	u = select(v, v :!= "")
	return(rowmissing(st_data(., u)) :== 0)
}

/* the bandwidth of Silverman, 0.9 min(sd, iqr/1.34) n^(-1/5), with the moments of summarize [aw], detail */
real scalar _dk_band(string scalar x, string scalar fw, real scalar n)
{
	real scalar a, s
	stata("qui su " + x + " [aw=" + fw + "], detail")
	a = (st_numscalar("r(p75)") - st_numscalar("r(p25)")) / 1.34
	s = st_numscalar("r(sd)")
	stata("qui count if " + fw + " > 0 & " + fw + " < .")   /* a group: its observations only */
	return(0.9 * (a < s ? a : s) * st_numscalar("r(N)")^(-1/5))
}

/* ---- the curves of the FGT indices (cfgt with dci, dicfgt) ---- */

/* H ((z - Y)/z)^al if Y < z (nor = 1), H (z - Y)^al if Y < z (nor = 0); one column by line z */
real matrix _dk_fgap(real colvector Y, real colvector H, real rowvector Z, real scalar al, real scalar nor)
{
	real matrix G, P, Zm
	Zm = J(rows(Y), 1, Z)
	G = Zm - J(1, cols(Z), Y)
	P = (G :> 0)
	if (al == 0) return(H :* P)
	if (nor) G = G :/ Zm
	return(H :* editmissing((G :^ al) :* P, 0))
}

/* mat = (z, estimate, standard error, lower bound, upper bound) at 101 lines; with y2, the difference of the two */
/* the points of a curve with its standard errors: np points from mn to mx, or the values of the option xval() (at) */
real colvector _dk_grid(real scalar mn, real scalar mx, real scalar np, real colvector at)
{
	if (rows(at)) return(at)
	return(_dk_dec(mn :+ (0::np-1) :* ((mx - mn) / (np - 1))))
}

void _dk_svfgt(string scalar y1, string scalar h1, string scalar y2, string scalar h2, real scalar mn, real scalar mx,
	real scalar al, real scalar nor, real scalar tt, string scalar mat, | real scalar np, real colvector at)
{
	struct _dk_des scalar D
	real colvector Y1, H1, Y2, H2
	real rowvector Z, EST, SE, e, s
	real matrix N1, N2
	real scalar a, b, B
	string scalar what
	if (args() < 11) np = 101
	if (args() < 12) at = J(0, 1, .)
	what = (y2 == "" ? "one" : "dif")
	D = _dk_desget(_dk_known((y1, h1, y2, h2)), 1)
	Y1 = st_data(D.sel, y1); H1 = st_data(D.sel, h1)
	Y2 = J(0, 1, .); H2 = Y2; N2 = J(0, 0, .)
	if (what == "dif") { Y2 = st_data(D.sel, y2); H2 = st_data(D.sel, h2); }
	Z = _dk_grid(mn, mx, np, at)'
	EST = J(1, np, .); SE = EST; e = .; s = .
	B = _dk_block(rows(Y1))
	for (a = 1; a <= np; a = a + B) {
		b = min((np, a + B - 1))
		N1 = _dk_fgap(Y1, H1, Z[|a \ b|], al, nor)
		if (what == "dif") N2 = _dk_fgap(Y2, H2, Z[|a \ b|], al, nor)
		_dk_ratio(D, N1, H1, N2, H2, what, 1, e, s)
		EST[|a \ b|] = e; SE[|a \ b|] = s
	}
	_dk_keep(mat, (Z', EST', SE', (EST - tt :* SE)', (EST + tt :* SE)'))
}

/* ---- the marginal impacts along the lines (cdomc, cdomc2d, itargetg, itargetc) ---- */

/* minus the derivative of the FGT index with respect to the income: al/z H ((z - Y)/z)^(al-1) if Y < z
   (al H (z - Y)^(al-1) if nor = 0); for al = 0, H times the Gaussian kernel of bandwidth h at z */
real matrix _dk_fder(real colvector Y, real colvector H, real rowvector Z, real scalar al, real scalar nor, real scalar h)
{
	real matrix R
	if (al == 0) return(H :* normalden((J(rows(Y), 1, Z) - J(1, cols(Z), Y)) :/ h) :/ h)
	R = al :* _dk_fgap(Y, H, Z, al - 1, nor)
	if (nor) R = editmissing(R :/ J(rows(Y), 1, Z), 0)
	return(R)
}

/* mat = (estimate, standard error, lower bound, upper bound) at 101 lines of the ratio
   sgn sum(w H M k(z)) / sum(w X), with k the function above; M = 1 when m1 is empty; byz = 1: times the line.
   With h2 and x2: the difference (what = dif) or the ratio (rat) of the second to the first.
   hh1 and hh2: the bandwidths for al = 0 */
void _dk_svcd(string scalar y, string scalar h1, string scalar m1, string scalar x1, real scalar hh1,
	string scalar h2, string scalar m2, string scalar x2, real scalar hh2, string scalar what, real scalar sgn,
	real scalar byz, real scalar mn, real scalar mx, real scalar al, real scalar nor, real scalar ci,
	real scalar tt, string scalar mat, | real scalar np, real scalar keep)
{
	struct _dk_des scalar D
	real colvector Y, H1, X1, H2, X2, M1, M2
	real rowvector Z, EST, SE, e, s
	real matrix N1, N2
	real scalar a, b, B
	D = _dk_desget(_dk_known((y, h1, m1, x1, h2, m2, x2)), ci)
	Y = st_data(D.sel, y)
	H1 = st_data(D.sel, h1); X1 = st_data(D.sel, x1)
	M1 = (m1 == "" ? J(rows(Y), 1, sgn) : sgn :* st_data(D.sel, m1))
	H2 = J(0, 1, .); X2 = H2; M2 = H2; N2 = J(0, 0, .)
	if (what != "one") {
		H2 = st_data(D.sel, h2); X2 = st_data(D.sel, x2)
		M2 = (m2 == "" ? J(rows(Y), 1, sgn) : sgn :* st_data(D.sel, m2))
	}
	if (np >= .) np = 101
	Z = (np == 1 ? mn : _dk_dec(mn :+ (0..np-1) :* ((mx - mn) / (np - 1))))
	EST = J(1, np, .); SE = EST; e = .; s = .
	B = _dk_block(rows(Y))
	for (a = 1; a <= np; a = a + B) {
		b = min((np, a + B - 1))
		N1 = _dk_fder(Y, H1 :* M1, Z[|a \ b|], al, nor, hh1)
		if (byz) N1 = N1 :* Z[|a \ b|]
		if (what != "one") N2 = _dk_fder(Y, H2 :* M2, Z[|a \ b|], al, nor, hh2)
		_dk_ratio(D, N1, X1, N2, X2, what, ci, e, s)
		EST[|a \ b|] = e; SE[|a \ b|] = s
	}
	/* keep (cdomc): the points stay in Mata, written in variables by _dk_tosv; else a Stata matrix (itargetg, itargetc: 101 rows at most) */
	if (args() > 20) {
		if (keep) {
			_dk_keep(mat, (EST', SE', (EST - tt :* SE)', (EST + tt :* SE)'))
			return
		}
	}
	st_matrix(mat, (EST', SE', (EST - tt :* SE)', (EST + tt :* SE)'))
}

/* ---- the Lorenz and concentration curves (clorenz with dci, diclorenz) ---- */

/* the ordinates at the shares P: Y ranked by R, the weighted sum cumulated, linear interpolation from (0, 0);
   type nor: over the total; gen: over the total weight; abs: gen minus p times the mean */
real colvector _dk_lgrid(real colvector Y, real colvector R, real colvector W, string scalar type, real colvector P)
{
	real colvector o, pc, lp, out, G, m, v
	real matrix T
	real scalar n, i, j, t, s
	n = rows(Y)
	o = order((R, (1::n)), (1, 2))
	G = W[o] :* Y[o]; T = panelsetup(R[o], 1)              /* the same rank for the same value of R: a straight line between them */
	for (j = 1; j <= rows(T); j++) {
		if (T[j, 2] == T[j, 1] | st_global("DASP_ETHIC") != "balanced") continue
		m = panelsubmatrix(Y[o], j, T); if (min(m) == max(m)) continue
		v = panelsubmatrix(W[o], j, T); if (quadsum(v) <= 0) continue
		G[|T[j, 1] \ T[j, 2]|] = v :* (quadsum(v :* m) / quadsum(v))
	}
	pc = runningsum(W[o]); lp = runningsum(G)
	t = pc[n]; s = lp[n]
	lp = lp :/ (type == "nor" ? s : t)
	pc = pc :/ t
	if (type == "abs") lp = lp - pc :* (s / t)
	out = J(rows(P), 1, .)
	i = 1
	for (j = 1; j <= rows(P); j++) {
		while (i <= n) {
			if (pc[i] >= P[j]) break
			i++
		}
		if (i == 1) out[j] = (pc[1] > 0 ? lp[1] / pc[1] * P[j] : 0)
		else if (i > n) out[j] = lp[n]
		else out[j] = (pc[i] > pc[i-1] ? lp[i-1] + (lp[i] - lp[i-1]) / (pc[i] - pc[i-1]) * (P[j] - pc[i-1]) : lp[i])
	}
	return(out)
}

/* the numerators of the linearised ordinates: H (p v + (Y - v) (R < q)), with q the quantile of the ranking variable
   at p and v = q (Lorenz) or E[Y | R = q] (concentration); abs: minus p H Y */
real matrix _dk_lnum(real colvector Y, real colvector H, real colvector R, real rowvector P, real rowvector Q,
	real rowvector V, string scalar type)
{
	real matrix N, Vm
	real scalar n
	n = rows(Y)
	Vm = J(n, 1, V)
	N = J(n, 1, P :* V) + (J(1, cols(P), Y) - Vm) :* (J(1, cols(P), R) :< J(n, 1, Q))
	if (type == "abs") N = N - J(n, 1, P) :* Y
	return(H :* N)
}

/* mat = (p, ordinate, standard error, lower bound, upper bound) at 101 shares; with y2, the difference of the two.
   f1, f2: the variables size x sampling weight; r1, r2: the ranking variables (empty: the curve of Lorenz) */
void _dk_svlor(string scalar y1, string scalar h1, string scalar f1, string scalar r1, string scalar y2, string scalar h2,
	string scalar f2, string scalar r2, real scalar mn, real scalar mx, string scalar type, real scalar tt, string scalar mat, | real scalar np,
	real colvector at)
{
	struct _dk_des scalar D
	real colvector Y1, H1, R1, X1, Y2, H2, R2, X2, P, Q1, Q2, V1, V2, L, W, s1
	real rowvector EST, SE, e, s
	real matrix N1, N2
	real scalar a, b, B, two
	two = (y2 != "")
	if (args() < 14) np = 101
	if (args() < 15) at = J(0, 1, .)
	D = _dk_desget(_dk_known((y1, h1, f1, r1, y2, h2, f2, r2)), 1)
	P = _dk_grid(mn, mx, np, at)
	Y1 = st_data(D.sel, y1); H1 = st_data(D.sel, h1); W = st_data(D.sel, f1)
	R1 = (r1 == "" ? Y1 : st_data(D.sel, r1))
	X1 = (type == "nor" ? H1 :* Y1 : H1)
	s1 = selectindex(W :> 0)
	Q1 = _dk_qgrid(R1[s1], W[s1], P, mn)
	V1 = (r1 == "" ? Q1 : _dk_est(R1[s1], Y1[s1], W[s1], Q1, _dk_band(r1, f1, rows(s1)), "nw", "npr", J(0, 1, .)))
	L = _dk_lgrid(Y1[s1], R1[s1], W[s1], type, P)
	Y2 = J(0, 1, .); H2 = Y2; R2 = Y2; X2 = Y2; N2 = J(0, 0, .)
	if (two) {
		Y2 = st_data(D.sel, y2); H2 = st_data(D.sel, h2); W = st_data(D.sel, f2)
		R2 = (r2 == "" ? Y2 : st_data(D.sel, r2))
		X2 = (type == "nor" ? H2 :* Y2 : H2)
		s1 = selectindex(W :> 0)
		Q2 = _dk_qgrid(R2[s1], W[s1], P, mn)
		V2 = (r2 == "" ? Q2 : _dk_est(R2[s1], Y2[s1], W[s1], Q2, _dk_band(r2, f2, rows(s1)), "nw", "npr", J(0, 1, .)))
		L = _dk_lgrid(Y2[s1], R2[s1], W[s1], type, P) - L
	}
	EST = J(1, np, .); SE = EST; e = .; s = .
	B = _dk_block(rows(Y1))
	for (a = 1; a <= np; a = a + B) {
		b = min((np, a + B - 1))
		N1 = _dk_lnum(Y1, H1, R1, P[|a \ b|]', Q1[|a \ b|]', V1[|a \ b|]', type)
		if (two) N2 = _dk_lnum(Y2, H2, R2, P[|a \ b|]', Q2[|a \ b|]', V2[|a \ b|]', type)
		_dk_ratio(D, N1, X1, N2, X2, (two ? "dif" : "one"), 1, e, s)
		SE[|a \ b|] = s
	}
	/* at p = 1 a normalised curve is 1 whatever the sample */
	if (type == "nor" & (rows(at) ? P[np] == 1 : mx == 1)) { SE[np] = 0; L[np] = (two ? 0 : 1); }
	_dk_keep(mat, (P, L, SE', L - tt :* SE', L + tt :* SE'))
}

/* ==== the sampling design: the number of strata and of primary sampling units (_dasp_df) ==== */
void _dk_design(string scalar st, string scalar su, string scalar wv)
{
	real matrix M
	real colvector s
	real scalar n
	M = J(st_nobs(), 0, .)
	if (st != "") M = M, st_data(., st)
	if (su != "") M = M, st_data(., su)
	if (wv != "") M = M, st_data(., wv)
	if (cols(M)) {
		if (hasmissing(M)) M = select(M, rowmissing(M) :== 0)
	}
	n = rows(M)
	if (n == 0) {
		st_numscalar("__dk_ns", 0); st_numscalar("__dk_nu", 0)
		return
	}
	if (wv != "") M = (cols(M) > 1 ? M[|1, 1 \ ., cols(M) - 1|] : J(n, 0, .))
	/* the first row of every run of equal values is enough: the files are often in the order of the clusters */
	if (cols(M) & n > 1) {
		s = 1 \ (rowsum(M[|2, 1 \ n, .|] :!= M[|1, 1 \ n - 1, .|]) :> 0)
		M = uniqrows(select(M, s))
	}
	st_numscalar("__dk_nu", su != "" ? rows(M) : n)
	if (st == "") st_numscalar("__dk_ns", 1)
	else          st_numscalar("__dk_ns", rows(uniqrows(M[., 1])))
}

/* ==== ogtpr: the optimal transfers to the groups =====================================================
   Every member of the group g receives T_g; its cost per head of the population is c_g = phi_g T_g (phi_g: the
   share of the group) and sum(c_g) = B. The gaps of the poor, d = z - y, are sorted once by group with their
   cumulated weights, so that each step needs no new pass over the data. */

struct _dk_grp {
	real scalar phi, W, n
	real colvector d, w, cw, cwd, cwd2
}

struct _dk_grp rowvector _dk_ogt_read(string scalar yv, string scalar wv, string scalar gv, real colvector gn, real scalar z)
{
	struct _dk_grp rowvector S
	real matrix X
	real colvector s, d, w, o
	real scalar g, W
	X = st_data(., (yv, wv, gv))
	s = selectindex(X[., 3] :< .)
	W = quadsum(X[s, 2])
	S = _dk_grp(rows(gn))
	for (g = 1; g <= rows(gn); g++) {
		s = selectindex(X[., 3] :== gn[g] :& X[., 1] :< . :& X[., 2] :< .)
		S[g].phi = quadsum(X[selectindex(X[., 3] :== gn[g]), 2]) / W
		S[g].W = quadsum(X[s, 2])
		d = z :- X[s, 1]; w = X[s, 2]
		o = selectindex(d :> 0 :& w :> 0)
		S[g].n = length(o)     /* a group with one member, who is not poor: o is 1 x 0 */
		if (S[g].n) { d = d[o]; w = w[o]; }
		if (S[g].n) {
			o = order((d, (1::rows(d))), (1, 2))
			S[g].d = d[o]; S[g].w = w[o]
			S[g].cw = 0 \ quadrunningsum(w[o])
			S[g].cwd = 0 \ quadrunningsum(w[o] :* d[o])
			S[g].cwd2 = 0 \ quadrunningsum(w[o] :* d[o]:^2)
		}
	}
	return(S)
}

/* the number of elements of d (sorted) below each element of x (sorted) */
real colvector _dk_below(real colvector d, real colvector x)
{
	real colvector o, c, out
	o = order(((x \ d), (J(rows(x), 1, 0) \ J(rows(d), 1, 1))), (1, 2))
	c = runningsum((o :> rows(x)))
	out = J(rows(x) + rows(d), 1, 0)
	out[o] = c
	return(out[|1 \ rows(x)|])
}

/* the fall of the FGT index of the group (its weight times the index, times z^al) when each member, who already
   received s, receives t more, at each t */
real colvector _dk_ogt_fall(struct _dk_grp scalar S, real scalar s, real colvector t, real scalar al, real scalar z)
{
	real colvector k, A, B, C, m, d, w
	real scalar lo, j, n
	n = S.n
	lo = sum(S.d :<= s)
	if (al == 0 | al == 1 | al == 2) {
		k = _dk_below(S.d, s :+ t)
		k = rowmax((k, J(rows(k), 1, lo)))
		A = S.cw[k :+ 1] :- S.cw[lo + 1]
		if (al == 0) return(A)
		B = S.cwd[k :+ 1] :- S.cwd[lo + 1]
		m = S.cw[n + 1] :- S.cw[k :+ 1]
		if (al == 1) return(((B - s :* A) + t :* m) :/ z)
		C = S.cwd2[k :+ 1] :- S.cwd2[lo + 1]
		B = C - 2 * s :* B + s^2 :* A
		return((B + 2 :* t :* ((S.cwd[n + 1] :- S.cwd[k :+ 1]) - s :* m) - t:^2 :* m) :/ z^2)
	}
	A = J(rows(t), 1, 0)
	if (lo >= n) return(A)
	d = S.d[|lo + 1 \ n|] :- s; w = S.w[|lo + 1 \ n|]
	C = (d :/ z) :^ al
	for (j = 1; j <= rows(t); j++) A[j] = quadsum(w :* (C - (rowmax((d :- t[j], J(rows(d), 1, 0))) :/ z) :^ al))
	return(A)
}

/* the sequence of ogtpr on a grid of P points: at each step, the group and the transfer with the largest fall of
   poverty per unit of cost */
real colvector _dk_ogt_fixed(struct _dk_grp rowvector S, real scalar al, real scalar z, real scalar B0, real scalar P0)
{
	real colvector c, ra, th
	real scalar G, B, P, g, h, gap, mx, best, bg, br, s, j
	G = cols(S)
	c = J(G, 1, 0)
	B = B0; P = max((P0, 2)); h = 0
	while (B > 0) {
		best = 0; bg = 0; br = 0
		for (g = 1; g <= G; g++) {
			if (S[g].n == 0 | S[g].phi <= 0) continue
			s = c[g] / S[g].phi
			gap = S[g].d[S[g].n] - s
			mx = min((B / S[g].phi, gap))
			if (mx <= 0) continue
			ra = (1::(P - 1)) :* (mx / P)
			th = S[g].phi / S[g].W :* _dk_ogt_fall(S[g], s, ra :/ S[g].phi, al, z) :/ ra
			mx = max(th)
			if (mx > best) {
				for (j = 1; th[j] < mx; j++) {
				}
				best = mx; bg = g; br = ra[j]
			}
		}
		h++
		if (bg) {
			c[bg] = c[bg] + min((br, B))
			B = B0 - sum(c)
			if (B <= B0 / 10000) {
				c[bg] = c[bg] + B
				B = 0
			}
		}
		printf("{txt}Sequence ...%g:   Remaining p.c. budget %10.3f over %10.3f\n", h, B, B0)
		if (!bg) break
		if (al != 0) P = max((2, trunc((B / B0) * P0)))
	}
	return(c)
}

/* alpha = 0, without a grid: poverty falls only when a transfer reaches the gap of a poor; the efficiency is
   computed at these transfers only, among those that the remaining budget can pay */
real colvector _dk_ogt_event(struct _dk_grp rowvector S, real scalar z, real scalar B0)
{
	real colvector T, e, ra
	real scalar G, B, g, h, lo, hi, best, bg, bt, W, m, j
	G = cols(S)
	T = J(G, 1, 0)
	W = 0
	for (g = 1; g <= G; g++) W = W + S[g].W
	B = B0; h = 0
	while (B > 0) {
		best = 0; bg = 0; bt = 0
		for (g = 1; g <= G; g++) {
			if (S[g].n == 0 | S[g].phi <= 0) continue
			lo = sum(S[g].d :<= T[g])
			hi = sum((S[g].d :- T[g]) :* S[g].phi :<= B * (1 + 1e-12))
			if (hi <= lo) continue
			ra = (S[g].d[|lo + 1 \ hi|] :- T[g]) :* S[g].phi
			e = (S[g].cw[|lo + 2 \ hi + 1|] :- S[g].cw[lo + 1]) :/ W :/ ra
			m = max(e)
			if (m > best) {
				for (j = 1; e[j] < m; j++) {
				}
				best = m; bg = g; bt = S[g].d[lo + j]
			}
		}
		if (!bg) break
		T[bg] = bt
		B = B0
		for (g = 1; g <= G; g++) B = B - S[g].phi * T[g]
		h++
		printf("{txt}Sequence ...%g:   Remaining p.c. budget %10.3f over %10.3f\n", h, max((B, 0)), B0)
	}
	/* a billionth of the line more, so that the last household helped is not left at the line by the rounding */
	for (g = 1; g <= G; g++) {
		if (T[g] > 0) T[g] = T[g] + 1e-9 * z
		T[g] = T[g] * S[g].phi
	}
	return(T)
}

/* alpha >= 1, without a grid: the fall of poverty is concave, so the optimum equalises the marginal fall per unit of
   cost, al/z sum over the poor still below of w ((d - T)/z)^(al-1) / W_g, between the groups that receive.
   alpha = 1: this marginal is a decreasing step function of T, and the budget goes to the steps in their order;
   alpha > 1: the common marginal is found by bisection, and T by group too (in closed form for alpha = 2) */
real scalar _dk_ogt_marg(struct _dk_grp scalar S, real scalar t, real scalar al, real scalar z)
{
	real scalar lo
	lo = sum(S.d :<= t)
	if (lo >= S.n) return(0)
	if (al == 2) return(2 / z^2 * ((S.cwd[S.n + 1] - S.cwd[lo + 1]) - t * (S.cw[S.n + 1] - S.cw[lo + 1])) / S.W)
	return(al / z * quadsum(S.w[|lo + 1 \ S.n|] :* ((S.d[|lo + 1 \ S.n|] :- t) :/ z) :^ (al - 1)) / S.W)
}

real colvector _dk_ogt_level(struct _dk_grp rowvector S, real scalar lam, real scalar al, real scalar z)
{
	real colvector T
	real scalar g, a, b, m, i
	T = J(cols(S), 1, 0)
	for (g = 1; g <= cols(S); g++) {
		if (S[g].n == 0 | S[g].phi <= 0) continue
		if (_dk_ogt_marg(S[g], 0, al, z) <= lam) continue
		a = 0; b = S[g].d[S[g].n]
		for (i = 1; i <= 60; i++) {
			m = (a + b) / 2
			if (_dk_ogt_marg(S[g], m, al, z) > lam) a = m
			else b = m
		}
		T[g] = (a + b) / 2
	}
	return(T)
}

real colvector _dk_ogt_fill(struct _dk_grp rowvector S, real scalar al, real scalar z, real scalar B0)
{
	real colvector T, phi, full, o, x
	real matrix M
	real scalar G, g, a, b, i, B
	G = cols(S)
	T = J(G, 1, 0); phi = T; full = T
	for (g = 1; g <= G; g++) {
		phi[g] = S[g].phi
		if (S[g].n) full[g] = S[g].d[S[g].n]
	}
	if (sum(phi :* full) <= B0) return(phi :* full)          /* the budget takes every poor to the line */
	if (al == 1) {
		M = J(0, 3, .)
		for (g = 1; g <= G; g++) {
			if (S[g].n == 0) continue
			x = S[g].d - (0 \ (S[g].n > 1 ? S[g].d[|1 \ S[g].n - 1|] : J(0, 1, .)))
			M = M \ ((S[g].cw[S[g].n + 1] :- S[g].cw[|1 \ S[g].n|]) :/ S[g].W, x :* phi[g], J(S[g].n, 1, g))
		}
		o = order((-M[., 1], M[., 3], (1::rows(M))), (1, 2, 3))
		B = B0
		for (i = 1; i <= rows(o); i++) {
			a = min((B, M[o[i], 2])); g = M[o[i], 3]
			T[g] = T[g] + a
			B = B - a
			if (B <= 0) break
		}
		return(T)
	}
	b = 0
	for (g = 1; g <= G; g++) {
		if (S[g].n) b = max((b, _dk_ogt_marg(S[g], 0, al, z)))
	}
	a = 0
	for (i = 1; i <= 60; i++) {
		T = _dk_ogt_level(S, (a + b) / 2, al, z)
		if (sum(phi :* T) > B0) a = (a + b) / 2
		else b = (a + b) / 2
	}
	T = phi :* T
	return(T :* (B0 / sum(T)))
}

/* the transfers: the macros cost_1, ..., cost_G (per head of the population) and dcost (what remains) of the caller */
void _dk_ogt(string scalar yv, string scalar wv, string scalar gv, string scalar gmat, real scalar al, real scalar z,
	real scalar B, real scalar P, string scalar mode)
{
	struct _dk_grp rowvector S
	real colvector c
	real scalar g
	S = _dk_ogt_read(yv, wv, gv, st_matrix(gmat)[., 1], z)
	if (mode == "adaptive") c = (al == 0 ? _dk_ogt_event(S, z, B) : _dk_ogt_fill(S, al, z, B))
	else c = _dk_ogt_fixed(S, al, z, B, P)
	for (g = 1; g <= rows(c); g++) st_local("cost_" + strofreal(g), strofreal(c[g], "%21.0g"))
	st_local("dcost", strofreal(max((B - sum(c), 0)), "%21.0g"))
}

/* the perfect targeting of the same budget: the change of the FGT index (in the scalar sname) and the transfer of each
   household (in the variable tv). alpha = 0: the smallest gaps first. alpha >= 1: the poorest are raised to a common
   level, which is the best use of the budget (for alpha = 1 any transfer to the poor below the line has the same effect) */
void _dk_ogt_perfect(string scalar yv, string scalar wv, real scalar al, real scalar z, real scalar B, string scalar tv,
	string scalar sname)
{
	real colvector y, w, d, t, o, cw, cy, r
	real matrix X
	real scalar R, n, i, m, W
	X = st_data(., (yv, wv))
	r = selectindex(rowmissing(X) :== 0)
	y = X[r, 1]; w = X[r, 2]
	W = quadsum(w); R = B * W
	d = rowmax((z :- y, J(rows(y), 1, 0)))
	t = J(rows(y), 1, 0)
	if (quadsum(w :* d) <= R) t = d
	else if (al == 0) {
		o = order((d, (1::rows(d))), (1, 2))
		o = select(o, d[o] :> 0 :& w[o] :> 0)
		for (i = 1; i <= rows(o); i++) {
			t[o[i]] = min((d[o[i]], R / w[o[i]]))
			R = R - t[o[i]] * w[o[i]]
			if (R <= 0) break
		}
	}
	else {
		o = order((y, (1::rows(y))), (1, 2))
		o = select(o, w[o] :> 0)
		n = rows(o)
		cw = quadrunningsum(w[o]); cy = quadrunningsum(w[o] :* y[o])
		m = z
		for (i = 1; i <= n; i++) {
			m = (R + cy[i]) / cw[i]
			if (i == n) break
			if (m <= y[o[i + 1]]) break
		}
		t = rowmax((min((m, z)) :- y, J(rows(y), 1, 0)))
	}
	st_store(r, tv, t)
	if (al == 0) R = quadsum(w :* ((d - t) :> 1e-9 * z)) - quadsum(w :* (d :> 0))
	else R = quadsum(w :* ((d - t) :/ z) :^ al) - quadsum(w :* (d :/ z) :^ al)
	st_numscalar(sname, R / W)
}

/* ==== efgtgro, efgtine: the change of the FGT index when the mean income grows by p % (spread = 0: y becomes
   y (1 + p/100)) or when the incomes are spread around the mean mu (spread = 1: y becomes y + p/100 (y - mu)) ====== */

/* the integral of x^k f(x) from a to b (k = 0 to 2), f being the Gaussian kernel density of Y of bandwidth h, in closed
   form; refl = 1: with the kernels reflected at 0, so that no mass is lost below 0 */
real scalar _dk_kmom(real colvector Y, real colvector W, real scalar h, real scalar a, real scalar b, real scalar k, real scalar refl)
{
	real colvector C, A, B, P, pa, pb, M
	real scalar r, s
	if (b <= a) return(0)
	s = 0
	for (r = 0; r <= refl; r++) {
		C = (r ? -Y : Y)
		A = (a :- C) :/ h; B = (b :- C) :/ h
		P = normal(B) - normal(A)
		if (k == 0) M = P
		else {
			pa = normalden(A); pb = normalden(B)
			if (k == 1) M = C :* P + h :* (pa - pb)
			else M = (C:^2) :* P + (2 * h) :* C :* (pa - pb) + h^2 :* (P - (B :* pb - A :* pa))
		}
		s = s + quadsum(W :* M)
	}
	return(s / quadsum(W))
}

/* the integral of a polynomial c0 + c1 x + c2 x^2 times the density, from a to b */
real scalar _dk_kpol(real colvector Y, real colvector W, real scalar h, real scalar a, real scalar b, real rowvector c, real scalar refl)
{
	real scalar s, k
	s = 0
	for (k = 0; k < cols(c); k++) {
		if (c[k + 1] != 0) s = s + c[k + 1] * _dk_kmom(Y, W, h, a, b, k, refl)
	}
	return(s)
}

/* the change of the FGT index from the density, for alpha = 0, 1 or 2 */
real scalar _dk_elnum(real colvector Y, real colvector W, real scalar h, real scalar al, real scalar z, real scalar p,
	real scalar spread, real scalar mu)
{
	real scalar g, r, lo, refl, b, A
	r = p / 100; g = 1 + r
	if (al != 0 & al != 1 & al != 2) return(.)
	if (p == 0) return(0)
	refl = (min(Y) >= 0)
	lo = (refl ? 0 : min(Y) - 40 * h)
	if (!spread) {
		b = z / g                                   /* the poor above b leave poverty */
		if (al == 0) return(-_dk_kpol(Y, W, h, b, z, 1, refl))
		if (al == 1) return(_dk_kpol(Y, W, h, lo, b, (0, -r / z), refl) + _dk_kpol(Y, W, h, b, z, (-1, 1 / z), refl))
		return(_dk_kpol(Y, W, h, lo, b, (0, -2 * r / z, r * (r + 2) / z^2), refl) + _dk_kpol(Y, W, h, b, z, (-1, 2 / z, -1 / z^2), refl))
	}
	b = (z + r * mu) / g                            /* the income that becomes z */
	if (al == 0) return(z <= mu ? _dk_kpol(Y, W, h, z, b, 1, refl) : -_dk_kpol(Y, W, h, b, z, 1, refl))
	A = z + r * mu
	if (al == 1) {
		if (z <= mu) return(_dk_kpol(Y, W, h, lo, z, (r * mu / z, -r / z), refl) + _dk_kpol(Y, W, h, z, b, (A / z, -g / z), refl))
		return(_dk_kpol(Y, W, h, lo, b, (r * mu / z, -r / z), refl) + _dk_kpol(Y, W, h, b, z, (-1, 1 / z), refl))
	}
	if (z <= mu) return(_dk_kpol(Y, W, h, lo, z, ((A^2 - z^2) / z^2, -2 * (A * g - z) / z^2, (g^2 - 1) / z^2), refl) +
		_dk_kpol(Y, W, h, z, b, (A^2 / z^2, -2 * A * g / z^2, g^2 / z^2), refl))
	return(_dk_kpol(Y, W, h, lo, b, ((A^2 - z^2) / z^2, -2 * (A * g - z) / z^2, (g^2 - 1) / z^2), refl) +
		_dk_kpol(Y, W, h, b, z, (-1, 2 / z, -1 / z^2), refl))
}

/* the matrix mat: one row by percentage (p0 to p1 in np points), the columns: analytical, simulated, log-normal model,
   numerical (missing for the approaches not asked). y: the income; hs: the size in the group; ht: the size; w: the
   sampling weight; semi = 1: the change itself, else the change over the index of the population */
void _dk_elas(string scalar yv, string scalar hsv, string scalar htv, string scalar wv, real scalar al, real scalar z,
	string scalar appr, real scalar semi, real scalar spread, real scalar p0, real scalar p1, real scalar np, string scalar mat)
{
	real colvector r, Y, HS, HT, W, F, N, D, S, pos, L
	real matrix E
	real scalar i, p, mu, pt, h, e, m, s, mp, all, n, c
	string scalar fw
	all = (appr == "all")
	r = selectindex(_dk_known((yv, hsv, htv, wv)))
	Y = st_data(r, yv); HS = st_data(r, hsv); HT = st_data(r, htv); W = st_data(r, wv)
	F = HS :* W
	mu = quadsum(F :* Y) / quadsum(F)
	N = (Y :< z)
	if (al > 0) N = N :* (rowmax((J(rows(Y), 1, 0), 1 :- Y :/ z)) :^ al)
	pt = (semi ? 1 : quadsum(HT :* W :* N) / quadsum(HT :* W))
	c = quadsum(F :* N) / quadsum(F)
	E = J(np, 4, .)
	if (all | appr == "analytic" | appr == "numeric") {
		fw = st_tempname()
		(void) st_addvar("double", fw)
		st_store(r, fw, F)
		h = _dk_band(yv, fw, st_nobs())
		st_dropvar(fw)
	}
	if (all | appr == "analytic") {
		if (al == 0) e = (spread ? mu - z : -z) * quadsum(F :* normalden((z :- Y) :/ h)) / h / quadsum(F)
		else {
			D = (Y :< z)
			if (al != 1) D = D :* (rowmax((J(rows(Y), 1, 0), 1 :- Y :/ z)) :^ (al - 1))
			e = al * (c + (spread ? mu / z - 1 : -1) * quadsum(F :* D) / quadsum(F))
		}
		for (i = 1; i <= np; i++) E[i, 1] = e / pt * (p0 + (i - 1) * (np > 1 ? (p1 - p0) / (np - 1) : 0)) / 100
	}
	if (!spread & (all | appr == "lnmodel")) {
		pos = selectindex(Y :> 0 :& F :> 0)
		L = ln(Y[pos])
		n = rows(L)
		m = quadsum(F[pos] :* L) / quadsum(F[pos])
		s = sqrt(quadsum(F[pos] :* (L :- m):^2) / quadsum(F[pos]) * n / (n - 1))
		e = .
		if (al == 0) e = -normalden((ln(z) - ln(mu)) / s + s / 2) / s
		if (al == 1) {
			mp = quadsum(F :* (Y :< z))
			mp = (mp > 0 ? quadsum(F :* Y :* (Y :< z)) / mp : 0)
			e = -mp / z * normal((ln(z) - m) / s)
		}
		for (i = 1; i <= np; i++) E[i, 3] = e / pt * (p0 + (i - 1) * (np > 1 ? (p1 - p0) / (np - 1) : 0)) / 100
	}
	for (i = 1; i <= np; i++) {
		p = p0 + (i - 1) * (np > 1 ? (p1 - p0) / (np - 1) : 0)
		if (all | appr == "simulated") {
			/* in single precision, like most incomes in the files: 6666.667 x 1.5 reaches a line of 10000 */
			S = floatround(spread ? Y + (p / 100) :* (Y :- mu) : Y :* (1 + p / 100))
			N = (S :< z)
			if (al > 0) N = N :* (rowmax((J(rows(Y), 1, 0), 1 :- S :/ z)) :^ al)
			E[i, 2] = (p == 0 ? 0 : (quadsum(F :* N) / quadsum(F) - c) / pt)
		}
		if (all | appr == "numeric") E[i, 4] = _dk_elnum(Y, F, h, al, z, p, spread, mu) / pt
	}
	st_matrix(mat, E :+ 0)
}

/* ==== sums of a Gaussian kernel at every observation ====
   S_i = sum_j W_j exp(-((X_i - X_j)/h)^2 / 2), and its derivative with respect to X_i / h. These are the sums of all the
   pairs, to the precision of the computer (_dk_lsum), without computing the pairs one by one.                       */
void _dk_ksum(real colvector X, real matrix W, real scalar h, real matrix S, real matrix L)
{
	real colvector o, x
	real matrix P, Z
	real scalar k
	k = cols(W); o = order(X, 1); x = X[o]
	P = panelsetup(x, 1)
	Z = _dk_spread(_dk_lsum(x[P[., 1]], panelsum(W[o, .], P), h, 1), P)
	S = J(rows(X), k, .); L = S
	S[o, .] = Z[|1, 1 \ ., k|]
	L[o, .] = Z[|1, k + 1 \ ., 2 * k|]
}

/* sum_j w_j exp(-((x - y_j)/h)^2 / 2) at each x, all the pairs */
real colvector _dk_far(real colvector x, real colvector y, real colvector w, real scalar h)
{
	real colvector o, X, Y, r, v
	real matrix P, Q
	real scalar l, u, b
	o = order(x, 1); P = panelsetup(x[o], 1); X = x[o][P[., 1]]
	v = order(y, 1); Q = panelsetup(y[v], 1); Y = y[v][Q[., 1]]'; r = panelsum(w[v], Q)
	v = J(rows(X), 1, .); b = max((1, floor(2e6 / cols(Y))))
	for (l = 1; l <= rows(X); l = u + 1) {
		u = min((rows(X), l + b - 1))
		v[|l \ u|] = exp(-0.5 * (((X[|l \ u|] :- J(u - l + 1, 1, Y)) / h) :^ 2)) * r
	}
	X = J(rows(x), 1, .); X[o] = _dk_spread(v, P)
	return(X)
}
/* the density at every observation, to the power al (the polarization index of Duclos, Esteban and Ray) */
void _dk_fker(string scalar yv, string scalar wv, real scalar h, real scalar al, string scalar out)
{
	real colvector s, y, w, r, i
	real matrix S, L
	y = st_data(., yv); w = st_data(., wv)
	s = selectindex((y :< .) :& (w :< .))
	if (rows(s) == 0) return
	y = y[s]; w = w[s]
	_dk_ksum(y, w, h, S, L)
	/* far from the observations that have a weight (the rich households for the density of a poor group), the sum is small
	   in front of the precision of _dk_lsum, and a power makes that precision larger: these sums are done pair by pair */
	r = selectindex(S :< 1e-9 * max(S))
	if (rows(r) * cols(r)) {
		i = selectindex(w :!= 0)
		S[r] = _dk_far(y[r], y[i], w[i], h)
	}
	st_store(s, out, (S / (h * sqrt(2 * pi()) * quadsum(w))) :^ al)
}

/* ==== Shapley decompositions: the index of every subset of components (dsineqs, dsineqg, rbdineq, dfgts) ====
   shapar.ado has written the subsets in the first 2^g observations (_o1 to _og: missing = the component is out);
   these functions write the index of each subset in _shav.                                                     */
real scalar _dk_ineq(real colvector y, real colvector w, string scalar index, real scalar p)
{
	real colvector C, s, v, z
	real scalar S, mu, E
	S = quadsum(w); mu = quadsum(w :* y) / S
	if (index == "gini") {
		s = order(y, 1); v = w[s]
		C = quadrunningsum(v)
		/* the weights of the ranks: (S - C_before)^2 - (S - C)^2, over S^2 */
		return(1 - (quadsum((v :* ((2 * S) :- ((2 * C) - v))) :* y[s]) / (S * S)) / mu)
	}
	if (index == "cvar") return(sqrt(max((0, (quadsum(w :* (y :^ 2)) / S) / (mu * mu) - 1))))
	if (index == "atk") {
		z = w :* (p == 1 ? ln(y) : y :^ (1 - p))
		E = _dk_meanx(z, w)
		return(p == 1 ? 1 - exp(E) / mu : 1 - (E ^ (1 / (1 - p))) / mu)
	}
	if (p == 0) return(ln(mu) - _dk_meanx(w :* ln(y), w))
	if (p == 1) return(_dk_meanx((w :* y) :* ln(y :+ (y :== 0)), w) / mu - ln(mu))
	return((_dk_meanx(w :* (y :^ p), w) / (mu ^ p) - 1) / (p * (p - 1)))
}
/* sum z / sum w; the observations whose utility is not defined are left out of the first sum, as before */
real scalar _dk_meanx(real colvector z, real colvector w)
{
	real scalar m
	m = missing(z)
	return((quadsum(z) / (rows(z) - m)) / (quadsum(w) / rows(w)))
}
real matrix _dk_subsets(real scalar g)
{
	return(st_data((1, 2 ^ g), st_varindex("_o" :+ strofreal(1..g))) :< .)
}
void _dk_shvineq(string scalar comps, string scalar wv, string scalar index, real scalar p, real scalar shift, real scalar mu, real scalar loga)
{
	real matrix C, O
	real colvector w, s, y, R
	real scalar i
	C = st_data(., tokens(comps)); w = st_data(., wv)
	s = selectindex((rowmissing(C) :== 0) :& (w :< .))
	C = C[s, .]; w = w[s]
	O = _dk_subsets(cols(C))
	R = J(rows(O), 1, .)
	for (i = 1; i <= rows(O); i++) {
		y = C * O[i, .]'
		if (shift) y = y :+ (mu - quadsum(w :* y) / quadsum(w))
		if (loga) y = exp(y)
		R[i] = _dk_ineq(y, w, index, p)
	}
	st_store((1, rows(O)), "_shav", R)
}
/* rbdineq: the contribution of a categorical variable, divided between its categories (value of Owen). The other components come before
   or after the whole variable, and its categories one after the other; a category that is out is at its mean                        */
void _dk_shvcat(string scalar others, string scalar cats, string scalar wv, string scalar index, real scalar p, real scalar shift, real scalar mu, real scalar loga, string scalar out)
{
	real matrix O, C
	real colvector w, b, y, s
	real rowvector R, G, n
	real scalar T, S, i, m, q, t, W
	O = st_data(., tokens(others)); C = st_data(., tokens(cats)); w = st_data(., wv)
	s = selectindex((rowmissing(C) :== 0) :& (rowmissing(O) :== 0) :& (w :< .))
	O = O[s, .]; C = C[s, .]; w = w[s]; W = quadsum(w); q = cols(C)
	C = C :- (quadcross(w, C) / W)
	if (shift & cols(O) > 1) {
		n = _dk_cmax(O :- O[1, .])
		if (any(n :> 0)) O = O[., selectindex(n :> 0)]
	}
	m = cols(O); R = J(1, q, 0); n = J(1, 2 ^ q, 0)
	for (S = 0; S < 2 ^ q; S++) for (i = 1; i <= q; i++) n[S + 1] = n[S + 1] + _dk_bit(S, i)
	for (T = 0; T < 2 ^ m; T++) {
		b = J(rows(w), 1, 0); t = 0
		for (i = 1; i <= m; i++) if (_dk_bit(T, i)) {
			b = b + O[., i]; t++
		}
		G = J(1, 2 ^ q, .)
		for (S = 0; S < 2 ^ q; S++) {
			y = b
			for (i = 1; i <= q; i++) if (_dk_bit(S, i)) y = y + C[., i]
			if (shift) y = y :+ (mu - quadsum(w :* y) / W)
			if (loga) y = exp(y)
			G[S + 1] = _dk_ineq(y, w, index, p)
		}
		for (S = 0; S < 2 ^ q; S++) for (i = 1; i <= q; i++) if (!_dk_bit(S, i)) {
			R[i] = R[i] + _dk_shw(t, m + 1) * _dk_shw(n[S + 1], q) * (G[S + 2 ^ (i - 1) + 1] - G[S + 1])
		}
	}
	st_matrix(out, R)
}
real scalar _dk_bit(real scalar a, real scalar i)
{
	return(mod(floor(a / 2 ^ (i - 1)), 2))
}
real scalar _dk_shw(real scalar s, real scalar m)
{
	return(exp(lnfactorial(s) + lnfactorial(m - s - 1) - lnfactorial(m)))
}
real rowvector _dk_cmax(real matrix X)
{
	return(colmax(abs(X)))
}
/* dsineqg: the groups of the subset keep their inequality, the others are at their mean */
void _dk_shvineqg(string scalar yv, string scalar mkv, string scalar muv, string scalar gv, string scalar gnv, string scalar wv,
	string scalar index, real scalar p, real scalar c2, real scalar g)
{
	real matrix O
	real colvector y, mk, mu, gr, w, s, R, gn, in, k
	real scalar i, c1, c3
	y = st_data(., yv); mk = st_data(., mkv); mu = st_data(., muv); gr = st_data(., gv); w = st_data(., wv)
	s = selectindex((y :< .) :& (w :< .) :& (mk :< .) :& (gr :< .))
	y = y[s]; mk = mk[s]; mu = mu[s]; gr = gr[s]; w = w[s]
	O = _dk_subsets(g); gn = st_data((1, g), gnv)
	k = J(rows(y), 1, 0)
	for (i = 1; i <= g; i++) k = k + (i * (gr :== gn[i]))
	R = J(rows(O), 1, .)
	for (i = 1; i <= rows(O); i++) {
		in = (O[i, .]')[k]
		c1 = _dk_ineq((in :* y) + ((1 :- in) :* mk), w, index, p)
		c3 = _dk_ineq((in :* ((y :* mu) :/ mk)) + ((1 :- in) :* mu), w, index, p)
		R[i] = 0.5 * (c1 - c2 + c3)
	}
	st_store((1, rows(O)), "_shav", R)
}
/* dfgts: the FGT index of every subset (dste = 0), or the weighted sum over the subsets at each observation (_vega) */
void _dk_shvfgt(string scalar comps, string scalar wv, string scalar hv, real scalar al, string scalar zv, real scalar dste)
{
	real matrix C, O, Y, V, A
	real colvector w, s, R, h
	real scalar i, j, k, g, B, S
	real colvector z
	C = st_data(., tokens(comps)); w = st_data(., wv); h = st_data(., hv); z = st_data(., zv)
	s = selectindex((rowmissing(C) :== 0) :& (w :< .))
	C = C[s, .]; w = w[s]; h = h[s]; z = z[s]; g = cols(C)
	O = _dk_subsets(g); S = quadsum(w)
	R = J(rows(O), 1, .); V = J(rows(C), g, 0)
	if (dste) A = st_data((1, rows(O)), st_varindex("_shapwe" :+ strofreal(1..g)))
	B = max((1, floor(2e6 / rows(C))))
	for (i = 1; i <= rows(O); i = j + 1) {
		j = min((rows(O), i + B - 1))
		/* the components added one after the other, in single precision, as Stata adds them in a variable: the persons
		   whose total is the poverty line are counted the same way */
		Y = J(rows(C), j - i + 1, 0)
		for (k = 1; k <= g; k++) Y = floatround(Y + (C[., k] * O[|i, k \ j, k|]'))
		if (al == 0) Y = (Y :< z)
		else Y = editmissing((Y :< z) :* ((abs(z :- Y) :/ z) :^ al), 0)
		if (dste) V = V + ((h :* Y) * A[|i, 1 \ j, g|])
		else R[|i \ j|] = (quadcross(w, Y) / S)'
	}
	if (dste) st_store(s, st_varindex("_vega" :+ strofreal(1..g)), V)
	else st_store((1, rows(O)), "_shav", R)
}

/* ==== dtcpov: the bias of chronic poverty for a small number of periods, by resampling the periods ====
   For each person, T periods are drawn with replacement among the T observed, and the mean over the draws is taken of
   type 1: ((z - mean income)/z)^al below the line (Jalan and Ravallion);  type 2: (mean of the gaps^al)^(1/al)
   (Duclos, Araar and Giles). Up to 8 periods, the mean over ALL the possible draws, with their probabilities;
   beyond, nrep draws of each person.                                                                          */
real matrix _dk_multisets(real scalar T, real scalar parts)
{
	real matrix A, B
	real scalar k
	if (parts == 1) return(T)
	A = J(0, parts, .)
	for (k = 0; k <= T; k++) {
		B = _dk_multisets(T - k, parts - 1)
		A = A \ (J(rows(B), 1, k), B)
	}
	return(A)
}
real matrix _dk_tpval(real matrix M, real scalar z, real scalar al, real scalar type)
{
	if (type == 2) return(M :^ (1 / al))
	if (al == 0) return(M :< z)
	return((M :< z) :* ((abs(z :- M) / z) :^ al))
}
void _dk_tpboot(string scalar vars, real scalar z, real scalar al, real scalar nrep, real scalar type, string scalar out)
{
	real matrix X, K
	real colvector s, p, R, v, i, M
	real scalar T, n, l, u, B, b, t
	X = st_data(., tokens(vars)); T = cols(X)
	s = selectindex(rowmissing(X) :== 0)
	X = X[s, .]; n = rows(X)
	if (type == 2) X = (X :< z) :* ((abs(z :- X) / z) :^ al)
	R = J(n, 1, 0)
	if (T <= 8) {
		K = _dk_multisets(T, T)
		p = exp(lnfactorial(T) :- rowsum(lnfactorial(K)) :- (T * ln(T)))
		B = max((1, floor(4e6 / rows(K))))
		for (l = 1; l <= n; l = u + 1) {
			u = min((n, l + B - 1))
			R[|l \ u|] = _dk_tpval((X[|l, 1 \ u, T|] * K') / T, z, al, type) * p
		}
	}
	else {
		v = vec(X); i = 1::n
		for (b = 1; b <= nrep; b++) {
			M = J(n, 1, 0)
			for (t = 1; t <= T; t++) M = M + v[(floor(T * runiform(n, 1)) * n) + i]
			R = R + _dk_tpval(M / T, z, al, type)
		}
		R = R / nrep
	}
	st_store(s, out, R)
}

/* ==== domineq: the curve known at the points (p, l), read at the points q (increasing), by linear interpolation ==== */
void _dk_lerp(string scalar qv, string scalar pv, string scalar lv, string scalar out)
{
	real colvector q, p, l, r, s
	real scalar i, j, n
	q = st_data(., qv); s = selectindex(st_data(., pv) :< .)
	p = st_data(s, pv); l = st_data(s, lv); n = rows(p)
	r = J(rows(q), 1, .); i = 1
	for (j = 1; j <= rows(q); j++) {
		if (q[j] >= .) continue
		while (i < n) {
			if (p[i] >= q[j]) break
			i++
		}
		if (q[j] > p[i]) continue
		r[j] = (i > 1 ? l[i-1] + ((l[i] - l[i-1]) / (p[i] - p[i-1])) * (q[j] - p[i-1]) : (l[1] / p[1]) * q[j])
	}
	st_store(., out, r)
}
/* the points where the search of an intersection has something to do: the difference is nil, or changes its sign at the
   next point. They go to the first rows of out; the macros _nev (their number) and _nz1 (the first point that is not nil) */
void _dk_events(string scalar dv, real scalar chk, string scalar out)
{
	real colvector d, a, b, e, v
	real scalar k
	d = st_data(., dv)
	st_local("_nev", "0"); st_local("_nz1", strofreal(chk + 1, "%12.0f"))
	if (chk < 2) return
	a = d[|2 \ chk|]; b = d[|3 \ chk + 1|]
	e = selectindex((a :== 0) :| ((a :> 0) :& (b :< 0)) :| ((a :< 0) :& (b :> 0)))
	v = J(rows(d), 1, .)
	k = rows(e) * cols(e)
	if (k) v[|1 \ k|] = e :+ 1
	st_store(., out, v)
	st_local("_nev", strofreal(k, "%12.0f"))
	e = selectindex(a :!= 0)
	if (rows(e) * cols(e)) st_local("_nz1", strofreal(e[1] + 1, "%12.0f"))
}

/* ==== imbi ==== */
/* the quantile groups of y within each region 1..nreg, as xtile with analytic weights */
void _dk_xtileby(string scalar yv, string scalar wv, string scalar gv, real scalar nreg, real scalar nq, string scalar out)
{
	real colvector y, w, g, s, x, f, c, cut, r, o
	real scalar k, j, i, P, n
	s = selectindex((st_data(., yv) :< .) :& (st_data(., wv) :< .) :& (st_data(., wv) :> 0) :& (st_data(., gv) :< .))
	y = st_data(s, yv); w = st_data(s, wv); g = st_data(s, gv)
	r = J(rows(y), 1, .)
	for (k = 1; k <= nreg; k++) {
		o = selectindex(g :== k); n = rows(o) * cols(o)
		if (n == 0) continue
		o = o[order(y[o], 1)]; x = y[o]; f = w[o]; c = quadrunningsum(f)
		cut = J(nq - 1, 1, .); i = 1
		for (j = 1; j < nq; j++) {
			P = c[n] * j / nq
			while (i < n) {
				if (c[i] > P * (1 + 1e-15) | reldif(c[i], P) < 1e-12) break
				i++
			}
			cut[j] = (reldif(c[i], P) < 1e-12 & i < n ? (x[i] + x[i+1]) / 2 : x[i])
		}
		r[o] = J(n, 1, 1)
		for (j = 1; j < nq; j++) r[o] = r[o] + (x :> cut[j])
	}
	st_store(s, out, r)
}
/* the sums of w*y and of w by region (rows) and quintile (columns 2 to 6; column 1: no quintile) */
void _dk_cells(real colvector c, real colvector w, real colvector y, real matrix A, real matrix B)
{
	real colvector o, v
	real matrix T, S
	real scalar i
	A = J(rows(A), 6, 0); B = A
	o = selectindex((y :< .) :& (c :> 0))
	if (rows(o) * cols(o) == 0) return
	o = o[order(c[o], 1)]; v = c[o]
	T = panelsetup(v, 1)
	S = panelsum((w[o] :* y[o], w[o]), T)
	for (i = 1; i <= rows(T); i++) {
		A[ceil(v[T[i, 1]] / 6), mod(v[T[i, 1]] - 1, 6) + 1] = S[i, 1]
		B[ceil(v[T[i, 1]] / 6), mod(v[T[i, 1]] - 1, 6) + 1] = S[i, 2]
	}
}
/* the ratio of the means of y1 and y2, for quintile j of region i (qout) and for the other quintiles of the region (lout);
   row (j-1)*nreg + i, as in the regression of Ajwad and Quentin; wout: the weight of the cell */
void _dk_imbi(string scalar y1, string scalar y2, string scalar wv, string scalar gv, string scalar qv, real scalar nreg,
	string scalar qout, string rowvector lout, string scalar wout)
{
	real matrix A1, B1, A2, B2, A0, B0, L
	real colvector g, q, w, c, R, W
	real scalar i, j, p, k
	g = st_data(., gv); q = st_data(., qv); w = editmissing(st_data(., wv), 0)
	q = editmissing(q :* ((q :>= 1) :& (q :<= 5)), 0)
	g = editmissing(g :* ((g :>= 1) :& (g :<= nreg)), 0)
	c = (g :> 0) :* ((6 * (g :- 1)) + q :+ 1)
	A1 = A2 = A0 = B1 = B2 = B0 = J(nreg, 6, 0)
	_dk_cells(c, w, st_data(., y1), A1, B1)
	_dk_cells(c, w, st_data(., y2), A2, B2)
	_dk_cells(c, w, J(rows(w), 1, 1), A0, B0)
	R = W = J(5 * nreg, 1, .); L = J(5 * nreg, 5, 0)
	for (j = 1; j <= 5; j++) {
		for (i = 1; i <= nreg; i++) {
			p = ((j - 1) * nreg) + i
			R[p]    = (A1[i, 1+j] / B1[i, 1+j]) / (A2[i, 1+j] / B2[i, 1+j])
			L[p, j] = ((sum(A1[i, .]) - A1[i, 1+j]) / (sum(B1[i, .]) - B1[i, 1+j])) /
			          ((sum(A2[i, .]) - A2[i, 1+j]) / (sum(B2[i, .]) - B2[i, 1+j]))
			W[p]    = B0[i, 1+j]
		}
	}
	k = min((rows(R), st_nobs()))
	st_store((1, k), qout, R[|1 \ k|]); st_store((1, k), lout, L[|1, 1 \ k, 5|]); st_store((1, k), wout, W[|1 \ k|])
}

/* ==== horizontal inequity: the decomposition of Duclos, Jalbert and Araar (2003) ====
   dI = I(X) - I(N) = V - H - R, with the ethical Gini-Atkinson index, the rank weights shared between equals
   (Urban 2013), the expected net income E[N|X] by a local polynomial, and a Rao-Wu bootstrap of the
   survey design for the standard errors.  Observations are sorted by X, then by N, once and for all:
   a replication only changes the weights.                                                              */

/* the S-Gini rank weights of observations sorted from the poorest to the richest */
real colvector _dk_sgw(real colvector f, real scalar rho)
{
	real colvector C
	real scalar S
	C = quadrunningsum(f); S = C[rows(C)]
	C = C :/ S
	C = rowmax((1 :- C, J(rows(C), 1, 0)))
	return((((1 \ C)[|1 \ rows(C)|]) :^ rho) - (C :^ rho))
}

/* the index 1 - EDE/mean; P: the panels of the equal ranks, whose rank weights are shared (0x0: not shared) */
real rowvector _dk_gatk(real colvector Y, real colvector f, real scalar rho, real scalar eps, real matrix P)
{
	real colvector w, U, a
	real scalar mu, Z, S
	w = _dk_sgw(f, rho)
	if (rows(P)) {
		a = editmissing(panelsum(w, P) :/ panelsum(f, P), 0)
		w = f :* (rows(P) == rows(f) ? a : _dk_spread(a, P))
	}
	S = quadsum(f)
	mu = quadsum(f :* Y) / S
	if (eps == 1) Z = exp(quadsum(w :* ln(Y)))
	else {
		U = (Y :> 0) :* (abs(Y) :^ (1 - eps))
		Z = quadsum(w :* editmissing(U, 0)) ^ (1 / (1 - eps))
	}
	return((1 - Z / mu, Z, mu))
}
/* the rows of a, one per panel, given to every observation of the panel */
real matrix _dk_spread(real matrix a, real matrix P)
{
	real colvector m
	m = J(P[rows(P), 2], 1, 0)
	m[P[., 1]] = J(rows(P), 1, 1)
	return(a[runningsum(m), .])
}

/* Silverman's bandwidth of the gross income; m: the number of observations of the rule */
real scalar _dk_hiband(real colvector X, real colvector f, real scalar m)
{
	real colvector s, x, g, c
	real scalar S, mu, sd, q1, q3, i
	s = selectindex(f :> 0)
	x = X[s]; g = f[s]
	S = quadsum(g); mu = quadsum(g :* x) / S
	sd = sqrt(quadsum(g :* ((x :- mu) :^ 2)) / S)
	c = (quadrunningsum(g) - 0.5 * g) / S
	q1 = _dk_hiq(x, c, .25); q3 = _dk_hiq(x, c, .75)
	i = (q3 - q1) / 1.34
	return(0.9 * (i > 0 ? min((sd, i)) : sd) * m ^ (-1 / 5))
}
real scalar _dk_hiq(real colvector x, real colvector c, real scalar p)
{
	real scalar i
	i = sum(c :<= p)
	if (i == 0) return(x[1])
	if (i == rows(x)) return(x[i])
	return(x[i] + (x[i+1] - x[i]) * (p - c[i]) / (c[i+1] - c[i]))
}

/* for every x of X (sorted, different values): the sums over all the observations j of W_j z^q exp(-z^2/2), z = (X_j - x)/h,
   for q = 0..D (the columns (q*k)+1 to (q+1)*k). Every pair counts: the exponentials of the pairs are not computed one by
   one, but by their Taylor series around the centres of intervals of h/2, taken to the order where what is left is under
   the precision of the computer (1e-14 of the largest weight of the kernel). The pairs farther than 9 h: exp(-40.5). */
real matrix _dk_lsum(real colvector X, real matrix W, real scalar h, real scalar D)
{
	real colvector c, d, g, cell
	real matrix P, M, R, U, H0, H1, H2, T, Z, S
	real scalar n, m, k, Q, B, a, b, i, j, s, l, r, u
	n = rows(X); k = cols(W); Q = 22; B = 64
	c = floor((X :- X[1]) / (h / 2)); P = panelsetup(c, 1); m = rows(P)
	c = ((c[P[., 1]] :+ 0.5) * (h / 2)) :+ X[1]
	g = J(n, 1, 0); g[P[., 1]] = J(m, 1, 1); cell = runningsum(g)
	d = (X - c[cell]) / h
	/* the moments of the intervals: the sums of W (-d)^a / a! */
	M = J(m, k * (Q + 1), 0); T = W
	for (a = 0; a <= Q; a++) {
		if (a) T = -(T :* d) / a
		M[|1, (a * k) + 1 \ m, (a + 1) * k|] = panelsum(T, P)
	}
	/* R_u: the sums over the intervals and over a of He_(u+a)(U) exp(-U^2/2) M_a, u = 0..D+Q */
	R = J(m, k * (D + Q + 1), 0)
	i = j = 1
	for (s = 1; s <= m; s = b + 1) {
		b = min((m, s + B - 1))
		while (c[i] < c[s] - (9.5 * h)) i++
		j = max((j, b))
		while (j < m) {
			if (c[j + 1] > c[b] + (9.5 * h)) break
			j++
		}
		U = (J(1, b - s + 1, c[|i \ j|]) :- c[|s \ b|]')' / h
		H0 = exp(-0.5 * (U :^ 2)); H1 = U :* H0
		for (l = 0; l <= D + Q; l++) {
			if (l > 1) {
				H2 = (U :* H1) - ((l - 1) * H0)
				H0 = H1; H1 = H2
			}
			a = min((l, Q))
			T = (l == 0 ? H0 : H1) * M[|i, 1 \ j, (a + 1) * k|]
			for (r = 0; r <= a; r++) {
				u = l - r
				R[|s, (u * k) + 1 \ b, (u + 1) * k|] = R[|s, (u * k) + 1 \ b, (u + 1) * k|] + T[|1, (r * k) + 1 \ ., (r + 1) * k|]
			}
		}
	}
	/* at each x, the sums of W He_r(z) exp(-z^2/2) */
	S = J(n, k * (D + 1), 0); g = J(n, 1, 1)
	if (n > 10 * m) {            /* many observations in each interval: one product of matrices by interval */
		T = J(n, Q + 1, 1)
		for (a = 1; a <= Q; a++) T[., a + 1] = (T[., a] :* d) / a
		c = vec((((0..Q) # J(1, k * (D + 1), 1)) + (J(1, Q + 1, 1) # ((0..D) # J(1, k, 1)))) * k)' + J(1, (Q + 1) * (D + 1), 1..k)
		for (s = 1; s <= m; s++) {
			S[|P[s, 1], 1 \ P[s, 2], .|] = T[|P[s, 1], 1 \ P[s, 2], .|] * rowshape(R[s, c], Q + 1)
		}
	}
	else for (a = 0; a <= Q; a++) {
		if (a) g = (g :* d) / a
		for (r = 0; r <= D; r++) {
			T = R[|1, ((r + a) * k) + 1 \ m, (r + a + 1) * k|]
			S[|1, (r * k) + 1 \ n, (r + 1) * k|] = S[|1, (r * k) + 1 \ n, (r + 1) * k|] + (g :* T[cell, .])
		}
	}
	/* z^q from the Hermite polynomials: z^q = sum_i q! / (2^i i! (q-2i)!) He_(q-2i)(z) */
	Z = S
	for (r = 2; r <= D; r++) {
		for (i = 1; i <= floor(r / 2); i++) {
			Z[|1, (r * k) + 1 \ n, (r + 1) * k|] = Z[|1, (r * k) + 1 \ n, (r + 1) * k|] +
				(exp(lnfactorial(r) - (i * ln(2)) - lnfactorial(i) - lnfactorial(r - (2 * i))) *
				S[|1, ((r - (2 * i)) * k) + 1 \ n, (r - (2 * i) + 1) * k|])
		}
	}
	return(Z)
}

/* the columns of N explained by X, at every X (sorted): the local polynomial of degree deg, 0 (local mean) to 3, at every
   different X, with all the observations */
real matrix _dk_epi(real colvector X, real matrix N, real colvector f, real scalar h, real scalar deg)
{
	real colvector x, lo, hi, s
	real matrix P, W, Z, E, M, T
	real scalar k, q, m
	k = cols(N)
	P = panelsetup(X, 1); x = X[P[., 1]]; m = rows(x)
	W = panelsum((f, f :* N), P)
	Z = _dk_lsum(x, W, h, 2 * deg)
	M = J(m, (2 * deg) + 1, .); T = J(m, k * (deg + 1), .)
	for (q = 0; q <= 2 * deg; q++) {
		M[., q + 1] = Z[., (q * (k + 1)) + 1]
		if (q <= deg) T[|1, (q * k) + 1 \ ., (q + 1) * k|] = Z[|1, (q * (k + 1)) + 2 \ ., (q + 1) * (k + 1)|]
	}
	E = _dk_lpsolve(M, T, deg, k)[|1, 1 \ ., k|]
	/* an expected value lies between the smallest and the largest value */
	s = selectindex(f :> 0); lo = colmin(N[s, .]); hi = colmax(N[s, .])
	for (q = 1; q <= k; q++) E[., q] = rowmin((rowmax((E[., q], J(m, 1, lo[q]))), J(m, 1, hi[q])))
	return(_dk_spread(E, P))
}
/* the coefficients of each local polynomial: M holds the moments 0 to 2 deg of the kernel, T those with the k variables.
   A power that the neighbours cannot tell from the lower ones (an isolated income) is left out.                     */
real matrix _dk_lpsolve(real matrix M, real matrix T, real scalar deg, real scalar k)
{
	real matrix R, C, ok, z
	real scalar p, q, r, d, n
	real colvector w
	d = deg + 1; n = rows(M)
	/* the system, row p column q, in the columns (p-1)*d + q of C */
	C = J(n, d * d, .); R = T; ok = J(n, d, 1)
	for (p = 1; p <= d; p++) for (q = 1; q <= d; q++) C[., ((p - 1) * d) + q] = M[., p + q - 1]
	for (p = 1; p <= d; p++) {
		ok[., p] = C[., ((p - 1) * d) + p] :> 1e-9 * M[., (2 * p) - 1]
		for (q = p + 1; q <= d; q++) {
			w = editmissing(C[., ((q - 1) * d) + p] :/ C[., ((p - 1) * d) + p], 0) :* ok[., p]
			for (r = p; r <= d; r++) C[., ((q - 1) * d) + r] = C[., ((q - 1) * d) + r] - (w :* C[., ((p - 1) * d) + r])
			R[|1, ((q - 1) * k) + 1 \ ., q * k|] = R[|1, ((q - 1) * k) + 1 \ ., q * k|] - (w :* R[|1, ((p - 1) * k) + 1 \ ., p * k|])
		}
	}
	for (p = d; p >= 1; p--) {
		z = R[|1, ((p - 1) * k) + 1 \ ., p * k|]
		for (q = p + 1; q <= d; q++) z = z - (C[., ((p - 1) * d) + q] :* R[|1, ((q - 1) * k) + 1 \ ., q * k|])
		R[|1, ((p - 1) * k) + 1 \ ., p * k|] = editmissing(z :/ C[., ((p - 1) * d) + p], 0) :* ok[., p]
	}
	return(R)
}
/* mu_NH / mu_NR, as in DAD 4.6: the mean, over the 100 percentiles of X, of the local equally-distributed-equivalent income
   (aversion eps) divided by the local mean. At a percentile q, the local distribution of N has the weights of the kernel
   exp(-((X - q)/h)^2/2); DAD draws 200 net incomes y in it, and uses z = m + (y - m + g*u)/sqrt(1 + g^2/v): m and v are the
   local mean and variance, g = 0.9 min(sqrt(v), interquartile range of N/1.34) n^(-1/5), and u is uniform between 0 and 1.
   Here the mean over y and u is exact: nothing is drawn at random, and the result is the one DAD tends to with many draws.
   lam: a share of the local differences seen as legitimate (the same quotient with these differences only).      */
real scalar _dk_hiloc(real colvector X, real colvector N, real colvector f, real colvector oN, real scalar h, real scalar eps,
	real scalar lam, real scalar m)
{
	real colvector c, p, y
	real scalar n, k, i, l, u, q, S, P, mu, v, g, b, M, iq, a1, a0
	if (eps == 0) return(1)
	n = rows(X)
	if (min(f) <= 0) {                               /* the observations that are not in the replication */
		p = selectindex(f :> 0); c = J(n, 1, 0); c[p] = 1::rows(p)
		y = c[oN]
		return(_dk_hiloc(X[p], N[p], f[p], select(y, y), h, eps, lam, m))
	}
	c = quadrunningsum(f[oN]); S = c[n]
	iq = (N[oN[_dk_hifirst(c, .75 * S)]] - N[oN[_dk_hifirst(c, .25 * S)]]) / 1.34
	c = quadrunningsum(f); a1 = a0 = 0; i = l = 1; u = 0
	for (k = 1; k <= 100; k++) {
		while (i < n) {
			if (c[i] >= (k - 1e-7) * S / 100) break
			i++
		}
		q = X[i]
		if (h > 0) {
			while (X[l] < q - 9.5 * h) l++
			u = max((u, i))
			while (u < n) {
				if (X[u + 1] > q + 9.5 * h) break
				u++
			}
			p = f[|l \ u|] :* exp(-0.5 * (((X[|l \ u|] :- q) / h) :^ 2)); y = N[|l \ u|]
		}
		else {
			p = f :* (X :== q); y = N
		}
		P = quadsum(p)
		if (P <= 0) P = 1
		mu = quadsum(p :* y) / P; v = quadsum(p :* ((y :- mu) :^ 2)) / P
		if (mu <= 0 | v <= 1e-20 * mu * mu) {            /* no local difference */
			a1 = a1 + 1; a0 = a0 + 1
			continue
		}
		g = 0.9 * min((sqrt(v), iq)) * m ^ (-1 / 5)
		b = g / sqrt(1 + (g * g / v)); M = mu + b / 2
		y = (mu :+ (y :- mu) * (b > 0 ? b / g : 1)) / M; b = b / M
		a1 = a1 + _dk_hiede(y, b, p, P, eps)
		a0 = a0 + (lam ? _dk_hiede(1 :+ lam * (y :- 1), lam * b, p, P, eps) : 1)
	}
	return(a1 / a0)
}
/* the first observation where the cumulated weights c reach s */
real scalar _dk_hifirst(real colvector c, real scalar s)
{
	real scalar l, u, i
	l = 1; u = rows(c)
	while (l < u) {
		i = floor((l + u) / 2)
		if (c[i] >= s * (1 - 1e-12)) u = i
		else l = i + 1
	}
	return(l)
}
/* the equally-distributed-equivalent income of y + b*u, with the weights p (sum P) for y, and u uniform between 0 and 1 */
real scalar _dk_hiede(real colvector y, real scalar b, real colvector p, real scalar P, real scalar eps)
{
	real colvector a, z, U
	real scalar s
	if (b < 1e-5) {
		a = y :+ b / 2; a = a :* (a :> 0)
		if (eps == 1) return(exp(quadsum(p :* ln(a)) / P))
		if (eps > 1 & any((a :== 0) :& (p :> 0))) return(0)
		return((quadsum(p :* editmissing(a :^ (1 - eps), 0)) / P) ^ (1 / (1 - eps)))
	}
	a = y :* (y :> 0); z = (y :+ b) :* ((y :+ b) :> 0)
	if (eps == 1) {
		U = ((editmissing(z :* ln(z), 0) - editmissing(a :* ln(a), 0)) / b) :- 1
		return(exp(quadsum(p :* U) / P))
	}
	if (eps >= 2 & any((a :== 0) :& (p :> 0))) return(0)
	if (eps == 2) U = (ln(z) - ln(a)) / b
	else {
		s = 2 - eps
		if (s == 1.5) U = ((z :* sqrt(z)) - (a :* sqrt(a))) / (s * b)       /* the default epsilon, faster */
		else          U = ((z :^ s) - (a :^ s)) / (s * b)
	}
	return((quadsum(p :* editmissing(U, 0)) / P) ^ (1 / (1 - eps)))
}

/* the decomposition: the 4 indices, dI V H R, muF muNR muNH, dC V* H* R*, the bandwidth, and the check H at epsilon 0.
   muF: the mean income that gives the welfare of N with the inequality of X; muNR: the same with N ranked as X;
   muNH: the same again when, at each gross income, everybody receives the income that gives the expected utility */
real rowvector _dk_hiest(real colvector X0, real colvector N0, real colvector f, real colvector oN, real matrix T,
	real matrix I0, real scalar rho, real scalar eps, real scalar h0, real scalar lam, real scalar deg, real scalar m, real scalar chk)
{
	real colvector X, N, E
	real rowvector a, b, c, e
	real scalar S, h, IX, IN, IP, IE, DC, MF, MR, MH
	S = quadsum(f)
	X = X0 / (quadsum(f :* X0) / S)
	N = N0 / (quadsum(f :* N0) / S)
	h = (h0 < . ? h0 : _dk_hiband(X, f, m))
	/* the expected net income, for each gross income */
	if (h > 0) E = _dk_epi(X, N, f, h, deg)
	else E = _dk_spread(editmissing(panelsum(f :* N, T) :/ panelsum(f, T), 0), T)
	E = E :+ ((quadsum(f :* N) - quadsum(f :* E)) / S)          /* the mean of the net incomes is kept, as in DAAP */
	/* with epsilon 0 the welfare is linear in the incomes: H is 0 when the expected incomes are right (Urban 2013) */
	if (chk) chk = _dk_gatk(N, f, (rho > 1 ? rho : 2), 0, T)[1] - _dk_gatk(E, f, (rho > 1 ? rho : 2), 0, T)[1]
	if (lam) E = E + lam * (N - E)
	a = _dk_gatk(X, f, rho, eps, I0)
	b = _dk_gatk(N[oN], f[oN], rho, eps, I0)
	c = _dk_gatk(N, f, rho, eps, T)
	e = _dk_gatk(E, f, rho, eps, T)
	IX = a[1]; IN = b[1]; IP = c[1]; IE = e[1]
	DC = (IX - IN) / (1 - IX) * b[3]
	MF = DC + b[3]
	MR = (1 - IN) / (1 - IP) * b[3]
	MH = MR * _dk_hiloc(X, N, f, oN, h, eps, lam, m)
	return((IX, IN, IP, IE, IX - IN, IX - IE, IP - IE, IN - IP, MF, MR, MH, DC, MF - MH, MR - MH, b[3] - MR, h, (chk == 0 ? . : chk)))
}

/* one draw of the Rao-Wu bootstrap: the multiplier of each PSU */
real colvector _dk_raowu(struct _dk_des scalar D)
{
	real colvector m, d, c
	real matrix P
	real scalar l, n
	m = J(rows(D.pi), 1, 1)
	for (l = 1; l <= rows(D.si); l++) {
		n = D.nh[l]
		if (n == 1) continue
		d = sort(floor(n * runiform(n - 1, 1)) :+ 1, 1)
		P = panelsetup(d, 1)
		c = J(n, 1, 0)
		c[d[P[., 1]]] = P[., 2] - P[., 1] :+ 1
		c = c * (n / (n - 1))
		if (D.fh[l] > 0) c = 1 :+ sqrt(1 - D.fh[l]) * (c :- 1)
		m[|D.si[l, 1] \ D.si[l, 2]|] = c
	}
	return(m)
}

/* gv: groups ("": the whole population only); mat: 17 x (2 x number of columns), estimate and standard error */
void _dk_hidja(string scalar xv, string scalar nv, string scalar hv, string scalar gv, string scalar gmat, real scalar rho,
	real scalar eps, real scalar band, real scalar lam, real scalar deg, real scalar nrep, real scalar dots, string scalar mat)
{
	struct _dk_des scalar D
	real colvector X, N, f, o, g, keep, gr, pid, u
	real matrix Z, est, rep, RES, V, M
	real scalar k, G, b, i
	pointer(real matrix) colvector pX, pN, pf, poN, pT, ps
	X = st_data(., xv); N = st_data(., nv)
	f = (hv != "" ? st_data(., hv) : J(st_nobs(), 1, 1))
	gr = (gv != "" ? st_data(., gv) : J(st_nobs(), 1, 1))
	keep = (X :< .) :& (N :< .) :& (f :< .) :& (gr :< .)
	D = _dk_desget(keep, nrep > 0)
	if (nrep > 0 & rows(D.o) == 0) {            /* a design whose PSUs are not read here */
		st_local("djafail", "1")
		return
	}
	X = X[D.sel]; N = N[D.sel]; f = f[D.sel] :* D.W; gr = gr[D.sel]
	if (nrep > 0) pid = _dk_spread((1::rows(D.pi)), D.pi)[invorder(D.o)]
	g = (gv != "" ? st_matrix(gmat) : J(0, 1, .))
	G = rows(g) + 1
	pX = pN = pf = poN = pT = ps = J(G, 1, NULL)
	RES = J(17, 2 * G, .)
	for (k = 1; k <= G; k++) {
		o = (k == G ? (1::rows(X)) : selectindex(gr :== g[k]))
		o = select(o, f[o] :> 0)
		if (rows(o) < 2) continue
		u = order((X[o], N[o], (1::rows(o))), (1, 2, 3))
		o = o[u]
		pX[k] = &(X[o]); pN[k] = &(N[o]); pf[k] = &(f[o]); ps[k] = &(o :+ 0)
		poN[k] = &(order(N[o], 1))
		pT[k] = &(panelsetup(X[o], 1))
		est = _dk_hiest(*pX[k], *pN[k], *pf[k], *poN[k], *pT[k], J(0, 0, .), rho, eps, band, lam, deg, rows(o), 1)
		RES[., 2 * k - 1] = est'
	}
	if (nrep > 0) {
		rep = J(nrep, 17 * G, .)
		for (b = 1; b <= nrep; b++) {
			M = _dk_raowu(D)[pid]
			for (k = 1; k <= G; k++) {
				if (pX[k] == NULL) continue
				u = M[*ps[k]]
				if (sum(u :> 0) < 2) continue
				rep[|b, 17 * (k - 1) + 1 \ b, 17 * k|] = _dk_hiest(*pX[k], *pN[k], *pf[k] :* u, *poN[k], *pT[k],
					J(0, 0, .), rho, eps, band, lam, deg, quadsum(u), 0)
			}
			if (dots) {
				if (mod(b, 10) == 0) printf("{txt}.")
				if (mod(b, 500) == 0 | b == nrep) printf("{txt} %g\n", b)
				displayflush()
			}
		}
		for (k = 1; k <= G; k++) {
			for (i = 1; i <= 15; i++) {
				V = select(rep[., 17 * (k - 1) + i], rep[., 17 * (k - 1) + i] :< .)
				if (rows(V) > 1) RES[i, 2 * k] = sqrt(quadvariance(V))
			}
		}
	}
	st_matrix(mat, RES)
}
end
mata:
/* ==== the points of the curves of cfgt, clorenz and cpoverty ==========================================
   part = k: k + 1 points from mn to mx; part = 0: all the points of the data between mn and mx.
   The result is a matrix, the points first, then one column by curve: _dk_tovars() makes the variables. */
real colvector _dk_points(real colvector X, real scalar mn, real scalar mx, real scalar part)
{
	real colvector Z
	if (part) return(_dk_dec(mn :+ (0::part) :* ((mx - mn) / part)))
	Z = select(X, (X :> mn) :& (X :< mx))
	return(rows(Z) ? mn \ uniqrows(Z) \ mx : mn \ mx)
}

/* the curves: each variable of ys, or the first variable for each value of the group variable g (the first curve is
   that of all the observations if pop = 1). K: the number of curves; Y, W, R: the data of the curve k, without the missing values */
struct _dk_cv {
	real matrix Y
	real colvector W, R, G, gv
	real scalar pop, K
}

struct _dk_cv scalar _dk_cvget(string rowvector ys, string scalar r, string scalar w, string scalar g, real scalar pop)
{
	struct _dk_cv scalar S
	S.Y = st_data(., ys); S.W = st_data(., w)
	S.R = (r == "" ? J(0, 1, .) : st_data(., r))
	S.pop = (g != "" & pop); S.gv = J(0, 1, .); S.K = cols(ys)
	if (g != "") { S.G = st_data(., g); S.gv = uniqrows(select(S.G, S.G :< .)); S.K = rows(S.gv) + S.pop; }
	return(S)
}

void _dk_cvone(struct _dk_cv scalar S, real scalar k, real colvector Y, real colvector W, real colvector R)
{
	real colvector s
	real scalar c
	c = (rows(S.gv) ? 1 : k)
	s = (S.Y[., c] :< .) :& (S.W :< .)
	if (rows(S.gv) & !(S.pop & k == 1)) s = s :& (S.G :== S.gv[k - S.pop])
	if (rows(S.R)) s = s :& (S.R :< .)
	s = selectindex(s)
	Y = S.Y[s, c]; W = S.W[s]; R = (rows(S.R) ? S.R[s] : Y)
}

/* the FGT index at the lines Z (increasing). al = 0, 1, 2...: one pass over the sorted incomes. With S_a(z) = sum w (z - y)^a
   for y < z, S_a(z + d) = sum over b of C(a, b) d^(a-b) S_b(z), plus the households who become poor: every term is positive.
   Another al: the sum over the poor at each line */
real colvector _dk_fgtz(real colvector Y, real colvector W, real colvector Z, real scalar al, real scalar nor)
{
	real colvector o, y, w, R, S
	real scalar n, m, i, j, a, b, d, g, z0
	o = order(Y, 1); y = Y[o]; w = W[o]
	n = rows(y); m = rows(Z); R = J(m, 1, 0); i = 1
	if (n == 0) return(J(m, 1, .))
	if (al == trunc(al) & al <= 10) {
		S = J(al + 1, 1, 0); z0 = Z[1]
		for (j = 1; j <= m; j++) {
			d = Z[j] - z0
			if (d > 0) {
				for (a = al; a >= 1; a--) {
					for (b = 0; b < a; b++) S[a+1] = S[a+1] + comb(a, b) * d^(a - b) * S[b+1]
				}
			}
			while (i <= n) {
				g = Z[j] - y[i]
				if (g <= 0) break
				for (a = 0; a <= al; a++) S[a+1] = S[a+1] + w[i] * g^a
				i++
			}
			z0 = Z[j]; R[j] = S[al+1]
		}
	}
	else {
		for (j = 1; j <= m; j++) {
			while (i <= n) {
				if (y[i] >= Z[j]) break
				i++
			}
			if (i > 1) R[j] = quadsum(w[|1 \ i-1|] :* (Z[j] :- y[|1 \ i-1|]) :^ al)
		}
	}
	R = R / quadsum(w)
	if (nor & al != 0) {
		for (j = 1; j <= m; j++) if (R[j] != 0) R[j] = R[j] / Z[j]^al
	}
	return(R)
}

void _dk_cvfgt(string rowvector ys, string scalar w, string scalar g, real scalar mn, real scalar mx, real scalar al,
	real scalar nor, real scalar part, | real scalar pop)
{
	external real matrix _dk_C
	struct _dk_cv scalar S
	real colvector Y, W, R, Z
	real scalar k
	if (args() < 9) pop = 0
	S = _dk_cvget(ys, "", w, g, pop)
	Z = _dk_points((part ? J(0, 1, .) : (g == "" ? vec(S.Y) : S.Y[., 1])), mn, mx, part)
	_dk_C = Z, J(rows(Z), S.K, .)
	for (k = 1; k <= S.K; k++) {
		_dk_cvone(S, k, Y, W, R)
		_dk_C[., k+1] = _dk_fgtz(Y, W, Z, al, nor)
	}
}

/* all the points of a curve of percentiles: the cumulated shares of the population, ranked by R, of each curve */
real colvector _dk_shares(struct _dk_cv scalar S)
{
	real colvector Y, W, R, P
	real scalar k
	P = J(0, 1, .)
	for (k = 1; k <= S.K; k++) {
		if (k == 1 | rows(S.gv) | !rows(S.R)) {
			_dk_cvone(S, k, Y, W, R)
			if (rows(R) == 0) continue
			W = runningsum(W[order((R, (1::rows(R))), (1, 2))])
			P = P \ W :/ W[rows(W)]
		}
	}
	return(P)
}

void _dk_cvlor(string rowvector ys, string scalar r, string scalar w, string scalar g, real scalar pop, string scalar type,
	real scalar mn, real scalar mx, real scalar part)
{
	external real matrix _dk_C
	struct _dk_cv scalar S
	real colvector Y, W, R, P
	real scalar k
	S = _dk_cvget(ys, r, w, g, pop)
	P = _dk_points((part ? J(0, 1, .) : _dk_shares(S)), mn, mx, part)
	_dk_C = P, J(rows(P), S.K, .)
	for (k = 1; k <= S.K; k++) {
		_dk_cvone(S, k, Y, W, R)
		if (rows(Y)) _dk_C[., k+1] = _dk_lgrid(Y, R, W, type, P)
	}
}

/* curve pg: max(0, pl - Q(p)), over pl if nor = 1; cpg: the same gaps, cumulated */
void _dk_cvpov(string rowvector ys, string scalar w, string scalar g, real scalar pl, string scalar curve, real scalar nor,
	real scalar mn, real scalar mx, real scalar part, | real scalar pop, real scalar step)
{
	external real matrix _dk_C
	struct _dk_cv scalar S
	real colvector Y, W, R, P, q
	real scalar k
	if (args() < 10) pop = 0
	if (args() < 11) step = 0
	S = _dk_cvget(ys, "", w, g, pop)
	P = _dk_points((part ? J(0, 1, .) : _dk_shares(S)), mn, mx, part)
	_dk_C = P, J(rows(P), S.K, .)
	for (k = 1; k <= S.K; k++) {
		_dk_cvone(S, k, Y, W, R)
		if (rows(Y) == 0) continue
		if (curve == "pg") {
			q = pl :- (step ? _dk_qstep(Y, W, P) : _dk_qgrid(Y, W, P, mn))
			q = (q :> 0) :* q
		}
		else q = _dk_lgrid((Y :< pl) :* (pl :- Y), Y, W, "gen", P)
		_dk_C[., k+1] = (nor ? q :/ pl : q)
	}
}

/* one curve of cpoverty with its confidence interval: mat = (p, ordinate, standard error, lower bound, upper bound) at np shares.
   pg: max(0, pl - Q(p)); its standard error is the one of the quantile Q(p) while Q(p) < pl, 0 above, as in c_quantile.
   cpg: the generalised concentration curve of the gap max(0, pl - Y), ranked by Y; E[gap | Y = Q(p)] = max(0, pl - Q(p)) exactly.
   nor = 1: over pl. The ordinates come from the observations with a weight (the group), the standard errors from the whole design */
void _dk_svpov(string scalar y, string scalar h, string scalar f, real scalar pl, string scalar curve, real scalar nor,
	real scalar mn, real scalar mx, real scalar tt, string scalar mat, real scalar np, | real colvector at, real scalar step)
{
	struct _dk_des scalar D
	real colvector Y, H, W, P, Q, G, L, V, F, s
	real rowvector SE, e, z, u
	real matrix N
	real scalar a, b, B
	if (args() < 12) at = J(0, 1, .)
	if (args() < 13) step = 0
	D = _dk_desget(_dk_known((y, h, f)), 1)
	Y = st_data(D.sel, y); H = st_data(D.sel, h); W = st_data(D.sel, f); s = selectindex(W :> 0)
	P = _dk_grid(mn, mx, np, at)
	Q = (step ? _dk_qstep(Y[s], W[s], P) : _dk_qgrid(Y[s], W[s], P, mn))
	V = pl :- Q; V = (V :> 0) :* V
	if (curve == "pg") {
		L = V
		F = _dk_dens(Y[s], W[s], Q, _dk_silv(Y[s], W[s], .9, -1/5), "den", "no", 1, quadsum(W[s]))
	}
	else {
		G = (Y :< pl) :* (pl :- Y)
		L = _dk_lgrid(G[s], Y[s], W[s], "gen", P)
	}
	SE = J(1, np, .); e = .; z = .; B = _dk_block(rows(Y))
	for (a = 1; a <= np; a = a + B) {
		b = min((np, a + B - 1)); u = P[|a \ b|]'
		if (curve == "pg") {
			N = (J(rows(Y), 1, u) - (J(1, b - a + 1, Y) :<= J(rows(Y), 1, Q[|a \ b|]'))) :/ F[|a \ b|]'
			N = H :* editmissing(N, 0)
		}
		else N = _dk_lnum(G, H, Y, u, Q[|a \ b|]', V[|a \ b|]', "gen")
		_dk_ratio(D, N, H, J(0, 0, .), J(0, 1, .), "one", 1, e, z)
		if (curve == "pg") z = z :* (Q[|a \ b|]' :< pl)
		SE[|a \ b|] = z
	}
	if (nor) { L = L :/ pl; SE = SE :/ pl; }
	_dk_keep(mat, (P, L, SE', L - tt :* SE', L + tt :* SE'))
}

/* the standard errors of the density (den) or of its derivative (dde) at the points of mat, with the bandwidth h0 taken as given (adapt > 0:
   the bandwidth of each household too). mat = (y, estimate, ., ., .) becomes (y, estimate, se, lb, ub). The kernel of each observation, c,
   is the one of _dk_den (adaptive: of _dk_dens); the density is the ratio of the totals sum w H c / (h0 sqrt(2 pi)) and sum w X. H: the size
   of the household in the curve (0 outside its group); X: H, or the size of all the households for a density over the whole population */
void _dk_svden(string scalar y, string scalar h, string scalar x, string scalar f, real scalar h0, string scalar type, string scalar bcor,
	real scalar border, real scalar adapt, real scalar tt, string scalar mat)
{
	struct _dk_des scalar D
	real colvector Y, H, X, W, s, lam, c, u, a, b, K, ll1
	real matrix M, N
	real rowvector cc, e, z
	real scalar j, p, ll, ul, d, q
	D = _dk_desget(_dk_known((y, h, x, f)), 1)
	Y = st_data(D.sel, y); H = st_data(D.sel, h); X = st_data(D.sel, x); W = st_data(D.sel, f)
	s = selectindex(W :> 0)
	ll = min(Y[s]); ul = max(Y[s]); d = (type == "dde")
	lam = J(rows(Y), 1, 1)
	if (adapt > 0 & adapt < .) lam[s] = _dk_lam(Y[s], W[s], h0, adapt)
	M = st_matrix(mat)
	N = J(rows(Y), rows(M), 0)
	for (j = 1; j <= rows(M); j++) {
		p = M[j, 1]
		if (adapt > 0 & adapt < .) {
			/* _dk_dens: sum W/lam^(1+2d) z^d exp(-(z/lam)^2/2), z = (Y - p)/h0, over Y and, reflec, over 2 ll - Y and 2 ul - Y; dde: over h0 */
			q = 1 + 2 * d
			u = (Y :- p) :/ h0
			c = lam :^ (-q) :* exp(-0.5 :* (u :/ lam):^2) :* (d ? u :/ h0 : J(rows(Y), 1, 1))
			if (bcor == "reflec") {
				a = (2 * ll :- Y :- p) :/ h0; b = (2 * ul :- Y :- p) :/ h0
				c = c + lam :^ (-q) :* (exp(-0.5 :* (a :/ lam):^2) :* (d ? a :/ h0 : J(rows(Y), 1, 1)) + exp(-0.5 :* (b :/ lam):^2) :* (d ? b :/ h0 : J(rows(Y), 1, 1)))
			}
		}
		else {
			/* _dk_den, with the weight 1 */
			u = (p :- Y) :/ h0
			K = exp(-0.5 :* u:^2)
			c = (d ? ((Y :- p) :/ h0^2) :* K : K)
			if (bcor == "renor") {
				cc = _dk_renor(p, ll, ul, h0, border)
				if (border <= 1) c = c :* cc[1]
				else if (border == 2) c = (cc[1] :+ u :* cc[2]) :* c
				else c = (cc[1] :+ u :* cc[2] :+ u:^2 :/ 2 :* cc[3]) :* c
				if (p < ll | p > ul) c = J(rows(c), 1, 0)
			}
			else if (bcor == "reflec") {
				a = (p :+ Y :- 2 * ll) :/ h0; b = (p :+ Y :- 2 * ul) :/ h0
				if (d) c = c - (a :/ h0) :* exp(-0.5 :* a:^2) - (b :/ h0) :* exp(-0.5 :* b:^2)
				else c = c + exp(-0.5 :* a:^2) + exp(-0.5 :* b:^2)
			}
		}
		N[., j] = H :* c :/ (h0 * sqrt(2 * pi()))
	}
	e = .; z = .
	_dk_ratio(D, N, X, J(0, 0, .), J(0, 1, .), "one", 1, e, z)
	/* a density cut at 0 (the renormalisation) or 0 outside the data: no variation */
	if (!d) z = z :* (M[., 2]' :> 0)
	M[., 3] = z'; M[., 4] = M[., 2] - tt :* z'; M[., 5] = M[., 2] + tt :* z'
	st_replacematrix(mat, M)
}

/* the points in variables, in an empty data set */
void _dk_tovars(string rowvector v)
{
	external real matrix _dk_C
	st_addobs(rows(_dk_C))
	(void) st_addvar("double", v)
	st_store(., v, _dk_C)
	rmexternal("_dk_C")
}
end
mata:
/* ==== progressivity: the indices of iprog, the curves of cprog and cprogtb =============================
   the Gini index of Y (R = Y) or its concentration index with the ranks of R: the mean of N over the mean of X; N is also the
   linearised form of the numerator. W = size x sampling weight, H = size. ethic(balanced): the same rank for the same value of R */
void _dk_conc(real colvector Y, real colvector H, real colvector W, real colvector R, real colvector N, real colvector X)
{
	real colvector o, y, f, F, G, c, d, s
	real matrix T
	real scalar n, t, mu, xi, j, a, b
	n = rows(Y)
	o = order((R, (1::n)), (1, 2)); y = Y[o]; f = W[o]
	F = runningsum(f); G = runningsum(f :* y); t = F[n]; mu = G[n] / t
	c = mu :+ y :* ((2 :* F - f) :/ t :- 1) - (2 :* G - f :* y) :/ t
	s = J(n, 1, 0)
	if (st_global("DASP_ETHIC") == "balanced") {
		T = panelsetup(R[o], 1)
		for (j = 1; j <= rows(T); j++) {
			a = T[j, 1]; b = T[j, 2]
			if (a == b) continue
			c[|a \ b|] = mu :+ y[|a \ b|] :* ((F[a] - f[a] + F[b]) / t - 1) :- (G[a] - f[a] * y[a] + G[b]) / t
			s[|a \ b|] = J(b - a + 1, 1, 1)
		}
	}
	xi = quadsum(f :* c) / t
	d = c + (y :- mu) + (2 / t) :* ((G[n] :- G + f :* y) - (F[n] :- F + f) :* y) :- xi
	if (any(s)) d = s :* (2 :* c :- xi) + (1 :- s) :* d
	N = J(n, 1, 0); N[o] = d
	N = H :* N; X = 2 :* H :* Y
}

/* iprog: for each row of the table, the index of Z2 minus that of Z1, both with the ranks of r. v1, v2: the variables;
   g: the group variable (one row for each value of gn, then the population); mat = (estimate, standard error) */
void _dk_iprog(string rowvector v1, string rowvector v2, string scalar r, string scalar h, string scalar f, string scalar g,
	real matrix gn, string scalar mat)
{
	struct _dk_des scalar D
	real colvector R, H, W, m, N1, X1, N2, X2, G, n1, x1, s, Y1, Y2
	real matrix Z1, Z2, M
	real rowvector e, se
	real scalar k, K, c
	D = _dk_desget(_dk_known((v1, v2, r, h, f, g)), 1)
	Z1 = st_data(D.sel, v1); Z2 = st_data(D.sel, v2); R = st_data(D.sel, r); H = st_data(D.sel, h); W = st_data(D.sel, f)
	K = (g == "" ? cols(v1) : rows(gn) + 1)
	G = (g == "" ? J(0, 1, .) : st_data(D.sel, g))
	M = J(K, 2, .)
	for (k = 1; k <= K; k++) {
		c = (g == "" ? k : 1)
		m = (g == "" | k == K ? J(rows(R), 1, 1) : G :== (k <= rows(gn) ? gn[k] : .))
		if (g == "") m = J(rows(R), 1, 1)
		s = selectindex(m)
		if (rows(s) == 0) continue
		N1 = J(rows(R), 1, 0); X1 = N1; N2 = N1; X2 = N1; n1 = .; x1 = .
		Y1 = Z1[s, c]; Y2 = Z2[s, c]
		_dk_conc(Y1, H[s], W[s], R[s], n1, x1); N1[s] = n1; X1[s] = x1
		_dk_conc(Y2, H[s], W[s], R[s], n1, x1); N2[s] = n1; X2[s] = x1
		e = .; se = .
		_dk_ratio(D, N1, X1, N2, X2, "dif", 1, e, se)
		M[k, .] = (e, se)
	}
	st_matrix(mat, M)
}

/* a curve of progressivity is a sum of normalised concentration curves, all ranked by R (the gross income).
   One row of M for each of them: its coefficient, then a and b: the curve of the variable a R + Z b' */
real colvector _dk_prsum(real colvector R, real matrix Z, real colvector W, real matrix M, real colvector P)
{
	real colvector L
	real scalar m
	L = J(rows(P), 1, 0)
	for (m = 1; m <= rows(M); m++) L = L + M[m, 1] :* _dk_lgrid(M[m, 2] :* R + Z * M[|m, 3 \ m, cols(M)|]', R, W, "nor", P)
	return(L)
}

/* the points: q = 1: one curve for each variable of zs; q = 2: one curve from the two variables; g: one curve for each group
   (with that of the population if pop = 1) */
void _dk_cvprog(string rowvector zs, real scalar q, real matrix M, string scalar r, string scalar w, string scalar g, real scalar pop,
	real scalar mn, real scalar mx, real scalar part)
{
	external real matrix _dk_C
	real matrix Z
	real colvector R, W, G, gv, P, s, u
	real scalar k, K, pass
	Z = st_data(., zs); R = st_data(., r); W = st_data(., w)
	gv = J(0, 1, .); G = gv
	if (g != "") { G = st_data(., g); gv = uniqrows(select(G, G :< .)); }
	K = (g == "" ? (q == 1 ? cols(Z) : 1) : rows(gv) + pop)
	P = J(0, 1, .)
	for (pass = (part ? 2 : 1); pass <= 2; pass++) {
		if (pass == 2) {
			P = _dk_points(P, mn, mx, part)
			_dk_C = P, J(rows(P), K, .)
		}
		for (k = 1; k <= K; k++) {
			s = (rows(gv) & !(pop & k == 1) ? selectindex(G :== gv[k - pop]) : (1::rows(R)))
			if (rows(s) == 0) continue
			if (pass == 1) {
				if (k > 1 & !rows(gv)) continue
				u = runningsum(W[s][order((R[s], (1::rows(s))), (1, 2))])
				P = P \ u :/ u[rows(u)]
			}
			else _dk_C[., k+1] = _dk_prsum(R[s], (q == 1 ? Z[s, (rows(gv) ? 1 : k)] : Z[s, .]), W[s], M, P)
		}
	}
}

/* one curve with its confidence interval: mat = (p, ordinate, standard error, lower bound, upper bound) at np shares. The quantiles and
   the ordinates come from the observations with a weight (the group), the standard errors from the whole design */
void _dk_svprog(string rowvector zs, real matrix M, string scalar h, string scalar f, string scalar r, real scalar mn, real scalar mx,
	real scalar tt, string scalar mat, real scalar np, | real colvector at)
{
	struct _dk_des scalar D
	real matrix Z, E, N, U, V
	real colvector R, H, W, P, Q, L, s, y, x
	real rowvector SE, c, v, R1
	real scalar a, b, B, m, i, t, j, rc, bw
	string rowvector nm
	string scalar cmd
	if (args() < 11) at = J(0, 1, .)
	D = _dk_desget(_dk_known((zs, h, f, r)), 1)
	P = _dk_grid(mn, mx, np, at)
	Z = st_data(D.sel, zs); R = st_data(D.sel, r); H = st_data(D.sel, h); W = st_data(D.sel, f)
	s = selectindex(W :> 0)
	Q = _dk_qgrid(R[s], W[s], P, mn)
	bw = _dk_band(r, f, rows(s))
	E = J(np, cols(Z), .)
	for (i = 1; i <= cols(Z); i++) E[., i] = _dk_est(R[s], Z[s, i], W[s], Q, bw, "nw", "npr", J(0, 1, .))
	L = _dk_prsum(R[s], Z[s, .], W[s], M, P)
	SE = J(1, np, .)
	B = (D.fast ? _dk_block(rows(R)) : 1)
	if (!D.fast) {
		nm = st_tempname(2 * rows(M))
		(void) st_addvar("double", nm)
	}
	for (a = 1; a <= np; a = a + B) {
		b = min((np, a + B - 1)); U = J(rows(R), b - a + 1, 0); cmd = "svy: ratio"
		for (m = 1; m <= rows(M); m++) {
			c = M[|m, 3 \ m, cols(M)|]
			y = M[m, 2] :* R + Z * c'; v = (M[m, 2] :* Q[|a \ b|] + E[|a, 1 \ b, cols(E)|] * c')'
			N = _dk_lnum(y, H, R, P[|a \ b|]', Q[|a \ b|]', v, "nor"); x = H :* y
			if (D.fast) {
				t = quadsum(D.W :* x); R1 = quadcross(D.W, N) :/ t
				U = U + M[m, 1] :* (D.W :* (N - x * R1)) :/ t
			}
			else {
				st_store(D.sel, nm[2 * m - 1], N); st_store(D.sel, nm[2 * m], x)
				cmd = cmd + " (a" + strofreal(m) + ": " + nm[2 * m - 1] + "/" + nm[2 * m] + ")"
			}
		}
		if (D.fast) SE[|a \ b|] = sqrt(_dk_dvar(D, U))
		else {
			rc = _stata(cmd, 1)
			if (!rc) { V = st_matrix("e(V)"); SE[a] = sqrt(M[., 1]' * V * M[., 1]); }
		}
	}
	if (!D.fast) st_dropvar(nm)
	/* at p = 0 and at p = 1 the curve is 0 whatever the sample */
	for (j = 1; j <= np; j++) {
		if (P[j] == 0 | P[j] == 1) { SE[j] = 0; L[j] = 0; }
	}
	_dk_keep(mat, (P, L, SE', L - tt :* SE', L + tt :* SE'))
}
end
mata:
/* ---------------------------------------------------------------------------------------------------------------------
   Dominance (dompov, domineq): the ranges where the difference between two curves keeps its sign.
   On the segment i, for x after X[i] and up to X[i+1], the difference is A[i] + B[i] h + C[i] h^2, with h = x - X[i]:
   a step for the headcount, a line for the poverty gap and for the Lorenz curves, a parabola for the squared gap.
   So the points where the curves cross are exact: they are the roots of these expressions, not points of a grid. */

/* The ranges between mn and mx: from, to, sign of the difference (1, -1, or 0 where the curves are the same). */
real matrix _dk_domr(real colvector X, real colvector A, real colvector B, real colvector C, real colvector SC, real scalar pw,
	real scalar mn, real scalar mx)
{
	real colvector H, d, q, r1, r2, s, i, h, x, t, e, v, k
	real matrix L, R
	real scalar n, m
	n = rows(X)
	H = (n > 1 ? X[|2 \ n|] - X[|1 \ n-1|] : J(0, 1, .)) \ (mx > X[n] ? mx - X[n] : 0)
	/* the roots inside each segment */
	d = B:^2 - 4 :* A :* C
	q = -(B + (2 :* (B :>= 0) :- 1) :* sqrt(d :* (d :> 0))) :/ 2
	r1 = (C :!= 0) :* editmissing(q :/ C, 0) + (C :== 0) :* editmissing(-A :/ B, 0)
	r2 = (C :!= 0) :* editmissing(A :/ q, 0)
	L = (1::n), J(n, 1, 0)
	s = selectindex((d :>= 0) :& (r1 :> 0) :& (r1 :< H)); if (rows(s)) L = L \ (s, r1[s])
	s = selectindex((d :>= 0) :& (r2 :> 0) :& (r2 :< H)); if (rows(s)) L = L \ (s, r2[s])
	if (rows(L) > n) L = L[order(L, (1, 2)), .]
	i = L[., 1]; h = L[., 2]
	x = X[i] + h
	m = rows(x)
	t = (m > 1 ? x[|2 \ m|] : J(0, 1, .)) \ (mx > x[m] ? mx : x[m])
	/* the sign in the middle of each interval */
	e = h + (t - x) :/ 2
	v = A[i] + e :* (B[i] + e :* C[i])
	s = sign(v) :* (abs(v) :> 1e-12 :* SC[i] :* (pw ? abs(X[i] + e):^pw : 1))
	x = x :* (x :> mn) + mn :* (x :<= mn)
	t = t :* (t :< mx) + mx :* (t :>= mx)
	k = selectindex(t :> x)
	if (rows(k) == 0) return(J(0, 3, .))
	x = x[k]; t = t[k]; s = s[k]
	/* a range where the curves are the same and that has no width, in the precision of the numbers, is only a crossing */
	if (sum(B :!= 0)) {
		k = selectindex((s :!= 0) :| (t - x :> 1e-9 * max(abs((mn, mx)))))
		if (rows(k) == 0) return((mn, mx, 0))
		x = x[k]; t = t[k]; s = s[k]
	}
	m = rows(s)
	k = (m > 1 ? selectindex(1 \ (s[|2 \ m|] :!= s[|1 \ m-1|])) : 1)
	R = x[k], J(rows(k), 1, .), s[k]
	R[., 2] = (rows(k) > 1 ? x[k[|2 \ rows(k)|]] : J(0, 1, .)) \ t[m]
	return(R)
}

/* One distribution: the value, its weight and, for a concentration curve, the ranking variable. */
void _dk_domget(string scalar y, string scalar w, string scalar r, real scalar k)
{
	external real matrix _dk_d1, _dk_d2
	real matrix M
	M = st_data(., (y, w))
	M = M, (r == "" ? M[., 1] : st_data(., r))
	M = select(M, (rowmissing(M) :== 0) :& (M[., 2] :!= 0))
	if (rows(M)) M = M[order((M[., 3], M[., 1], (1::rows(M))), (1, 2, 3)), .]
	if (k == 1) _dk_d1 = M
	else _dk_d2 = M
	st_numscalar("_dk_dn", rows(M))
}

/* Poverty dominance: al = order - 1. The difference is P2 - P1 (not normalised by the line: its sign is the same). */
void _dk_dompov(real scalar al, real scalar mn0, real scalar mx0, string scalar out)
{
	external real matrix _dk_d1, _dk_d2
	real colvector Y, W1, W2, F, S, Q, D, G, u, o, z
	real scalar n, s1, s2, mn, mx
	real matrix R
	n = rows(_dk_d1)
	Y = _dk_d1[., 1] \ _dk_d2[., 1]
	W1 = _dk_d1[., 2] \ J(rows(_dk_d2), 1, 0)
	W2 = J(n, 1, 0) \ _dk_d2[., 2]
	n = rows(Y)
	o = order(Y, 1)
	Y = Y[o]; W1 = W1[o]; W2 = W2[o]
	s1 = quadsum(W1); s2 = quadsum(W2)
	u = (n > 1 ? selectindex((Y[|2 \ n|] :!= Y[|1 \ n-1|]) \ 1) : 1)
	F = quadrunningsum(W1)[u] :/ s1
	D = quadrunningsum(W2)[u] :/ s2
	G = (F :> D) :* F + (F :<= D) :* D
	D = D - F
	if (al >= 1) S = (quadrunningsum(W2 :* Y) :/ s2 - quadrunningsum(W1 :* Y) :/ s1)[u]
	if (al == 2) Q = (quadrunningsum(W2 :* Y :* Y) :/ s2 - quadrunningsum(W1 :* Y :* Y) :/ s1)[u]
	Y = Y[u]
	z = J(rows(Y), 1, 0)
	mn = (mn0 < . ? mn0 : min((0, Y[1])))
	mx = (mx0 < . ? mx0 : Y[rows(Y)])
	if (al == 0) R = _dk_domr(Y, D, z, z, G, 0, mn, mx)
	if (al == 1) R = _dk_domr(Y, Y :* D - S, D, z, G, 1, mn, mx)
	if (al == 2) R = _dk_domr(Y, Y :* (Y :* D - 2 :* S) + Q, 2 :* (Y :* D - S), D, G, 2, mn, mx)
	st_numscalar("_dk_dmn", mn); st_numscalar("_dk_dmx", mx); st_numscalar("_dk_dy1", Y[1])
	_dk_domout(R, out)
}

/* The Lorenz or concentration curve of one distribution: the shares p, the ordinates; the origin is the first point. */
real matrix _dk_domlor(real matrix M, string scalar type)
{
	real colvector P, L
	P = quadrunningsum(M[., 2]); L = quadrunningsum(M[., 2] :* M[., 1])
	if (type == "abs") L = (L - P :* (L[rows(L)] / P[rows(P)])) :/ P[rows(P)]
	else L = L :/ (type == "gen" ? P[rows(P)] : L[rows(L)])
	P = P :/ P[rows(P)]
	return((0 \ P), (0 \ L))
}

/* A curve at the points p (sorted), by linear interpolation between its own points. */
real colvector _dk_domint(real matrix C, real colvector p)
{
	real matrix T
	real colvector i, o
	T = (C[., 1] \ p), (J(rows(C), 1, 0) \ J(rows(p), 1, 1))
	o = order(T, (1, 2))
	i = runningsum(T[o, 2] :== 0)
	i = select(i, T[o, 2])
	i = i - (i :== rows(C))
	return(C[i, 2] + (C[i :+ 1, 2] - C[i, 2]) :* (p - C[i, 1]) :/ (C[i :+ 1, 1] - C[i, 1]))
}

/* Inequality dominance: the difference is curve 2 - curve 1, between p = 0 and p = 1. */
void _dk_domineq(string scalar type, string scalar out)
{
	external real matrix _dk_d1, _dk_d2
	real matrix C1, C2
	real colvector p, D, B, z
	real scalar n
	C1 = _dk_domlor(_dk_d1, type); C2 = _dk_domlor(_dk_d2, type)
	p = uniqrows(C1[., 1] \ C2[., 1])
	D = _dk_domint(C2, p) - _dk_domint(C1, p)
	n = rows(p)
	D[n] = (type == "gen" ? D[n] : 0)
	B = ((D[|2 \ n|] - D[|1 \ n-1|]) :/ (p[|2 \ n|] - p[|1 \ n-1|])) \ 0
	z = J(n, 1, 0)
	_dk_domout(_dk_domr(p, D, B, z, J(n, 1, max(abs(C1[., 2] \ C2[., 2]))), 0, 0, 1), out)
}

/* The table of the ranges (400 rows at most) and the number of intersections. */
void _dk_domout(real matrix R, string scalar out)
{
	real colvector s
	real scalar n
	st_numscalar("_dk_dr", rows(R))
	s = select(R[., 3], R[., 3] :!= 0)
	n = rows(s)
	st_numscalar("_dk_di", (n > 1 ? sum(s[|2 \ n|] :!= s[|1 \ n-1|]) : 0))
	st_matrix(out, rows(R) > 400 ? R[|1, 1 \ 400, 3|] : R)
	rmexternal("_dk_d1"); rmexternal("_dk_d2")
}
end
mata:
/* ==== the distributive tools (chapter 12): means and shares, cdf, quantiles, densities, regressions, surfaces ==========
   the ratios sum(w N)/sum(w X) with the standard errors of svy: ratio, the whole design for each one. v1 and v2: the names of
   the variables, N and X in turn; with v2, the second ratios too and the differences.
   out: one row for each ratio: est, se (one distribution); est1, se1, est2, se2, est2 - est1, se (two) */
void _dk_mratio(string rowvector v1, string rowvector v2, string scalar out)
{
	struct _dk_des scalar D
	real scalar k, K, two
	real rowvector e, s
	real matrix R, N1, X1, N2, X2
	two = (cols(v2) > 0); K = cols(v1) / 2
	D = _dk_desget(_dk_known((v1, v2)), 1)
	R = J(K, (two ? 6 : 2), .); e = .; s = .
	for (k = 1; k <= K; k++) {
		N1 = st_data(D.sel, v1[2 * k - 1]); X1 = st_data(D.sel, v1[2 * k])
		_dk_ratio(D, N1, X1, J(0, 0, .), J(0, 1, .), "one", 1, e, s)
		R[k, 1] = e; R[k, 2] = s
		if (!two) continue
		N2 = st_data(D.sel, v2[2 * k - 1]); X2 = st_data(D.sel, v2[2 * k])
		_dk_ratio(D, N2, X2, J(0, 0, .), J(0, 1, .), "one", 1, e, s)
		R[k, 3] = e; R[k, 4] = s
		_dk_ratio(D, N1, X1, N2, X2, "dif", 1, e, s)
		R[k, 5] = e; R[k, 6] = s
	}
	st_matrix(out, R)
}

/* two samples: M1 = (est1, se1) and M2 = (est2, se2) give (est1, se1, est2, se2, est2 - est1, se), in M1 */
void _dk_difmat(string scalar m1, string scalar m2)
{
	real matrix A, B
	A = st_matrix(m1); B = st_matrix(m2)
	st_matrix(m1, (A, B, B[., 1] - A[., 1], sqrt(A[., 2]:^2 + B[., 2]:^2)))
}
/* M = (est, se) gives (est, se, est - tt se, est + tt se) */
void _dk_addci(string scalar m, real scalar tt)
{
	real matrix A
	A = st_matrix(m)
	st_matrix(m, (A, A[., 1] - tt * A[., 2], A[., 1] + tt * A[., 2]))
}

/* ---- the points of a curve: a grid of part intervals, or the different values of the data between mn and mx (part = 0) */
real colvector _dk_gpts(struct _dk_cv scalar S, real scalar mn, real scalar mx, real scalar part)
{
	return(_dk_points((part ? J(0, 1, .) : (rows(S.gv) ? S.Y[., 1] : vec(S.Y))), mn, mx, part))
}

/* the share of the weight with Y <= z, at each z of Z (increasing) */
real colvector _dk_cdfz(real colvector Y, real colvector W, real colvector Z)
{
	real colvector o, y, c, R
	real scalar i, j, n
	o = order(Y, 1); y = Y[o]; c = runningsum(W[o], 1); n = rows(y); i = 0
	R = J(rows(Z), 1, 0)
	if (n == 0) return(J(rows(Z), 1, .))
	for (j = 1; j <= rows(Z); j++) {
		while (i < n) {
			if (y[i + 1] > Z[j]) break
			i++
		}
		if (i) R[j] = (i == n ? 1 : c[i] / c[n])
	}
	return(R)
}

/* the sums of W z^q exp(-z^2/2), z = (X_j - x)/h, q = 0..D, at the points P (any order), from all the pairs (_dk_lsum) */
real matrix _dk_kmoms(real colvector X, real matrix W, real colvector P, real scalar h, real scalar D)
{
	real colvector A, o, g, pos
	real matrix B, T, Z
	real scalar n
	n = rows(X)
	A = X \ P; B = W \ J(rows(P), cols(W), 0)
	o = order(A, 1); T = panelsetup(A[o], 1)
	Z = _dk_lsum(A[o][T[., 1]], panelsum(B[o, .], T), h, D)
	g = J(rows(A), 1, 0); g[T[., 1]] = J(rows(T), 1, 1)
	pos = J(rows(A), 1, .); pos[o] = runningsum(g)
	return(Z[pos[|n + 1 \ rows(A)|], .])
}

/* E[Y|X], its derivative (dnp) or the conditional standard deviation (ksd) at the points P: up to 201 points, _dk_est; more points, or many observations,
   the same formulas from the sums of _dk_kmoms; a point with almost no observation around it is computed pair by pair.
   pos: the observation left out of its own prediction (vgen with nw), or an empty vector */
/* the sums of all the pairs: 0, pair by pair; 1, the fast way (the same numbers: _dk_lsum, _dk_vmoms); ., the faster of the two */
void _dk_setfast(real scalar f)
{
	external real matrix _dk_fopt
	_dk_fopt = f
}
real scalar _dk_isfast(real scalar np, real scalar n)
{
	external real matrix _dk_fopt
	if (rows(_dk_fopt)) if (_dk_fopt[1] < .) return(_dk_fopt[1])
	return(!(np <= 201 & np * n <= 2e7))
}
/* ==== the adaptive bandwidth (Abramson 1982; Silverman 1986, 5.3) ====
   The household i has its own bandwidth h*lam_i, lam_i = (f(x_i)/G)^(-a): f, a first density with the bandwidth h;
   G, its geometric mean; a, the sensitivity (0: the same bandwidth for all).                                       */
real colvector _dk_lam(real colvector X, real colvector W, real scalar h, real scalar a)
{
	real colvector f, g, s
	g = J(rows(X), 1, 1)
	s = selectindex((W :> 0) :& (W :< .) :& (X :< .))
	if (a == 0 | rows(s) == 0) return(g)
	f = ln(_dk_dens(X[s], W[s], X[s], h, "den", "no", 1, 1))
	g[s] = exp(-a * (f :- quadsum(W[s] :* f) / quadsum(W[s])))
	return(g)
}
/* the sums of W z^q exp(-((X_j - x)/(h lam_j))^2/2), z = (X_j - x)/h, q = 0..D, at the points P: all the pairs.
   Few points: one by one. Many points: in small intervals of x, with the series of Taylor of the exponential
   (Hermite polynomials) up to the precision of the computer.                                                     */
real matrix _dk_vmoms(real colvector X, real matrix W, real colvector P, real scalar h, real colvector lam, real scalar D)
{
	real colvector o, p, b, u, z, e, H0, H1, H2, c, t
	real matrix Z, A, V, T, R
	real scalar n, k, q, i, j, l, r, L, m, mn, C
	k = cols(W); n = rows(P); Z = J(n, k * (D + 1), .); L = 21
	if (!_dk_isfast(n, 1)) {
		for (i = 1; i <= n; i++) {
			if (P[i] >= .) continue
			z = (X :- P[i]) / h; e = exp(-0.5 * (z :/ lam) :^ 2); V = J(rows(X), D + 1, 1)
			for (q = 1; q <= D; q++) V[., q + 1] = V[., q] :* z
			Z[i, .] = rowshape(quadcross(V, e, W), 1)
		}
		return(Z)
	}
	o = order(P, 1); p = P[o]; b = h * lam; mn = min(b)
	n = rows(p) - missing(p); i = 1
	while (i <= n) {
		/* the interval: as wide as the smallest bandwidth that counts here */
		m = mn
		u = selectindex(abs(X :- p[i]) :<= 9.5 * b)
		if (rows(u) * cols(u)) m = min(b[u])
		do {
			C = p[i] + m / 2
			u = selectindex(abs(X :- C) :<= 9.5 * b :+ m / 2)
			r = (rows(u) * cols(u) ? min(b[u]) : m)
			if (r >= m) break
			m = r
		} while (1)
		j = i
		while (j < n) {
			if (p[j + 1] > p[i] + m) break
			j++
		}
		if (!(rows(u) * cols(u))) {
			Z[o[|i \ j|], .] = J(j - i + 1, k * (D + 1), 0)
			i = j + 1
			continue
		}
		z = (X[u] :- C) :/ b[u]; c = m :/ b[u]; V = J(rows(u), D + 1, 1); t = (X[u] :- C) / h
		for (q = 1; q <= D; q++) V[., q + 1] = V[., q] :* t
		/* A_l (q, the columns of W): the coefficient of ((x - C)/m)^l */
		e = exp(-0.5 * z :^ 2); H0 = e; H1 = z :* e
		t = (p[|i \ j|] :- C) / m; T = J(j - i + 1, 1, 1); R = J(j - i + 1, k * (D + 1), 0)
		for (l = 0; l <= L; l++) {
			if (l > 1) {
				H2 = (z :* H1 - (l - 1) * H0); H0 = H1; H1 = H2
			}
			A = cross(V, (l ? H1 : H0) :* c :^ l / factorial(l), W[u, .])
			R = R + T * rowshape(A, 1)
			T = T :* t
		}
		/* from the powers of (X - C)/h to the powers of (X - x)/h */
		t = -(p[|i \ j|] :- C) / h
		for (q = D; q >= 0; q--) {
			A = J(j - i + 1, k, 0)
			for (r = 0; r <= q; r++) A = A + (comb(q, r) * t :^ r) :* R[|1, (q - r) * k + 1 \ ., (q - r + 1) * k|]
			Z[o[|i \ j|], (q * k + 1)..((q + 1) * k)] = A
		}
		i = j + 1
	}
	return(Z)
}
real colvector _dk_npe(real colvector X0, real colvector Y0, real colvector W0, real colvector P, real scalar h,
	string scalar approach, string scalar type, real colvector pos, | real colvector lam0)
{
	real colvector s, X, Y, W, e, r, M0, T0, w, lam
	real matrix Z, M, b
	real scalar j, ad
	ad = (args() > 8 ? rows(lam0) > 0 : 0)
	s = selectindex((W0 :> 0) :& (W0 :< .))
	if (rows(s) == 0 | rows(P) == 0) return(J(rows(P), 1, .))
	if (type == "ksd") {
		lam = (ad ? lam0 : J(0, 1, .))
		e = _dk_npe(X0, Y0, W0, P, h, "nw", "npr", J(0, 1, .), lam)
		return(sqrt(rowmax((_dk_npe(X0, Y0 :^ 2, W0, P, h, "nw", "npr", J(0, 1, .), lam) - e :^ 2, J(rows(P), 1, 0)))))
	}
	X = X0[s]; Y = Y0[s]; W = W0[s]
	if (ad) {
		lam = lam0[s]; W = W :/ lam
	}
	if (!ad & !_dk_isfast(rows(P), rows(X))) return(rows(pos) ? _dk_est(X0, Y0, W0, P, h, approach, type, pos) : _dk_est(X, Y, W, P, h, approach, type, J(0, 1, .)))
	e = J(rows(P), 1, .)
	j = (approach == "nw" ? (type == "dnp") : 4)
	Z = (ad ? _dk_vmoms(X, (W, W :* Y), P, h, lam, j) : _dk_kmoms(X, (W, W :* Y), P, h, j))
	M0 = Z[., 1]; T0 = Z[., 2]
	/* the derivative of the weights: (X - x)/(h lam)^2 */
	if (ad & approach == "nw" & type == "dnp") Z = _dk_vmoms(X, (W, W :* Y) :/ lam :^ 2, P, h, lam, 1)
	if (approach == "nw") {
		if (type == "dnp") e = (Z[., 4] :/ M0 - Z[., 3] :* T0 :/ M0:^2) :/ h
		else {
			if (rows(pos)) {
				w = (ad ? W0[pos] :/ lam0[pos] : W0[pos]); M0 = M0 - w; T0 = T0 - w :* Y0[pos]
			}
			e = T0 :/ M0
		}
	}
	else {
		for (j = 1; j <= rows(P); j++) {
			M = (Z[j, 1], Z[j, 3], Z[j, 5] / 2 \ Z[j, 3], Z[j, 5], Z[j, 7] / 2 \ Z[j, 5] / 2, Z[j, 7] / 2, Z[j, 9] / 4)
			if (hasmissing(M)) continue
			b = invsym(M) * (Z[j, 2] \ Z[j, 4] \ Z[j, 6] / 2)
			e[j] = (type == "dnp" ? b[2] / h : b[1])
		}
	}
	r = selectindex((P :< .) :& ((M0 :< 1e-9 * max(M0)) :| (M0 :>= .)))
	if (rows(r) & ad) {
		/* a household almost alone: its own value is left out before the sums */
		if (rows(pos)) for (j = 1; j <= rows(r); j++) {
			w = W0 :/ lam0; w[pos[r[j]]] = 0; w = editmissing(w, 0)
			Z = _dk_vmoms(X0, (w, w :* editmissing(Y0, 0)), P[r[j]], h, lam0, 0); e[r[j]] = Z[1, 2] / Z[1, 1]
		}
	}
	else if (rows(r)) {
		if (rows(pos)) e[r] = _dk_est(X0, Y0, W0, P[r], h, approach, type, pos[r])
		else e[r] = _dk_est(X, Y, W, P[r], h, approach, type, J(0, 1, .))
	}
	return(e)
}

/* the density (den) or its derivative (dde) at the points P, as _dk_den; more than 201 points, or many observations: the sums of _dk_kmoms */
/* the standard errors of the regression, for the sampling design D (strata, clusters). At the point x, the estimate is a regression (or a mean)
   with the weights a_i = W_i K_i; the household i counts for l_i r_i: l_i, its weight in the estimate, and r_i, its residual. The variance is
   the one of the sum of the l_i r_i: the numbers are those of svy: regress (or svy: mean) with the sampling weight a_i.
   pos: the rows of these households in the design (0: none)                                                                                  */
real colvector _dk_dse(struct _dk_des scalar D, real colvector pos, real colvector X, real colvector Y, real colvector W, real colvector P, real scalar h,
	string scalar approach, real colvector lam, | string scalar type)
{
	real colvector se, a, u, l, s, m, v, dd
	real matrix U, Z, M
	real scalar j, i, n, b, c, t, mm, md, g, dn
	real rowvector V
	string scalar z
	n = rows(D.sel); se = J(rows(P), 1, .); b = max((1, min((rows(P), floor(2e7 / max((n, 1)))))))
	if (!D.fast) z = st_tempname()
	for (j = 1; j <= rows(P); j = j + b) {
		c = min((b, rows(P) - j + 1)); U = J(n, c, 0)
		for (i = 1; i <= c; i++) {
			if (P[j + i - 1] >= .) {
				U[., i] = J(n, 1, .)
				continue
			}
			u = (X :- P[j + i - 1]) / h; v = (rows(lam) ? u :/ lam : u)
			s = selectindex(abs(v) :<= 9.5)
			if (rows(s) * cols(s) == 0) {
				U[., i] = J(n, 1, .)
				continue
			}
			u = u[s]; v = v[s]; a = (rows(lam) ? W[s] :/ lam[s] : W[s]) :* exp(-.5 * v :^ 2)
			dn = (args() > 9 ? type == "dnp" : 0)
			if (approach == "nw") {
				t = quadsum(a)
				if (dn) {
					/* the derivative of the ratio sum a y / sum a, with the slope of the weights d = (X - x)/(h lam^2): its estimate is
					   g = sum a d (y - m) / (h sum a), and the contribution of each observation a ((d - mean of d)(y - m) - h g) / (h sum a) */
					dd = (rows(lam) ? v :/ lam[s] : u); mm = quadsum(a :* Y[s]) / t; md = quadsum(a :* dd) / t
					g = quadsum(a :* dd :* (Y[s] :- mm)) / (h * t)
					l = (a / (h * t)) :* ((dd :- md) :* (Y[s] :- mm) :- h * g)
				}
				else {
					l = a / t; l = l :* (Y[s] :- quadsum(l :* Y[s]))
				}
			}
			else {
				/* the local linear regression: its constant (the estimate), or its slope divided by h (the derivative) */
				Z = (J(rows(s), 1, 1), u, u :^ 2 / 2); M = invsym(quadcross(Z, a, Z)); m = M * quadcross(Z, a, Y[s])
				l = a :* (Z * M[., (dn ? 2 : 1)]) :* (Y[s] - Z * m) :/ (dn ? h : 1)
			}
			m = selectindex(pos[s] :> 0)
			if (rows(m) * cols(m)) U[pos[s[m]], i] = l[m]
		}
		if (D.fast) {
			V = colmissing(U) :> 0; s = selectindex(V)'
			if (rows(s) * cols(s)) U[., s'] = J(n, rows(s), 0)
			V = _dk_dvar(D, U)
			if (rows(s) * cols(s)) V[s'] = J(1, rows(s), .)
			se[|j \ j + c - 1|] = sqrt(V)'
		}
		else for (i = 1; i <= c; i++) {
			/* a design that the fast way does not know (several stages, post-stratification): Stata makes the variance of the total */
			if (missing(U[., i])) continue
			(void) st_addvar("double", z); st_store(D.sel, z, U[., i] :/ D.W)
			if (!_stata("svy: total " + z, 1)) se[j + i - 1] = sqrt(st_matrix("e(V)")[1, 1])
			st_dropvar(z)
		}
	}
	return(se)
}
real colvector _dk_dens(real colvector Y, real colvector W, real colvector P, real scalar h, string scalar type,
	string scalar bcor, real scalar border, real scalar Wt, | real colvector lam)
{
	real matrix Z
	real colvector e
	real rowvector c
	real scalar j, d, ll, ul
	ll = min(Y); ul = max(Y); d = (type == "dde")
	if (args() > 8) if (rows(lam)) {
		/* each household has its bandwidth; reflec: the part that falls outside is folded back */
		if (bcor == "reflec") Z = _dk_vmoms(Y \ 2 * ll :- Y \ 2 * ul :- Y, (W \ W \ W) :/ (lam \ lam \ lam) :^ (1 + 2 * d), P, h, lam \ lam \ lam, d)
		else Z = _dk_vmoms(Y, W :/ lam :^ (1 + 2 * d), P, h, lam, d)
		return((d ? Z[., 2] :/ h : rowmax((Z[., 1], J(rows(P), 1, 0)))) :/ (h * sqrt(2 * pi()) * Wt))
	}
	if (!_dk_isfast(rows(P), rows(Y))) return(_dk_den(Y, W, P, h, type, bcor, border, ll, ul, Wt))
	if (bcor == "reflec") Z = _dk_kmoms(Y \ 2 * ll :- Y \ 2 * ul :- Y, W \ W \ W, P, h, d)
	else Z = _dk_kmoms(Y, W, P, h, d + 2 * (bcor == "renor"))
	e = Z[., d + 1]
	if (bcor == "renor") {
		for (j = 1; j <= rows(P); j++) {
			c = _dk_renor(P[j], ll, ul, h, border)
			e[j] = (P[j] < ll | P[j] > ul ? 0 : c[1] * Z[j, d + 1] - c[2] * Z[j, d + 2] + c[3] / 2 * Z[j, d + 3])
		}
	}
	if (d) e = e :/ h
	else e = rowmax((e, J(rows(P), 1, 0)))
	return(e :/ (h * sqrt(2 * pi()) * Wt))
}

/* the bandwidth of Silverman from the data of a curve (moments of summarize [aw], detail); rate: the exponent of n */
real scalar _dk_silv(real colvector X, real colvector W, real scalar c, real scalar rate)
{
	real scalar a, s, n, sw, m
	string scalar t, w
	real colvector r
	n = rows(X); t = st_tempname(); w = st_tempname()
	(void) st_addvar("double", (t, w))
	r = (1::n)
	st_store(r, (t, w), (X, W))
	stata("qui su " + t + " [aw=" + w + "], detail")
	a = (st_numscalar("r(p75)") - st_numscalar("r(p25)")) / 1.34
	s = st_numscalar("r(sd)")
	st_dropvar((t, w))
	return(c * (a < s ? a : s) * n^rate)
}

real scalar _dk_silvar(string scalar x, string scalar y, string scalar w, real scalar c, real scalar rate)
{
	real colvector r
	r = _dk_rows(x, y, w)
	return(_dk_silv(st_data(r, x), st_data(r, w), c, rate))
}

/* the curves of a variable: cmd = cdf, quantile (type lev, nor, abs), density (type den, dde). H: the widths of window used.
   popb = 2: the density of a group over the whole population */
void _dk_cvtool(string scalar cmd, string rowvector ys, string scalar w, string scalar g, string scalar type, real scalar mn, real scalar mx,
	real scalar part, real scalar band, string scalar bcor, real scalar border, real scalar popb, string scalar hs, | real scalar adapt,
	real scalar pop, real colvector at, real scalar step)
{
	external real matrix _dk_C
	struct _dk_cv scalar S
	real colvector Y, W, R, P
	real scalar k, m
	real rowvector H
	if (args() < 15) pop = 0
	if (args() < 17) step = 0
	S = _dk_cvget(ys, "", w, g, pop)
	P = (cmd == "quantile" ? _dk_points((part ? J(0, 1, .) : _dk_shares(S)), mn, mx, part) : _dk_gpts(S, mn, mx, part))
	if (args() > 15) {
		if (rows(at)) P = at
	}
	_dk_C = P, J(rows(P), S.K, .); H = J(1, S.K, band)
	for (k = 1; k <= S.K; k++) {
		_dk_cvone(S, k, Y, W, R)
		if (rows(Y) == 0) continue
		if (cmd == "cdf") _dk_C[., k + 1] = _dk_cdfz(Y, W, P)
		else if (cmd == "quantile") {
			m = quadsum(W :* Y) / quadsum(W)
			R = (step ? _dk_qstep(Y, W, P) : _dk_qgrid(Y, W, P, mn))
			_dk_C[., k + 1] = (type == "nor" ? R :/ m : (type == "abs" ? R :- m : R))
		}
		else {
			if (band == 0) H[k] = _dk_silv(Y, W, .9, -1/5)
			_dk_C[., k + 1] = _dk_dens(Y, W, P, H[k], type, bcor, border, (popb == 2 & rows(S.gv) ? quadsum(select(S.W, S.W :< .)) : quadsum(W)),
				(args() > 13 & adapt > 0 & adapt < . ? _dk_lam(Y, W, H[k], adapt) : J(0, 1, .)))
		}
	}
	st_matrix(hs, H)
}

/* the curves of cnpe: each y, or the first y for each group (the first curve: the population if pop = 1). bandg = 1: the window of each group from
   its own observations; 0: one window, from all the observations. With one point (part = -1), x = mn. ci = 1: the standard errors too, in _dk_E */
/* 1: a simple design, without strata, clusters or finite populations */
real scalar _dk_srs(struct _dk_des scalar D)
{
	if (!D.fast) return(0)
	return(rows(D.pi) == rows(D.sel) & rows(D.si) == 1 & !any(D.fh))
}
/* the rows of the observations of the curve k: those of _dk_cvone */
real colvector _dk_cvrows(struct _dk_cv scalar S, real scalar k)
{
	real colvector s
	s = (S.Y[., (rows(S.gv) ? 1 : k)] :< .) :& (S.W :< .)
	if (rows(S.gv) & !(S.pop & k == 1)) s = s :& (S.G :== S.gv[k - S.pop])
	if (rows(S.R)) s = s :& (S.R :< .)
	return(selectindex(s))
}
void _dk_cvnpe(string rowvector ys, string scalar x, string scalar w, string scalar g, real scalar pop, string scalar rtype, string scalar approach,
	string scalar type, real scalar mn, real scalar mx, real scalar part, real scalar band, real scalar bandg, real scalar ci, string scalar hs, | real scalar adapt,
	real colvector at)
{
	external real matrix _dk_C, _dk_E
	struct _dk_cv scalar S
	struct _dk_des scalar D
	real colvector Y, W, R, P, Q, s, r0, lam, pos
	real scalar k, h, c, r
	real rowvector H
	S = _dk_cvget(ys, x, w, g, pop)
	s = selectindex(rowmissing((S.W, S.R)) :== 0)
	c = (type == "dnp" ? 1.00927 : .9); r = (type == "dnp" ? -1/7 : -1/5)
	h = (band ? band : _dk_silv(S.R[s], S.W[s], c, r))
	if (part < 0) P = mn
	else if (rtype == "prc") P = _dk_points((part ? J(0, 1, .) : _dk_xshares(S)), mn, mx, part)
	else P = _dk_points((part ? J(0, 1, .) : S.R), mn, mx, part)
	if (args() > 16) {
		if (rows(at)) P = at
	}
	_dk_C = P, J(rows(P), S.K, .); H = J(1, S.K, h)
	if (ci) {
		_dk_E = J(rows(P), S.K, .)
		/* the design: all the observations, also for the curve of one group */
		D = _dk_desget(J(st_nobs(), 1, 1), 1); pos = J(st_nobs(), 1, 0)
		if (rows(D.sel)) pos[D.sel] = (1::rows(D.sel))
	}
	for (k = 1; k <= S.K; k++) {
		_dk_cvone(S, k, Y, W, R)
		if (rows(Y) == 0) continue
		if (bandg & rows(S.gv) & !(S.pop & k == 1)) H[k] = _dk_silv(R, W, c, r)
		if (rtype != "prc") Q = P
		else if (part < 0) {
			Q = J(rows(P), 1, .)
			for (r0 = 1; r0 <= rows(P); r0++) Q[r0] = _dk_qpoint(R, W, P[r0])
		}
		else Q = _dk_qgrid(R, W, P, mn)
		lam = (args() > 15 & adapt > 0 & adapt < . ? _dk_lam(R, W, H[k], adapt) : J(0, 1, .))
		_dk_C[., k + 1] = _dk_npe(R, Y, W, Q, H[k], approach, type, J(0, 1, .), lam)
		if (ci) _dk_E[., k] = (approach == "nw" & !rows(lam) & _dk_srs(D) & type == "npr" ? _dk_se(R, Y, W, Q, H[k]) : _dk_dse(D, pos[_dk_cvrows(S, k)], R, Y, W, Q, H[k], approach, lam, type))
		// no data, no estimate: the curve of a group stops at its lowest and at its highest x
		if (rtype != "prc") {
			r0 = selectindex(Q :< min(R) :| Q :> max(R))
			if (rows(r0)*cols(r0)) {
				_dk_C[r0, k + 1] = J(rows(r0), 1, .)
				if (ci) _dk_E[r0, k] = J(rows(r0), 1, .)
			}
		}
	}
	st_matrix(hs, H)
}
real colvector _dk_xshares(struct _dk_cv scalar S)
{
	real colvector Y, W, R, P
	real scalar k
	P = J(0, 1, .)
	for (k = 1; k <= S.K; k++) {
		_dk_cvone(S, k, Y, W, R)
		W = runningsum(W[order((R, (1::rows(R))), (1, 2))])
		P = P \ W :/ W[rows(W)]
	}
	return(P)
}

/* the value predicted at the x of each observation, in the new variable nv; nw: without the observation itself */
void _dk_npgen(string scalar y, string scalar x, string scalar w, real scalar h, string scalar approach, string scalar type, string scalar nv, | real scalar adapt)
{
	real colvector r, X, Y, W, P, e, lam
	r = _dk_rows(x, y, w)
	X = st_data(r, x); Y = st_data(r, y); W = st_data(r, w); P = st_data(., x); e = J(rows(P), 1, .)
	lam = (args() > 7 & adapt > 0 & adapt < . ? _dk_lam(X, W, h, adapt) : J(0, 1, .))
	if (approach == "nw" & type == "npr") e[r] = _dk_npe(X, Y, W, X, h, approach, type, (1::rows(r)), lam)
	else e = _dk_npe(X, Y, W, P, h, approach, type, J(0, 1, .), lam)
	st_store(., nv, e)
}

/* the cdf and the quantile curves with their standard errors for the sampling design: mat = (x, est, se, lower, upper) at np points.
   cdf: H (Y <= z) over H. quantile: Q(p), with the scores (p - (Y <= q)) H / f(q), f the density of the group at q;
   nor: Q(p)/mean, abs: Q(p) - mean, the mean being estimated too */
void _dk_svtool(string scalar cmd, string scalar y, string scalar h, string scalar f, string scalar type, real scalar mn, real scalar mx,
	real scalar tt, string scalar mat, real scalar np, | real colvector at, real scalar step)
{
	struct _dk_des scalar D
	real colvector Y, H, W, P, Q, F, s, L
	real rowvector SE, e, z, u
	real matrix N
	real scalar a, b, B, m
	D = _dk_desget(_dk_known((y, h, f)), 1)
	Y = st_data(D.sel, y); H = st_data(D.sel, h); W = st_data(D.sel, f); s = selectindex(W :> 0)
	if (args() < 11) at = J(0, 1, .)
	if (args() < 12) step = 0
	P = _dk_grid(mn, mx, np, at)
	SE = J(1, np, .); e = .; z = .; B = _dk_block(rows(Y))
	if (cmd == "cdf") L = _dk_cdfz(Y[s], W[s], P)
	else {
		Q = (step ? _dk_qstep(Y[s], W[s], P) : _dk_qgrid(Y[s], W[s], P, mn)); m = quadsum(W[s] :* Y[s]) / quadsum(W[s])
		F = _dk_dens(Y[s], W[s], Q, _dk_silv(Y[s], W[s], .9, -1/5), "den", "no", 1, quadsum(W[s]))
		L = (type == "nor" ? Q :/ m : (type == "abs" ? Q :- m : Q))
	}
	for (a = 1; a <= np; a = a + B) {
		b = min((np, a + B - 1)); u = P[|a \ b|]'
		if (cmd == "cdf") N = H :* (J(1, b - a + 1, Y) :<= J(rows(Y), 1, u))
		else {
			N = (J(rows(Y), 1, u) - (J(1, b - a + 1, Y) :<= J(rows(Y), 1, Q[|a \ b|]'))) :/ F[|a \ b|]'
			if (type == "nor") N = N :/ m - (Y :- m) * (Q[|a \ b|]' :/ m^2)
			if (type == "abs") N = N :- (Y :- m)
			N = H :* editmissing(N, 0)
		}
		_dk_ratio(D, N, H, J(0, 0, .), J(0, 1, .), "one", 1, e, z)
		SE[|a \ b|] = z
	}
	_dk_keep(mat, (P, L, SE', L - tt :* SE', L + tt :* SE'))
}

/* the shares of the quantile groups: y, its total by group of r (the variable that ranks); the groups: the households whose cumulated weight is in
   ((k-1)/K, k/K]. out: for each group the share and its standard error; cum: the groups 1 to k. gr: the variable that receives the group */
void _dk_quinsh(string scalar y, string scalar r, string scalar h, string scalar f, real scalar K, real scalar cum, string scalar out, string scalar gr)
{
	struct _dk_des scalar D
	real colvector Y, R, H, W, o, c, G, s, L
	real rowvector P, Q, V, e, z
	real matrix N
	real scalar n, k
	D = _dk_desget(_dk_known((y, r, h, f)), 1)
	Y = st_data(D.sel, y); R = st_data(D.sel, r); H = st_data(D.sel, h); W = st_data(D.sel, f)
	n = rows(Y); o = order((R, (1::n)), (1, 2))
	c = runningsum(W[o]); c = c :/ c[n]
	G = J(n, 1, 1); s = J(n, 1, 1)
	for (k = 2; k <= K; k++) s = s + (c :> (k - 1) / K + 1e-12)
	s[n] = K; G[o] = s
	if (gr != "") st_store(D.sel, gr, G)
	L = J(K, 1, .)
	for (k = 1; k <= K; k++) L[k] = quadsum(W :* Y :* (cum ? G :<= k : G :== k)) / quadsum(W :* Y)
	P = (0..K) :/ K; s = selectindex(W :> 0)
	Q = _dk_qgrid(R[s], W[s], P', 0)'
	if (y == r) V = Q
	else V = _dk_est(R[s], Y[s], W[s], Q', _dk_silv(R[s], W[s], .9, -1/5), "nw", "npr", J(0, 1, .))'
	N = _dk_lnum(Y, H, R, P, Q, V, "nor")
	N[., 1] = J(n, 1, 0); N[., K + 1] = H :* Y
	N = (cum ? N[|1, 2 \ ., .|] : N[|1, 2 \ ., .|] - N[|1, 1 \ ., K|])
	e = .; z = .
	_dk_ratio(D, N, H :* Y, J(0, 0, .), J(0, 1, .), "one", 1, e, z)
	if (cum) z[K] = 0
	st_matrix(out, (L, z'))
}

/* the joint density (band h1, h2) or the joint distribution of two variables on a grid: the variables v3 = (x, y, z), one row for each point,
   the first coordinate outside. f(x, y) = sum w K1 K2 / (2 pi h1 h2 sum w): one product of matrices */
void _dk_joint(string scalar v1, string scalar v2, string scalar w, string scalar what, real scalar h1, real scalar h2, real scalar mn1, real scalar mx1,
	real scalar p1, real scalar mn2, real scalar mx2, real scalar p2)
{
	external real matrix _dk_C
	real colvector r, X, Y, W
	real rowvector a, b
	real matrix A, B, F
	real scalar i, j, n, S, step
	r = _dk_rows(v1, v2, w); W = st_data(r, w); r = select(r, W :> 0)
	X = st_data(r, v1); Y = st_data(r, v2); W = st_data(r, w); n = rows(r); S = quadsum(W)
	a = _dk_dec(mn1 :+ (0..p1) :* ((mx1 - mn1) / p1)); b = _dk_dec(mn2 :+ (0..p2) :* ((mx2 - mn2) / p2))
	F = J(p1 + 1, p2 + 1, 0); step = max((1000, floor(8e6 / (p1 + p2 + 2))))
	for (i = 1; i <= n; i = j + 1) {
		j = min((n, i + step - 1))
		A = J(1, p1 + 1, X[|i \ j|]); B = J(1, p2 + 1, Y[|i \ j|])
		if (what == "den") {
			A = exp(-0.5 :* ((A :- a) :/ h1):^2); B = exp(-0.5 :* ((B :- b) :/ h2):^2)
		}
		else {
			A = (A :<= a); B = (B :<= b)
		}
		F = F + cross(A, W[|i \ j|], B)
	}
	F = F :/ S
	if (what == "den") F = F :/ (h1 * h2 * 2 * pi())
	if (what == "ind") F = _dk_cdfz(X, W, a') * _dk_cdfz(Y, W, b')'
	_dk_C = (a' # J(p2 + 1, 1, 1)), (J(p1 + 1, 1, 1) # b'), vec(F')
}
/* the points of the households of the curves 1..K (not the population): at most N of them, chosen at random, with x between mn and mx;
   the variables g (the curve), x, y are stored in the new observations 1..n; returned: n, the number of households, the cut of y (or .) */
void _dk_scat(string rowvector ys, string scalar x, string scalar w, string scalar g, real scalar pop, string scalar rtype, real scalar mn, real scalar mx,
	real scalar N, real scalar all, string scalar out)
{
	external real matrix _dk_S
	struct _dk_cv scalar S
	real colvector Y, W, R, o, u, v
	real matrix T
	real scalar k, n, c, d, q
	string scalar st
	S = _dk_cvget(ys, x, w, g, pop); T = J(0, 3, .)
	for (k = 1; k <= S.K; k++) {
		if (pop & k == 1) continue
		_dk_cvone(S, k, Y, W, R)
		if (rows(Y) == 0) continue
		if (rtype == "prc") {
			o = order((R, (1::rows(R))), (1, 2)); u = runningsum(W[o]); u = u / u[rows(u)]; R[o] = u
		}
		T = T \ (J(rows(Y), 1, k), R, Y)
	}
	T = select(T, (T[., 2] :>= mn) :& (T[., 2] :<= mx) :& (T[., 3] :< .))
	n = rows(T); c = .; d = 0
	if (n & !all) {
		/* some very high values would crush the curves: the highest 1% is then left out */
		u = sort(T[., 3], 1); q = u[ceil(.99 * n)]
		if (u[n] > q + (q - u[ceil(.01 * n)])) {
			c = q; T = select(T, T[., 3] :<= q)
		}
	}
	st = rseed(); rseed(20261)
	if (rows(T) > N) T = T[order(runiform(rows(T), 1), 1)[|1 \ N|], .]
	if (rows(T)) {
		/* few different values (a number of persons): a small move at random, so that the points do not hide each other */
		u = uniqrows(T[., 3]); v = T[., 3]
		if (rows(u) > 1 & rows(u) <= 40 & rows(T) > 5 * rows(u)) {
			d = min(u[|2 \ rows(u)|] - u[|1 \ rows(u) - 1|])
			if (u[rows(u)] - u[1] > 60 * d) d = 0
			T[., 3] = v + (runiform(rows(T), 1) :- .5) * .7 * d
		}
	}
	rseed(st)
	_dk_S = T
	st_numscalar(out + "_n", rows(T)); st_numscalar(out + "_N", n); st_numscalar(out + "_c", c); st_numscalar(out + "_d", d)
}
/* these points, in new observations after those of the curves */
void _dk_tovars2(string rowvector v)
{
	external real matrix _dk_S
	real scalar n
	n = st_nobs(); (void) st_addvar("double", v)
	if (rows(_dk_S)) {
		st_addobs(rows(_dk_S)); st_store((n + 1::n + rows(_dk_S)), v, _dk_S)
	}
	rmexternal("_dk_S")
}
end
/* ==== the pro-poor curves (DASP 3.10, chapter 13): cpropoorp, cpropoord, gicur ====
   The two distributions are in one sample (the same file: one design, the covariances are kept) or in two files (two
   independent samples: the variances are added). With two files, stage 1 runs on the first file and keeps what the second
   one needs (st_matrix), stage 2 runs on the second file and gives the curve.                                            */
mata:
/* the covariance matrix of the totals of the columns of A (one row for each observation D.sel), for the design D */
real matrix _dk_dcov(struct _dk_des scalar D, real matrix A)
{
	real matrix T, M, V
	real colvector c
	real scalar L, L1
	string rowvector v
	if (!D.fast) {
		/* a design that the fast way does not know: Stata makes the covariance of the totals */
		v = st_tempname(cols(A)); (void) st_addvar("double", v)
		st_store(D.sel, v, editmissing(A :/ D.W, 0))
		V = J(cols(A), cols(A), .)
		if (!_stata("svy: total " + invtokens(v), 1)) V = st_matrix("e(V)")
		st_dropvar(v)
		return(V)
	}
	T = panelsum(A[D.o, .], D.pi)
	M = panelsum(T, D.si) :/ D.nh
	T = T - M[D.hid, .]
	c = editmissing((1 :- D.fh) :* D.nh :/ (D.nh :- 1), 0)
	V = quadcross(T, c[D.hid], T)
	L = rows(D.nh); L1 = sum(D.nh :== 1)
	if (L1) {
		if (D.sg == "certainty") return(V)
		if (D.sg == "scaled" & L > L1) return(V :* (L / (L - L1)))
		return(J(cols(A), cols(A), .))
	}
	return(V)
}

/* the bandwidth of the density of v with the weights f: 0.9 min(sd, iqr/1.34) N^(-1/5), N the observations with a weight above 0 */
real scalar _dk_pph(real colvector v, real colvector f, real colvector sel)
{
	string rowvector t
	real scalar h
	t = st_tempname(2); (void) st_addvar("double", t)
	st_store(sel, t, (v, f))
	stata("quietly summarize " + t[1] + " [aw = " + t[2] + "], detail")
	h = .9 * min((st_numscalar("r(sd)"), (st_numscalar("r(p75)") - st_numscalar("r(p25)")) / 1.34)) * sum(f :> 0 :& f :< .)^(-1/5)
	st_dropvar(t)
	return(h)
}
/* the density of v at the points X: Gaussian kernel, weights f */
real colvector _dk_ppden(real colvector v, real colvector f, real colvector X, real scalar h)
{
	real colvector s
	s = selectindex((f :< .) :& (v :< .))
	return(_dk_kmoms(v[s], f[s], X, h, 0)[., 1] :/ (h * sqrt(2 * pi()) * quadsum(f[s])))
}

/* ---- the primal curves: D(z) = P2(z2) - P1(z), z2 = z + cons (app abs: FGT not normalised), or z (mu2/mu1) (app rel: FGT normalised;
   the means are estimated, their variance enters the standard error: the derivatives of P2 with respect to mu1 and mu2)
   stage 0: one sample (y1 and y2); stage 1: the first file; stage 2: the second file, with the matrix s1 of stage 1           */
void _dk_ppprim(real scalar stage, string scalar y1, string scalar h1, string scalar y2, string scalar h2, string scalar f2, real rowvector Z,
	real scalar al, string scalar app, real scalar cons, real scalar crit, string scalar s1, string scalar mat)
{
	struct _dk_des scalar D
	real colvector Y1, H1, Y2, H2, F2, Ua, Ub, U1, dg, se, P1, P2, va, vb, cm, vm, s
	real rowvector Z2, pa, pb, gm
	real matrix N, V, S, U
	real scalar nor, rel, mua, mub, a, b, B, j, h
	rel = (app == "rel"); nor = (rel & al > 0)
	D = _dk_desget(_dk_known((y1, h1, y2, h2, f2)), 1)
	Z2 = Z; pa = J(1, cols(Z), 0); pb = pa
	if (stage <= 1) {
		Y1 = st_data(D.sel, y1); H1 = st_data(D.sel, h1)
		mua = quadsum(D.W :* H1 :* Y1) / quadsum(D.W :* H1)
		Ua = D.W :* H1 :* (Y1 :- mua) / quadsum(D.W :* H1)
	}
	if (stage != 1) {
		Y2 = st_data(D.sel, y2); H2 = st_data(D.sel, h2); F2 = st_data(D.sel, f2)
		mub = quadsum(D.W :* H2 :* Y2) / quadsum(D.W :* H2)
		Ub = D.W :* H2 :* (Y2 :- mub) / quadsum(D.W :* H2)
		if (stage == 2) {
			S = _dk_kept(s1); mua = S[1, 5]
		}
		if (rel) {
			Z2 = Z :* (mub / mua)
			if (al == 0) {
				/* the headcount: its derivative is the density at the line */
				h = _dk_pph(Y2, F2, D.sel)
				dg = _dk_ppden(Y2, F2, Z2', h)'
				pa = -Z :* (mub / mua^2) :* dg; pb = Z :/ mua :* dg
			}
			else {
				for (j = 1; j <= cols(Z); j++) {
					if (Z[j] == 0) continue
					gm = mua / (mub * Z[j])
					a = quadsum(F2 :* editmissing((1 :- Y2 :* gm) :^ (al - 1) :* Y2 :* (1 :> Y2 :* gm), 0)) / quadsum(F2)
					pa[j] = -al / (Z[j] * mub) * a; pb[j] = al * mua / (Z[j] * mub^2) * a
				}
			}
		}
		else Z2 = Z :+ cons
	}
	P1 = P2 = se = J(cols(Z), 1, .); va = vb = cm = vm = P1
	B = _dk_block(rows(D.sel))
	for (a = 1; a <= cols(Z); a = a + B) {
		b = min((cols(Z), a + B - 1))
		U = J(rows(D.sel), b - a + 1, 0)
		if (stage <= 1) {
			N = _dk_fgap(Y1, H1, Z[|a \ b|], al, nor)
			P1[|a \ b|] = (quadcross(D.W, N) :/ quadsum(D.W :* H1))'
			U1 = D.W :* (N - H1 * P1[|a \ b|]') / quadsum(D.W :* H1)
			if (stage == 1) {
				/* the variance of P1, its covariance with mu1, the variance of mu1 */
				for (j = a; j <= b; j++) {
					V = _dk_dcov(D, (U1[., j - a + 1], Ua))
					va[j] = V[1, 1]; cm[j] = V[1, 2]; vm[j] = V[2, 2]
				}
				continue
			}
			U = -U1
		}
		N = _dk_fgap(Y2, H2, Z2[|a \ b|], al, nor)
		P2[|a \ b|] = (quadcross(D.W, N) :/ quadsum(D.W :* H2))'
		U = U + D.W :* (N - H2 * P2[|a \ b|]') / quadsum(D.W :* H2) + Ub * pb[|a \ b|]
		if (stage == 0) U = U + Ua * pa[|a \ b|]
		for (j = a; j <= b; j++) {
			V = _dk_dcov(D, U[., j - a + 1])
			se[j] = V[1, 1]
		}
	}
	if (stage == 1) {
		_dk_keep(mat, (P1, va, cm, vm, J(cols(Z), 1, mua)))
		return
	}
	if (stage == 2) {
		P1 = S[., 1]
		se = se + S[., 2] - 2 :* pa' :* S[., 3] + (pa' :^ 2) :* S[., 4]
	}
	se = sqrt(se); s = P2 - P1
	_dk_keep(mat, (Z', s, se, s - crit :* se, s + crit :* se))
}

/* ---- the dual curves: at each percentile p, the quantile Q(p) (order 1) or the generalised Lorenz ordinate GL(p) (order 2)
   of the two distributions; crv 1: est2 - est1; crv 2: est2/est1 - 1 (crv 2 of order 1: the growth incidence curve); crv 3:
   est2/est1 - mu2/mu1. Q(p): the value of the first observation, in the order of the rank, whose cumulative share is p or more;
   GL(p): the cumulative sum of the values up to this observation. The standard errors: the totals of hs y, hs and of b
   (the influence of Q: hs (Q - (1(Q > y) - p)/f(Q)), with the density f; of GL: hs (Q p + (y - Q) 1(Q > y))), and the
   gradients of each curve.
   nona: "" (each distribution ranked by itself), "initial" or "final" (both ranked by the first or the second variable;
   with smooth, the other variable is replaced by its expected value, a local regression of degree 2)                      */
void _dk_ppd1(real colvector v, real colvector r, real colvector H, real colvector F, real colvector W, real colvector P, real scalar order,
	real colvector sel, real colvector Q, real colvector E, real matrix A, real scalar es, real scalar em)
{
	real colvector o, pc, gl, f, vs
	real scalar n, i, j, h, t
	n = rows(v)
	o = order((r, (1::n)), (1, 2))
	vs = v[o]; pc = runningsum(F[o]); t = pc[n]; gl = runningsum(F[o] :* vs) / t; pc = pc / t
	Q = E = J(rows(P), 1, .); i = 1
	for (j = 1; j <= rows(P); j++) {
		while (i < n) {
			if (P[j] <= pc[i]) break
			i++
		}
		Q[j] = vs[i]; E[j] = (order == 1 ? vs[i] : gl[i])
	}
	es = quadsum(W :* H); em = quadsum(W :* H :* v)
	h = _dk_pph(v, F, sel)
	f = (order == 1 ? _dk_ppden(v, F, Q, h) : J(rows(P), 1, .))
	/* the columns: W hs y, W hs, then one column of W b for each point */
	A = W :* H :* v, W :* H, J(n, rows(P), .)
	for (j = 1; j <= rows(P); j++) {
		if (order == 1) A[., j + 2] = W :* H :* (Q[j] :- ((Q[j] :> v) :- P[j]) :/ f[j])
		else A[., j + 2] = W :* H :* (Q[j] * P[j] :+ (v :- Q[j]) :* (Q[j] :> v))
	}
}
real rowvector _dk_ppgr(real scalar crv, real scalar e1, real scalar e2, real scalar es1, real scalar es2, real scalar em1, real scalar em2)
{
	real scalar eb1, eb2
	eb1 = e1 * es1; eb2 = e2 * es2
	if (crv == 1) return((0, eb1 / es1^2, -1 / es1, 0, -eb2 / es2^2, 1 / es2))
	if (crv == 2) return((0, eb2 / (eb1 * es2), -eb2 * es1 / (es2 * eb1^2), 0, -(eb2 * es1) / (eb1 * es2^2), es1 / (es2 * eb1)))
	return((em2 * es1 / (es2 * em1^2), eb2 / (eb1 * es2) - em2 / (em1 * es2), -eb2 * es1 / (es2 * eb1^2),
		-es1 / (es2 * em1), -(eb2 * es1) / (eb1 * es2^2) + (em2 * es1) / (em1 * es2^2), es1 / (es2 * eb1)))
}
/* the standard errors of the non-anonymous curves (nona): x ranks the two distributions (R: 1 for nona(initial), 2 for nona(final));
   the other distribution has the values yo, or their expected value given x (smooth: a local regression of degree 2, weights FS,
   bandwidth hs). Each estimate is written as a sum over the households, the bandwidth taken as known: the quantile of x; at order 1,
   the local regression at this quantile, as cnpe, and its slope; at order 2, the sum of yo below the quantile and the expected value
   at the quantile; the means. The gradient of the curve times these sums gives its variance, for the sampling design D. Order 1
   without smooth: the value of one household, without a standard error.                                                           */
real colvector _dk_ppnse(struct _dk_des scalar D, real colvector P, real scalar order, real scalar crv, real scalar R, real scalar smooth,
	real scalar hs, real colvector x, real colvector yo, real colvector FS, real colvector HR, real colvector HO, real colvector FR,
	real colvector FO, real colvector ER, real colvector EO, real colvector QR, real scalar esR, real scalar esO, real scalar emR, real scalar emO)
{
	real colvector se, o, xs, pc, xo, fR, fO, mo, u, a, s, b, LQ, LX, LR, LO, L1, L2, M1, M2, L
	real matrix Z, M
	real scalar n, i, j, h, mR, mO, e1, e2, m1, m2
	n = rows(x); se = J(rows(P), 1, .)
	if (order == 1 & !smooth) return(se)
	/* x at the rank p, with the weights of the other distribution */
	o = order((x, (1::n)), (1, 2)); xs = x[o]; pc = runningsum(FO[o]); pc = pc / pc[n]
	xo = J(rows(P), 1, .); i = 1
	for (j = 1; j <= rows(P); j++) {
		while (i < n) {
			if (P[j] <= pc[i]) break
			i++
		}
		xo[j] = xs[i]
	}
	h = _dk_pph(x, FR, D.sel); fR = _dk_ppden(x, FR, QR, h)
	h = _dk_pph(x, FO, D.sel); fO = _dk_ppden(x, FO, xo, h)
	if (order == 2) mo = _dk_npe(x, yo, FS, xo, hs, "lle", "npr", J(0, 1, .))
	mR = emR / esR; mO = emO / esO
	M1 = (R == 1 ? D.W :* HR :* (x :- mR) / esR : D.W :* HO :* (yo :- mO) / esO)
	M2 = (R == 1 ? D.W :* HO :* (yo :- mO) / esO : D.W :* HR :* (x :- mR) / esR)
	m1 = (R == 1 ? mR : mO); m2 = (R == 1 ? mO : mR)
	for (j = 1; j <= rows(P); j++) {
		if (P[j] <= 0 | P[j] >= .) continue
		LQ = -D.W :* HR :* ((QR[j] :> x) :- P[j]) / (fR[j] * esR)
		LX = -D.W :* HO :* ((xo[j] :> x) :- P[j]) / (fO[j] * esO)
		if (order == 1) {
			LR = LQ
			u = (x :- xo[j]) / hs; s = selectindex(abs(u) :<= 9.5)
			a = FS[s] :* exp(-.5 * u[s] :^ 2); Z = (J(rows(s), 1, 1), u[s], u[s] :^ 2 / 2)
			M = invsym(quadcross(Z, a, Z)); b = M * quadcross(Z, a, yo[s])
			LO = J(n, 1, 0); LO[s] = a :* (Z * M[., 1]) :* (yo[s] - Z * b)
			LO = LO + (b[2] / hs) * LX
		}
		else {
			LR = D.W :* HR :* (x :* (QR[j] :> x) :+ QR[j] * (P[j] :- (QR[j] :> x)) :- ER[j]) / esR
			LO = D.W :* HO :* (yo :* (xo[j] :> x) :+ mo[j] * (P[j] :- (xo[j] :> x)) :- EO[j]) / esO
		}
		if (R == 1) {
			e1 = ER[j]; e2 = EO[j]; L1 = LR; L2 = LO
		}
		else {
			e1 = EO[j]; e2 = ER[j]; L1 = LO; L2 = LR
		}
		if (crv == 1) L = L2 - L1
		else L = L2 / e1 - (e2 / e1^2) * L1
		if (crv == 3) L = L - (M2 / m1 - (m2 / m1^2) * M1)
		se[j] = sqrt(_dk_dcov(D, L)[1, 1])
	}
	return(se)
}
void _dk_ppdual(real scalar stage, string scalar y1, string scalar h1, string scalar f1, string scalar y2, string scalar h2, string scalar f2,
	real colvector P, real scalar order, real scalar crv, string scalar nona, real scalar smooth, real scalar band, real scalar crit,
	string scalar s1, string scalar mat)
{
	struct _dk_des scalar D
	real colvector Y1, Y2, H1, H2, F1, F2, v1, v2, r1, r2, Q1, Q2, E1, E2, est, se, g6, sn
	real matrix A1, A2, V, S
	real scalar es1, es2, em1, em2, j, h, e1, e2, gr
	D = _dk_desget(_dk_known((y1, h1, f1, y2, h2, f2)), 1)
	es1 = em1 = es2 = em2 = h = .
	if (stage <= 1) {
		Y1 = st_data(D.sel, y1); H1 = st_data(D.sel, h1); F1 = st_data(D.sel, f1)
	}
	if (stage != 1) {
		Y2 = st_data(D.sel, y2); H2 = st_data(D.sel, h2); F2 = st_data(D.sel, f2)
	}
	v1 = Y1; r1 = Y1; v2 = Y2; r2 = Y2
	if (stage == 0 & nona == "initial") {
		r2 = Y1
		if (smooth) {
			h = (band < . ? band : _dk_pph(Y1, F1, D.sel))
			v2 = _dk_npe(Y1, Y2, F1, Y1, h, "lle", "npr", J(0, 1, .))
		}
	}
	if (stage == 0 & nona == "final") {
		r1 = Y2
		if (smooth) {
			h = (band < . ? band : _dk_pph(Y2, F1, D.sel))
			v1 = _dk_npe(Y2, Y1, F1, Y2, h, "lle", "npr", J(0, 1, .))
		}
	}
	if (stage <= 1) _dk_ppd1(v1, r1, H1, F1, D.W, P, order, D.sel, Q1, E1, A1, es1, em1)
	if (stage == 1) {
		/* for each point: the estimate, the totals, and the covariance of the three totals */
		S = J(rows(P), 10, .)
		for (j = 1; j <= rows(P); j++) {
			V = _dk_dcov(D, A1[., (1, 2, j + 2)])
			S[j, .] = (E1[j], es1, em1, V[1, 1], V[1, 2], V[1, 3], V[2, 2], V[2, 3], V[3, 3], Q1[j])
		}
		_dk_keep(mat, S)
		return
	}
	_dk_ppd1(v2, r2, H2, F2, D.W, P, order, D.sel, Q2, E2, A2, es2, em2)
	if (stage == 2) {
		S = _dk_kept(s1); E1 = S[., 1]; es1 = S[1, 2]; em1 = S[1, 3]
	}
	est = se = J(rows(P), 1, .)
	gr = (em2 / es2) / (em1 / es1) - 1
	/* the non-anonymous curves: their own standard errors */
	if (stage == 0 & nona != "") {
		if (h >= .) h = (band < . ? band : _dk_pph((nona == "initial" ? Y1 : Y2), F1, D.sel))
		if (nona == "initial") sn = _dk_ppnse(D, P, order, crv, 1, smooth, h, Y1, Y2, F1, H1, H2, F1, F2, E1, E2, Q1, es1, es2, em1, em2)
		else sn = _dk_ppnse(D, P, order, crv, 2, smooth, h, Y2, Y1, F1, H2, H1, F2, F1, E2, E1, Q2, es2, es1, em2, em1)
	}
	for (j = 1; j <= rows(P); j++) {
		e1 = E1[j]; e2 = E2[j]
		/* at p = 0 the curves start at 0: a difference is 0, a ratio does not exist */
		if (P[j] <= 0) {
			if (crv == 1) est[j] = se[j] = 0
			continue
		}
		est[j] = (crv == 1 ? e2 - e1 : (crv == 2 ? e2 / e1 - 1 : e2 / e1 - (em2 / es2) / (em1 / es1)))
		g6 = _dk_ppgr(crv, e1, e2, es1, es2, em1, em2)'
		if (stage == 0 & nona != "") se[j] = sn[j]
		else if (stage == 0) se[j] = sqrt(_dk_dcov(D, (A1[., (1, 2, j + 2)], A2[., (1, 2, j + 2)]) * g6)[1, 1])
		else {
			V = _dk_dcov(D, A2[., (1, 2, j + 2)])
			se[j] = sqrt(g6[|4 \ 6|]' * V * g6[|4 \ 6|] + g6[|1 \ 3|]' * (S[j, 4], S[j, 5], S[j, 6] \ S[j, 5], S[j, 7], S[j, 8] \ S[j, 6], S[j, 8], S[j, 9]) * g6[|1 \ 3|])
		}
	}
	_dk_keep(mat, (P, est, se, est - crit :* se, est + crit :* se))
	st_local("gr", strofreal(gr, "%21.0g"))
}
end

/* ==== the points of the curves, kept in Mata (DASP 3.10, lot 61). A Stata matrix has at most 800 rows in Stata BE: the points of a
   curve with its confidence interval are kept in an associative array (_dk_K), then written in variables, as svmat would do. */
mata:
pointer(transmorphic) scalar _dk_kp()
{
	pointer(transmorphic) scalar p
	if ((p = findexternal("_dk_K")) == NULL) {
		p = crexternal("_dk_K")
		*p = asarray_create()
	}
	return(p)
}
void _dk_keep(string scalar n, real matrix X)
{
	asarray(*_dk_kp(), n, X)
}
real matrix _dk_kept(string scalar n)
{
	pointer(transmorphic) scalar p
	p = _dk_kp()
	if (!asarray_contains(*p, n)) {
		errprintf("the points %s are not found\n", n)
		exit(3498)
	}
	return(asarray(*p, n))
}
void _dk_dropk(string scalar n)
{
	pointer(transmorphic) scalar p
	p = _dk_kp()
	if (asarray_contains(*p, n)) asarray_remove(*p, n)
}
/* the columns of the points n in the variables stub1, stub2...: more observations if needed; the points are then removed */
void _dk_tosv(string scalar n, string scalar stub)
{
	real matrix X
	string rowvector v
	X = _dk_kept(n)
	v = stub :+ strofreal(1..cols(X))
	if (rows(X) > st_nobs()) st_addobs(rows(X) - st_nobs())
	(void) st_addvar("double", v)
	st_store((1::rows(X)), v, X)
	_dk_dropk(n)
}
end
/* ---- benefit incidence: bian (DASP 3.10) ----
   For the sector s and the household i: f_i its users of the service, e_i its eligible members, g_i its group (1..Q), r_i its area and x_i
   the public expenditure of this area (approach 2). With the weight w_i: F = sum of w f (the users), E = sum of w e (the eligible members),
   F_r = the users of the area r; the unit cost of the area r is x/F_r and the household receives b_i = f_i x_i / F_r. In the group k:
   share = F_k/F, rate = F_k/E_k, abe = B_k/E_k (benefit by eligible member), abu = B_k/F_k (benefit by user), pb = B_k/T (part of all the
   expenditures T of the sectors), with B_k = sum of w b in the group k. Each one is a ratio of totals: its standard error comes from the
   contributions of the households (the derivative of the ratio), with the sampling design (_dk_dcov); the groups are taken as given.     */
mata:
/* the sums of the columns of v by code c (codes 1..K; a code without observation gives 0) */
real matrix _dk_bisum(real matrix v, real colvector c, real scalar K)
{
	real colvector o, cs
	real matrix out, ps
	out = J(K, cols(v), 0)
	if (rows(v) == 0) return(out)
	o = order(c, 1); cs = c[o]
	ps = panelsetup(cs, 1)
	out[cs[ps[., 1]], .] = panelsum(v[o, .], ps)
	return(out)
}

/* codes 1..K of the values of a column vector */
real colvector _dk_bidense(real colvector v)
{
	real colvector o, c, out
	real scalar n
	n = rows(v)
	if (n == 0) return(v)
	o = order(v, 1)
	c = (n > 1 ? runningsum(1 \ (v[o[|2 \ n|]] :!= v[o[|1 \ n-1|]])) : 1)
	out = J(n, 1, .); out[o] = c
	return(out)
}

/* fv, ev, gv, rv, xv: the variables of each sector (rv, xv may be ""); Q groups; approach 1 or 2; common = 1 when all the sectors have the
   same groups (a column for all the sectors in pb); gen = 1: the benefits in _B_Sec_# (household), _UB_Sec_# (unit cost) and _B_All;
   yv: the expenditure of the household (with common groups): _bi_be = the benefits of all the sectors over this expenditure.
   Out (Stata matrices, rows 1..Q and Q+1 = all, one column by sector): _bi_sh _bi_cr _bi_abe _bi_abu _bi_pb and their standard errors
   _bi_ssh _bi_scr _bi_sabe _bi_sabu _bi_spb.                                                                                              */
void _dk_bian(string rowvector fv, string rowvector ev, string rowvector gv, string rowvector rv, string rowvector xv,
	real scalar Q, real scalar approach, real scalar common, string scalar touse, real scalar gen, string scalar yv)
{
	struct _dk_des scalar D
	real colvector w, f, e, g, r, x, wf, we, wb, Fr, Nr, ind, Ak, SDt, bt, uc, iF, y, BE, sBE
	real matrix SH, CR, ABE, ABU, PB, sSH, sCR, sABE, sABU, sPB, AB, ASH, ACR, AABE, AABU, APB, ABsum, N, Fg, Eg, Bg
	real rowvector Fk, Ek, Bk, Yk
	real scalar S, s, k, n, F, E, R, Dt
	pointer(real colvector) rowvector Pr
	S = cols(fv)
	D = _dk_desget(st_data(., touse) :!= 0, 1)
	n = rows(D.sel); w = D.W
	SH = CR = ABE = ABU = sSH = sCR = sABE = sABU = J(Q + 1, S, .)
	PB = sPB = J(Q + 1, S + common, .)
	/* pass 1: the total T of the benefits of all the sectors and its contributions */
	Dt = 0; SDt = J(n, 1, 0); Pr = J(1, S, NULL)
	if (approach == 2) {
		for (s = 1; s <= S; s++) {
			Pr[s] = &(rv[s] != "" ? _dk_bidense(st_data(D.sel, rv[s])) : J(n, 1, 1))
			r = *Pr[s]; R = max(r)
			wf = w :* st_data(D.sel, fv[s]); x = st_data(D.sel, xv[s])
			Fr = _dk_bisum(wf, r, R); Nr = _dk_bisum(wf :* x, r, R)
			uc = editmissing(x :/ Fr[r, 1], 0)
			Dt = Dt + quadsum(wf :* uc)
			SDt = SDt + wf :* (uc - editmissing(Nr[r, 1] :/ Fr[r, 1] :^ 2, 0))
		}
	}
	ABsum = J(n, Q + 1, 0); bt = J(n, 1, 0)
	for (s = 1; s <= S; s++) {
		f = st_data(D.sel, fv[s]); e = st_data(D.sel, ev[s]); g = st_data(D.sel, gv[s])
		wf = w :* f; we = w :* e
		F = quadsum(wf); E = quadsum(we)
		Fg = _dk_bisum((wf, we), g, Q); Fk = (Fg[., 1]', F); Ek = (Fg[., 2]', E)
		ASH = ACR = J(n, Q + 1, 0)
		for (k = 1; k <= Q + 1; k++) {
			ind = (k <= Q ? (g :== k) : J(n, 1, 1))
			SH[k, s] = Fk[k] / F; CR[k, s] = Fk[k] / Ek[k]
			ASH[., k] = wf :* (ind :- SH[k, s]) / F
			ACR[., k] = w :* ind :* (f - CR[k, s] * e) / Ek[k]
		}
		sSH[., s] = sqrt(diagonal(_dk_dcov(D, ASH)))
		sCR[., s] = sqrt(diagonal(_dk_dcov(D, ACR)))
		if (approach != 2) continue
		r = *Pr[s]; R = max(r); x = st_data(D.sel, xv[s])
		Fr = _dk_bisum(wf, r, R); Nr = _dk_bisum(wf :* x, r, R)
		uc = editmissing(x :/ Fr[r, 1], 0); iF = editmissing(1 :/ Fr[r, 1], 0)
		wb = wf :* uc
		if (gen) {
			st_store(D.sel, "_B_Sec_" + strofreal(s), f :* uc)
			st_store(D.sel, "_UB_Sec_" + strofreal(s), uc)
			bt = bt + f :* uc
		}
		Bg = _dk_bisum(wb, g, Q); Bk = (Bg', quadsum(wb))
		N = _dk_bisum(wf :* x, (g :- 1) * R + r, Q * R)
		AB = AABE = AABU = APB = J(n, Q + 1, 0)
		for (k = 1; k <= Q + 1; k++) {
			ind = (k <= Q ? (g :== k) : J(n, 1, 1))
			if (k <= Q) Ak = wf :* (uc :* ind - N[(k - 1) * R :+ r, 1] :* iF :^ 2)
			else Ak = wf :* (uc - Nr[r, 1] :* iF :^ 2)
			AB[., k] = Ak
			ABE[k, s] = Bk[k] / Ek[k]; ABU[k, s] = Bk[k] / Fk[k]; PB[k, s] = Bk[k] / Dt
			AABE[., k] = (Ak - ABE[k, s] * we :* ind) / Ek[k]
			AABU[., k] = (Ak - ABU[k, s] * wf :* ind) / Fk[k]
			APB[., k] = (Ak - PB[k, s] * SDt) / Dt
		}
		ABsum = ABsum + AB
		sABE[., s] = sqrt(diagonal(_dk_dcov(D, AABE)))
		sABU[., s] = sqrt(diagonal(_dk_dcov(D, AABU)))
		sPB[., s] = sqrt(diagonal(_dk_dcov(D, APB)))
	}
	if (approach == 2) {
		if (gen) st_store(D.sel, "_B_All", bt)
		if (common) {
			for (k = 1; k <= Q + 1; k++) PB[k, S + 1] = sum(PB[|k, 1 \ k, S|])
			APB = (ABsum - SDt * PB[., S + 1]') / Dt
			sPB[., S + 1] = sqrt(diagonal(_dk_dcov(D, APB)))
			if (yv != "") {
				y = w :* st_data(D.sel, yv); g = st_data(D.sel, gv[1])
				Yk = (_dk_bisum(y, g, Q)', quadsum(y))
				BE = (PB[., S + 1] * Dt) :/ Yk'
				APB = J(n, Q + 1, 0)
				for (k = 1; k <= Q + 1; k++) APB[., k] = (ABsum[., k] - BE[k] * y :* (k <= Q ? (g :== k) : J(n, 1, 1))) / Yk[k]
				sBE = sqrt(diagonal(_dk_dcov(D, APB)))
				st_matrix("_bi_be", BE); st_matrix("_bi_sbe", sBE)
			}
		}
	}
	st_matrix("_bi_sh", SH); st_matrix("_bi_cr", CR); st_matrix("_bi_ssh", sSH); st_matrix("_bi_scr", sCR)
	if (approach == 2) {
		st_matrix("_bi_abe", ABE); st_matrix("_bi_abu", ABU); st_matrix("_bi_pb", PB)
		st_matrix("_bi_sabe", sABE); st_matrix("_bi_sabu", sABU); st_matrix("_bi_spb", sPB)
	}
}
/* the stamp of this kernel: _dasp_kern reads the file again when the kernel in memory has another one */
string scalar _dk_stamp() return("6960e34f58a5")
end
