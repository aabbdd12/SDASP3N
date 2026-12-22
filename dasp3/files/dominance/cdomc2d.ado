*! cdomc2d: the difference, or the ratio, between the consumption dominance curves of two goods (DASP 3.10)
*! Conceived and programmed by Dr. Araar Abdelkrim, Universite Laval, Quebec, Canada (2006-2026)
*  The estimates are computed in _dasp_kern.mata (_dk_svcd), by _dasp_cdom; the graph is drawn by _dasp_curve.
capture program drop cdomc2d
program define cdomc2d, rclass
version 15
* the estimates of the user (e()) are put aside: given back at the end, unless the command leaves its own; the tables drawn are kept for e()
local _full0 `"`0'"'
tempname _ue
_estimates hold `_ue', restore nullok
global dasp_hold "`_ue'"
_dasp_cdom cdomc2d `0'
return add
end
