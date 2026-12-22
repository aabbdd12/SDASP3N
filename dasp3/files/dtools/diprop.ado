*! diprop: the difference between the proportions of two distributions (DASP 3.10)
*! Conceived and programmed by Dr. Araar Abdelkrim, Universite Laval, Quebec, Canada (2006-2026)
capture program drop diprop
program define diprop, eclass
version 15
_dasp_gpick `0'
if (strpos(`"`0'"', ",") == 0) local 0 `"`0',"'
_dasp_mean diprop `0' ginds(`_gind')
ereturn local cmdline `"diprop `_full0'"'
end
