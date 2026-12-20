*! c_quantile: the quantile curves (DASP 3.10)
*! Conceived and programmed by Dr. Araar Abdelkrim, Universite Laval, Quebec, Canada (2006-2026)
*  The points are computed in _dasp_kern.mata, by _dasp_dcv; the graph is drawn by _dasp_curve.
capture program drop c_quantile
program define c_quantile, rclass
version 15
_dasp_dcv c_quantile `0'
return add
end
