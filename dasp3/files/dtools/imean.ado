*! imean: the mean of one or several variables, or of one variable by groups (DASP 3.10)
*! Conceived and programmed by Dr. Araar Abdelkrim, Universite Laval, Quebec, Canada (2006-2026)
capture program drop imean
program define imean, eclass
version 15
_dasp_gpick `0'
syntax varlist(min=1 numeric) [, HSize(varname numeric) HGroup(varlist) *]
/* the observations with a missing value are left out, with a warning; the command then runs on the others */
qui _dasp_left `varlist' `hsize' `hgroup', count
if (r(N) > 0) {
	preserve
	_dasp_left `varlist' `hsize' `hgroup'
}
_dasp_mean imean `varlist', hsize(`hsize') hgroup(`hgroup') `options' ginds(`_gind')
ereturn local cmdline `"imean `_full0'"'
end
