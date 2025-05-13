
cd "C:\pep-school\pep-school-june-2012\exercises\data\"
use cam_2001_housing.dta, replace  
mca s07q2 s07q4 s07q5 s07q6 s07q7  s07q8 s07q9 s07q10 s07q11 s07q12 s07q13 [fweight = isw], method(indicator)  
foreach var of varlist s07q2 s07q4 s07q5 s07q6 s07q7  s07q8 s07q9 s07q10 s07q11 s07q12 s07q13 {
mcaprojection `var',  dim(1)
more
}
cap drop sc_housing
predict sc_housing, dim(1)
cdensity sc_housing , hg(area) hs(size)
sum sc_housing [aw=isw]
cap drop nsc_housing
qui gen nsc_housing=(sc_housing-`r(min)')/(r(mean)-`r(min)')
sum nsc_housing [aw=isw]

