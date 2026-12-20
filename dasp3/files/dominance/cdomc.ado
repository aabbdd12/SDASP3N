*! cdomc: the consumption dominance curves: the impact on poverty of a higher price of a good (DASP 3.10)
*! Conceived and programmed by Dr. Araar Abdelkrim, Universite Laval, Quebec, Canada (2006-2026)
*  The estimates are computed in _dasp_kern.mata (_dk_svcd), by _dasp_cdom; the graph is drawn by _dasp_curve.
capture program drop cdomc
program define cdomc, rclass
version 15
_dasp_cdom cdomc `0'
return add
end
