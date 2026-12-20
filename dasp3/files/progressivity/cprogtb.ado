*! cprogtb: is a transfer more progressive than a tax? (DASP 3.10)
*! Conceived and programmed by Dr. Araar Abdelkrim, Universite Laval, Quebec, Canada (2006-2026)
*  The points are computed in _dasp_kern.mata, by _dasp_prog; the graph is drawn by _dasp_curve.
capture program drop cprogtb
program define cprogtb, rclass
version 15
syntax varlist(min=2 max=2 numeric) [, *]
_dasp_prog cprogtb `0'
return add
end
