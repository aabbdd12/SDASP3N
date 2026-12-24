*! dimean: the difference between the means of two distributions (DASP 3.10)
*! Conceived and programmed by Dr. Araar Abdelkrim, Universite Laval, Quebec, Canada (2006-2026)
capture program drop dimean
program define dimean, eclass
version 15
_dasp_h1 `0'
_dasp_gpick `0'
if (strpos(`"`0'"', ",") == 0) local 0 `"`0',"'
_dasp_mean dimean `0' ginds(`_gind')
ereturn local cmdline `"dimean `_full0'"'
end
