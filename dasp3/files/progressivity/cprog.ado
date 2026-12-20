*! cprog: the progressivity curves of taxes or of transfers (DASP 3.10)
*! Conceived and programmed by Dr. Araar Abdelkrim, Universite Laval, Quebec, Canada (2006-2026)
*  The points are computed in _dasp_kern.mata, by _dasp_prog; the graph is drawn by _dasp_curve.
capture program drop cprog
program define cprog, rclass
version 15
syntax varlist(min=1 numeric) [, *]
_dasp_prog cprog `0'
return add
end
