*! sjdistrub: the joint distribution function of two variables, a surface (DASP 3.10)
*! Conceived and programmed by Dr. Araar Abdelkrim, Universite Laval, Quebec, Canada (2006-2026)
capture program drop sjdistrub
program define sjdistrub, rclass
version 15
_dasp_joint sjdistrub `0'
return add
end
