*! _dasp_prod: after svy: mean, (product of means)/(product of means) [- the same], with the standard error by the exact derivative (DASP 3.10)
*! in r(b) and r(V), as nlcom, whose numerical derivative is not precise for very small results
capture program drop _dasp_prod
program define _dasp_prod, rclass
version 9.2
syntax , num(string) den(string) [num2(string) den2(string)]
tempname b V g T d est
matrix `b' = e(b)
matrix `V' = e(V)
matrix `g' = J(1, colsof(`b'), 0)
scalar `est' = 0
local k = 1 + ("`num2'"!="")
forvalues t = 1/`k' {
	local n = cond(`t'==1, "`num'", "`num2'")
	local m = cond(`t'==1, "`den'", "`den2'")
	local s = cond(`t'==1, 1, -1)
	scalar `d' = 1
	foreach v of local m {
		scalar `d' = `d'*_b[`v']
	}
	scalar `T' = 1/`d'
	foreach v of local n {
		scalar `T' = `T'*_b[`v']
	}
	scalar `est' = `est' + `s'*`T'
	/* numerator: the product of the others; it holds also for a mean of 0 */
	local q : word count `n'
	forvalues i = 1/`q' {
		tempname w
		scalar `w' = 1/`d'
		forvalues j = 1/`q' {
			local v : word `j' of `n'
			if (`j'!=`i') scalar `w' = `w'*_b[`v']
		}
		local v : word `i' of `n'
		local c = colnumb(`b', "`v'")
		matrix `g'[1,`c'] = `g'[1,`c'] + `s'*`w'
	}
	foreach v of local m {
		local c = colnumb(`b', "`v'")
		matrix `g'[1,`c'] = `g'[1,`c'] - `s'*`T'/_b[`v']
	}
}
tempname rb rV
matrix `rb' = J(1, 1, scalar(`est'))
matrix `rV' = `g'*`V'*`g''
return matrix b = `rb'
return matrix V = `rV'
end
