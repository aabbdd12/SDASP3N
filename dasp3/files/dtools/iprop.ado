*! iprop: the proportions of the categories of one or several variables (DASP 3.10)
*! Conceived and programmed by Dr. Araar Abdelkrim, Universite Laval, Quebec, Canada (2006-2026)
capture program drop iprop
program define iprop, eclass
version 15
_dasp_gpick `0'
syntax varlist(min=1 max=5) [, HSize(varname numeric) *]
_dasp_hgnum `varlist'
/* the observations with a missing value are left out, with a warning; the command then runs on the others */
qui _dasp_left `varlist' `hsize', count
if (r(N) > 0) {
	preserve
	_dasp_left `varlist' `hsize'
}
_dasp_mean iprop `varlist', hsize(`hsize') `options' ginds(`_gind')
ereturn local cmdline `"iprop `_full0'"'
end
