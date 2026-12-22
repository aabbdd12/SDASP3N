*! sjdensity: the joint density of two variables, a surface (DASP 3.10)
*! Conceived and programmed by Dr. Araar Abdelkrim, Universite Laval, Quebec, Canada (2006-2026)
capture program drop sjdensity
program define sjdensity, rclass
version 15
* the estimates of the user (e()) are put aside: given back at the end, unless the command leaves its own; the tables drawn are kept for e()
local _full0 `"`0'"'
tempname _ue
_estimates hold `_ue', restore nullok
global dasp_hold "`_ue'"
_dasp_joint sjdensity `0'
return add
end
