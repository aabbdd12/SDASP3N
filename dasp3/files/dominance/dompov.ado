*! dompov: poverty dominance: the poverty lines at which the ranking of two distributions changes (DASP 3.10)
*! Conceived and programmed by Dr. Araar Abdelkrim, Universite Laval, Quebec, Canada (2006-2026)
*  Based on Araar (2006). The computations are in _dasp_kern.mata (_dk_dompov), the table in _dasp_dom.
capture program drop dompov
program define dompov, rclass
version 15
* the estimates of the user (e()) are put aside: given back at the end, unless the command leaves its own; the tables drawn are kept for e()
local _full0 `"`0'"'
tempname _ue
_estimates hold `_ue', restore nullok
global dasp_hold "`_ue'"
_dasp_dom dompov `0'
return add
end
