*! _dasp_tab: one program draws the tables of DASP (DASP 3.10)
* How to use it in a command:
*   _dasp_tab new, col(5) group(zone) level(95)          a new table of 5 columns (the first one holds the names of the rows)
*   _dasp_tab numfmt . %9.4f %9.4f %9.4f %9.4f           the format of the numbers of each column
*   _dasp_tab titles "Group" "Estimate" "STE" "LB" "UB"  one line of titles, or several
*   _dasp_tab row "Rural" `est' `ste' `lb' `ub'          one row: texts between quotes, or numbers and expressions
*   _dasp_tab sep, mid                                   a line across the table (before the row of the population)
*   _dasp_tab sep, bot                                   the end: the table is drawn
* The columns have the width of what they hold. What the program does by itself:
*   - STE, LB and UB after an estimate: t, P>|t| and the confidence interval are shown as in ipov and ineq
*   - first title "Group": the label of the variable of groups is written above its groups
*   - "1: Rural" is written "Rural"; a row without a name, under an estimate, holds its standard errors: in parentheses
*   _dasp_tab group sex                                  another variable of groups in the same table
*   _dasp_tab section "Two dimensions"                   a title inside the table, above its rows
*   _dasp_tab over "" "With correction" 2 "Without" 2    titles above the titles: a text for the first column, then each text and its number of columns
* Variables that hold the results, one observation for each row: the whole table in one line, 5 columns at a time
*   _dasp_tab vars level_1-level_8, names(Source) first("Sources") rows(8) fmt(%9.6f)
capture program drop _dasp_tab
program define _dasp_tab
	version 15
	gettoken what 0 : 0, parse(" ,")
	if inlist("`what'", "strcolor", "numcolor", "strfmt", "width") exit
	if inlist("`what'", "new", "reset") {
		syntax [, COLumns(integer 2) GRoup(string) LEVel(string) SEParator(string) LMargin(string)]
		local glab
		if "`group'" != "" {
			capture local glab : variable label `group'
			if `"`glab'"' == "" local glab "`group'"
		}
		if "`level'" == "" local level 95
		mata: _dt_new(`columns', st_local("glab"), strtoreal("`level'"))
		exit
	}
	if "`what'" == "numfmt" {
		local c 0
		foreach f of local 0 {
			local ++c
			mata: _dt_setfmt(`c', "`f'")
		}
		exit
	}
	if inlist("`what'", "titles", "row", "section") {
		local c 0
		mata: _dt_start(("`what'"=="titles" ? "T" : ("`what'"=="row" ? "D" : "S")))
		while `"`0'"' != "" {
			gettoken tok 0 : 0, qed(isstr) match(paren)
			local ++c
			if `isstr' | "`what'" != "row" mata: _dt_str(`c', st_local("tok"))
			else {
				tempname v
				capture scalar `v' = `tok'
				if _rc mata: _dt_str(`c', st_local("tok"))
				else {
					capture confirm string scalar `v'
					capture local isnum = `v' + 0
					if _rc mata: _dt_str(`c', st_strscalar("`v'"))
					else   mata: _dt_num(`c', st_numscalar("`v'"))
				}
			}
			local 0 = strltrim(`"`macval(0)'"')
		}
		exit
	}
	if "`what'" == "over" {
		mata: _dt_start("O")
		gettoken tok 0 : 0
		mata: _dt_str(1, st_local("tok"))
		local c 1
		while `"`0'"' != "" {
			gettoken tok 0 : 0
			gettoken k 0 : 0
			mata: _dt_over(`=`c'+1', st_local("tok"), `k')
			local c = `c' + `k'
			local 0 = strltrim(`"`0'"')
		}
		exit
	}
	if "`what'" == "vars" {
		syntax varlist [, NAMes(varname) ROWs(integer 1) BY(integer 5) FMT(string) FIRST(string) TITles(string asis) GRoup(string)]
		if "`fmt'" == "" local fmt %9.6f
		local nv : word count `varlist'
		forvalues b = 1(`by')`nv' {
			local e = min(`b' + `by' - 1, `nv')
			_dasp_tab new, col(`=`e'-`b'+2') group(`group')
			local f .
			local tit
			forvalues j = `b'/`e' {
				local v : word `j' of `varlist'
				local x : word `j' of `titles'
				if `"`x'"' == "" local x = cond(substr("`v'", 1, 6) == "level_", "Level " + substr("`v'", 7, .), "`v'")
				local f `f' `fmt'
				local tit `"`tit' "`x'""'
			}
			_dasp_tab numfmt `f'
			_dasp_tab titles "`first'" `tit'
			forvalues i = 1/`rows' {
				local nm = `names'[`i']
				local cells
				forvalues j = `b'/`e' {
					local v : word `j' of `varlist'
					local cells `cells' `v'[`i']
				}
				if `i' == `rows' & `i' > 1 & inlist(`"`nm'"', "Population", "Total", "All") _dasp_tab sep, mid
				_dasp_tab row `"`nm'"' `cells'
			}
			_dasp_tab sep, bot
		}
		exit
	}
	if "`what'" == "group" {
		gettoken g 0 : 0
		capture local glab : variable label `g'
		if `"`glab'"' == "" local glab "`g'"
		mata: _dt_start("G")
		mata: _dt_str(1, st_local("glab"))
		exit
	}
	if "`what'" == "sep" {
		if strpos("`0'", "top") exit
		if strpos("`0'", "bot") mata: _dt_draw()
		else mata: _dt_start("-")
		exit
	}
	display as err "_dasp_tab `what' ?"
	exit 198
