
cd "C:\pep-school\pep-school-june-2012\exercises\data\"
use cam_2001_education.dta, replace   
mca dpub_prim dpri_prim tpub_prim tpri_prim rai1_2 s03q2 s03q3 [fw=isw], method(indicator)   
cap drop sc_educ
predict sc_educ, dim(1)
replace sc_educ=-sc_educ

sum sc_educ [aw=isw]
cap drop nsc_educ
qui gen nsc_educ=(sc_educ-`r(min)')/(r(mean)-`r(min)')
sum nsc_educ [aw=isw]
cdensity nsc_educ , hg(area) hs(size)
