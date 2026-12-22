*! gicur: the growth incidence curve, Q2(p)/Q1(p) - 1 (DASP 3.10)
*! Conceived and programmed by Dr. Araar Abdelkrim, Universite Laval, Quebec, Canada (2006-2026)
*  The growth incidence curve is the dual pro-poor curve of order 1 with crv(2): cpropoord draws it.
capture program drop gicur
program define gicur, rclass
version 15
* the estimates of the user (e()) are put aside, and given back at the end: a curve does not clear them; with xval(), the curve writes its own
tempname _ue
_estimates hold `_ue', restore nullok
global dasp_hold "`_ue'"
syntax namelist(min=2 max=2) [, CRV(int 1) *]
* crv(4), crv(5) or crv(6): the growth of the generalised Lorenz curve, GL2(p)/GL1(p) - 1
cpropoord `namelist', crv(`=cond(`crv' > 3, 5, 2)') gic `options'
local gr = r(gr)
return add
return scalar gr = `gr'
end
