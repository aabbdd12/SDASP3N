*! cprogtb: is a transfer more progressive than a tax? (DASP 3.10)
*! Conceived and programmed by Dr. Araar Abdelkrim, Universite Laval, Quebec, Canada (2006-2026)
*  The points are computed in _dasp_kern.mata, by _dasp_prog; the graph is drawn by _dasp_curve.
capture program drop cprogtb
program define cprogtb, rclass
version 15
* the estimates of the user (e()) are put aside, and given back at the end: a curve does not clear them; with xval(), the curve writes its own
tempname _ue
_estimates hold `_ue', restore nullok
global dasp_hold "`_ue'"
syntax varlist(min=2 max=2 numeric) [, *]
_dasp_prog cprogtb `0'
return add
end
