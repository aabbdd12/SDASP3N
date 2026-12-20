*! sjdensity: the joint density of two variables, a surface (DASP 3.10)
*! Conceived and programmed by Dr. Araar Abdelkrim, Universite Laval, Quebec, Canada (2006-2026)
capture program drop sjdensity
program define sjdensity, rclass
version 15
_dasp_joint sjdensity `0'
return add
end
