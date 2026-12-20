*! domineq: inequality dominance: the percentiles at which two Lorenz or concentration curves cross (DASP 3.10)
*! Conceived and programmed by Dr. Araar Abdelkrim, Universite Laval, Quebec, Canada (2006-2026)
*  Based on Araar (2006). The computations are in _dasp_kern.mata (_dk_domineq), the table in _dasp_dom.
capture program drop domineq
program define domineq, rclass
version 15
_dasp_dom domineq `0'
return add
end
