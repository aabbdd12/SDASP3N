*! domineq: inequality dominance: the percentiles at which two Lorenz or concentration curves cross (DASP 3.10)
*! Conceived and programmed by Dr. Araar Abdelkrim, Universite Laval, Quebec, Canada (2006-2026)
*  Based on Araar (2006). The computations are in _dasp_kern.mata (_dk_domineq), the table in _dasp_dom.
capture program drop domineq
program define domineq, rclass
version 15
* the estimates of the user (e()) are put aside: given back at the end, unless the command leaves its own; the tables drawn are kept for e()
local _full0 `"`0'"'
tempname _ue
_estimates hold `_ue', restore nullok
global dasp_hold "`_ue'"
_dasp_dom domineq `0'
return add
end