end

version 15
mata:
mata set matastrict on
struct _dt_tab {
	string matrix    S
	real matrix      N
	string colvector K
	string rowvector F
	real scalar      nc, level
	string scalar    group
}
void _dt_new(real scalar nc, string scalar g, real scalar level)
{
	external struct _dt_tab scalar _dt_T
	_dt_T = _dt_tab()
	_dt_T.nc = nc; _dt_T.group = g; _dt_T.level = level
	_dt_T.S = J(0, nc, ""); _dt_T.N = J(0, nc, .); _dt_T.K = J(0, 1, ""); _dt_T.F = J(1, nc, "%9.0g")
}
void _dt_setfmt(real scalar c, string scalar f)
{
	external struct _dt_tab scalar _dt_T
	if (c <= _dt_T.nc & f != ".") _dt_T.F[c] = f
}
void _dt_start(string scalar k)
{
	external struct _dt_tab scalar _dt_T
	_dt_T.K = _dt_T.K \ k
	_dt_T.S = _dt_T.S \ J(1, _dt_T.nc, "")
	_dt_T.N = _dt_T.N \ J(1, _dt_T.nc, .)
}
void _dt_str(real scalar c, string scalar s)
{
	external struct _dt_tab scalar _dt_T
	if (c <= _dt_T.nc) _dt_T.S[rows(_dt_T.S), c] = s
}
void _dt_over(real scalar c, string scalar s, real scalar k)
{
	external struct _dt_tab scalar _dt_T
	if (c > _dt_T.nc) return
	_dt_T.S[rows(_dt_T.S), c] = s
	_dt_T.N[rows(_dt_T.N), c] = k
}
void _dt_num(real scalar c, real scalar x)
{
	external struct _dt_tab scalar _dt_T
	if (c > _dt_T.nc) return
	_dt_T.N[rows(_dt_T.N), c] = x
	_dt_T.S[rows(_dt_T.S), c] = strtrim(strofreal((strtoreal(strofreal(x, _dt_T.F[c])) == 0 ? 0 : x), _dt_T.F[c]))
}
// the degrees of freedom of the interval: the bound is the estimate + t x the standard error
real scalar _dt_df(real scalar crit, real scalar a)
{
	real scalar lo, hi, m, i
	if (crit <= invnormal(1-a) + 1e-6) return(1e6)
	lo = 1; hi = 1e6
	if (crit >= invttail(lo, a)) return(lo)
	for (i=1; i<=60; i++) {
		m = (lo+hi)/2
		if (invttail(m, a) > crit) lo = m
		else hi = m
	}
	return(m)
}
string scalar _dt_pad(string scalar s, real scalar w, real scalar right)
{
	real scalar k
	k = w - udstrlen(s)
	if (k <= 0) return(s)
	return(right ? k*" " + s : s + k*" ")
}
void _dt_draw()
{
	external struct _dt_tab scalar _dt_T
	string matrix S; real matrix N; string colvector K; string scalar head, line, ci, lab
	real scalar i, j, k, e, nc, n, first, last, isgr, w1, nse, se, t, crit, a, df, blank, totals, tw, indent
	real rowvector w
	real colvector D, T
	string rowvector st

	S = _dt_T.S; N = _dt_T.N; K = _dt_T.K; nc = _dt_T.nc; n = rows(K)
	if (n == 0) return
	for (i=1; i<=n; i++) for (j=1; j<=nc; j++) S[i,j] = strtrim(S[i,j])
	first = 0; last = 0
	for (i=1; i<=n; i++) {
		if (anyof(("D", "S", "G"), K[i])) { if (!first) first = i; last = i; }
	}
	if (!first) { _dt_new(_dt_T.nc, _dt_T.group, _dt_T.level); return; }

	// Estimate, STE, LB, UB: the same columns as ipov and ineq
	e = 0
	for (i=1; i<=n; i++) if (K[i] == "T") for (j=2; j<=nc-3; j++)
		if (S[i,j+1] == "STE" & S[i,j+2] == "LB" & S[i,j+3] == "UB") { e = j; T = i; }
	if (e) {
		ci = "[" + strtrim(strofreal(_dt_T.level, "%9.0g")) + "% Conf. Interval]"
		S = S[,1..e+1], J(n, 2, ""), S[,e+2..nc]
		N = N[,1..e+1], J(n, 2, .), N[,e+2..nc]
		S[T, e+1] = "Std. Err."; S[T, e+2] = "t"; S[T, e+3] = "P>|t|"; S[T, e+4] = ci; S[T, e+5] = ""
		nc = nc + 2
		for (i=1; i<=n; i++) {
			if (K[i] != "D") continue
			S[i,e+2] = S[i,e+3] = (S[i,e+1] == "---" ? "---" : ".")
			if (N[i,e+1] < . & N[i,e+1] > 1e-12 & N[i,e] < . & abs(N[i,e])/max((N[i,e+1],1e-300)) < 1e6) {
				t = N[i,e]/N[i,e+1]
				a = (N[i,e+4] < . & N[i,e+5] < .) ? (100-_dt_T.level)/200 : (100-_dt_T.level)/100
				crit = N[i,e+5] < . ? (N[i,e+5]-N[i,e])/N[i,e+1] : (N[i,e]-N[i,e+4])/N[i,e+1]
				S[i,e+2] = strtrim(strofreal(t, "%9.4f"))
				if (crit < .) {
					df = _dt_df(crit, a)
					S[i,e+3] = strtrim(strofreal(2*ttail(df, abs(t)), "%6.4f"))
				}
				if (S[i,e+4] == "." & S[i,e+5] != ".") S[i,e+4] = "-infinity"
				if (S[i,e+5] == "." & S[i,e+4] != ".") S[i,e+5] = "+infinity"
			}
		}
	}

	// the first column: "1: Rural" becomes "Rural"
	head = ""
	for (i=1; i<first; i++) if (K[i] == "T" & S[i,1] != "" & head == "") head = S[i,1]
	isgr = (substr(head, 1, 5) == "Group")
	if (isgr) head = "Population groups"
	if (head == "Variable") head = ""
	for (i=1; i<=n; i++) if (K[i] == "D") S[i,1] = ustrregexra(S[i,1], "^[0-9]+ *: *", "")
	// the last part of the table, after a line: the totals
	totals = n + 1
	for (i=last; i>=first; i--) if (K[i] == "-" | (K[i] == "D" & anyof(("Population", "All", "Total"), S[i,1]))) totals = i
	indent = isgr ? 8 : 0

	// a row without a name, under an estimate: its standard errors
	nse = 0
	for (i=first+1; i<=last; i++) {
		if (K[i] == "D" & S[i,1] == "" & K[i-1] == "D" & S[i-1,1] != "") {
			se = 0
			for (j=2; j<=nc; j++) if (N[i,j] < .) { S[i,j] = "(" + S[i,j] + ")"; se = 1; }
			nse = nse + se
		}
	}
	if (nse) for (i=1; i<=n; i++) if (K[i] == "D") for (j=2; j<=nc; j++) if (S[i,j] != "" & substr(S[i,j], 1, 1) != "(") S[i,j] = S[i,j] + " "

	// the widths
	w = J(1, nc, 0)
	for (i=1; i<=n; i++) for (j=2; j<=nc; j++) if (K[i] == "D" | (K[i] == "T" & i < first & !(e & i == T & (j == e+4 | j == e+5)))) w[j] = max((w[j], udstrlen(S[i,j])))
	if (e) {
		w[e] = max((w[e], 8)); w[e+2] = max((w[e+2], 7)); w[e+3] = max((w[e+3], 6))
		w[e+4] = max((w[e+4], 9)); w[e+5] = max((w[e+5], 9))
		tw = udstrlen(ci)
		if (w[e+4] + w[e+5] + 3 < tw) w[e+5] = tw - 3 - w[e+4]
	}
	for (i=1; i<first; i++) if (K[i] == "O") for (j=2; j<=nc; j++) if (N[i,j] < .) {
		k = j + N[i,j] - 1
		a = sum(w[|j \ k|]) + 3*(N[i,j]-1)
		for (a=udstrlen(S[i,j])-a; a>0; a--) w[j+mod(a-1, N[i,j])] = w[j+mod(a-1, N[i,j])] + 1
	}
	w1 = max((udstrlen(head), 18))
	for (i=1; i<first; i++) if (K[i] == "O" | (K[i] == "T" & !isgr)) w1 = max((w1, udstrlen(S[i,1])))
	for (i=1; i<=n; i++) if (K[i] == "G") w1 = max((w1, udstrlen(S[i,1])))
	for (i=1; i<=n; i++) if (K[i] == "D") w1 = max((w1, udstrlen(S[i,1]) + (i < totals ? indent + 2*isgr : 0)))
	if (isgr) w1 = max((w1, udstrlen(_dt_T.group)))
	for (i=first; i<=n; i++) if (K[i] == "S") w1 = max((w1, udstrlen(S[i,1])))
	tw = sum(w) + 3*(nc-1) + 1

	// the drawing
	printf("{txt}{hline %f}{c TT}{hline %f}\n", w1+2, tw)
	blank = 1
	for (i=1; i<first; i++) {
		if (K[i] == "O") {
			line = ""
			for (j=2; j<=nc; j++) {
				if (N[i,j] >= .) { line = line + (w[j]+3)*" "; continue; }
				k = j + N[i,j] - 1
				a = sum(w[|j \ k|]) + 3*(N[i,j]-1)
				t = floor((a - udstrlen(S[i,j]))/2)
				line = line + "   " + t*" " + S[i,j] + (a - t - udstrlen(S[i,j]))*" "
				j = k
			}
			printf("{res}%s{txt}  {c |}%s\n", _dt_pad(S[i,1], w1, 0), line)
			continue
		}
		if (K[i] != "T") continue
		line = ""
		for (j=2; j<=nc; j++) {
			if (e & i == T & j == e+4) line = line + "   " + _dt_pad(ci, w[e+4]+w[e+5]+3, 1)
			else if (e & i == T & j == e+5) ;
			else line = line + "   " + _dt_pad(S[i,j], w[j], 1)
		}
		if (strtrim(line) == "" & (S[i,1] == "" | !blank)) continue
		printf("{res}%s{txt}  {c |}%s\n", _dt_pad(blank ? head : (isgr | S[i,1] == head ? "" : S[i,1]), w1, 0), line)
		blank = 0
	}
	printf("{txt}{hline %f}{c +}{hline %f}\n", w1+2, tw)
	if (isgr & _dt_T.group != "") printf("{res}{it:%s}{txt}  {c |}\n", _dt_pad(_dt_T.group, w1, 1))
	for (i=first; i<=last; i++) {
		if (K[i] == "-") { printf("{txt}{hline %f}{c +}{hline %f}\n", w1+2, tw); continue; }
		if (K[i] == "G") {
			if (i > first) printf("{txt}%s  {c |}\n", w1*" ")
			printf("{res}{it:%s}{txt}  {c |}\n", _dt_pad(S[i,1], w1, 1))
			continue
		}
		if (K[i] == "T" | K[i] == "S") {
			lab = ""
			for (j=1; j<=nc; j++) if (S[i,j] != "") lab = lab + (lab == "" ? "" : "   ") + S[i,j]
			if (lab != "") printf("{res}{it:%s}{txt}%s\n", lab, (udstrlen(lab) > w1 ? "" : (w1-udstrlen(lab))*" " + "  {c |}"))
			continue
		}
		line = ""
		for (j=2; j<=nc; j++) line = line + "   " + _dt_pad(S[i,j], w[j], 1)
		lab = S[i,1]
		if (isgr & i < totals & lab != "") lab = _dt_pad(indent*" " + "- " + lab, w1, 0)
		else lab = _dt_pad(lab, w1, 1)
		printf("{txt}%s  {c |}{res}%s\n", lab, line)
	}
	printf("{txt}{hline %f}{c BT}{hline %f}\n", w1+2, tw)
	if (nse) printf("{txt}Standard errors in parentheses.\n")
	_dt_new(_dt_T.nc, _dt_T.group, _dt_T.level)
}
end
