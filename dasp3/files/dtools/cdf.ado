*! cdf: the cumulative distribution functions (DASP 3.10)
*! Conceived and programmed by Dr. Araar Abdelkrim, Universite Laval, Quebec, Canada (2006-2026)
*  The points are computed in _dasp_kern.mata, by _dasp_dcv; the graph is drawn by _dasp_curve.
capture program drop cdf
program define cdf, rclass
version 15
* the estimates of the user (e()) are put aside, and given back at the end: a curve does not clear them; with xval(), the curve writes its own
tempname _ue
_estimates hold `_ue', restore nullok
global dasp_hold "`_ue'"
* alpha() and type() of the former versions: the curves of the FGT indices are drawn by cfgt
syntax [anything] [, ALpha(real 0) TYPE(string) *]
if (`alpha' != 0) {
	cfgt `anything', alpha(`alpha') type(`type') `options'
	return add
	exit
}
if ("`type'" != "") local 0 `"`anything', `options'"'
_dasp_dcv cdf `0'
return add
end
