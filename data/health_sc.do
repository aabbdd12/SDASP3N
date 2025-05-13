cd "C:\pep-school\pep-school-june-2012\exercises\data\"
use cam_2001_health.dta, replace  
mca   dhealth_center thealth_center rai1_6 s02q5 s02q7 s02q10   [fw=isw], method(indicator) 
cap drop sc_health
predict sc_health, dim(1)

sum sc_health [aw=isw]
cap drop nsc_health
qui gen nsc_health=(sc_health-`r(min)')/(r(mean)-`r(min)')
sum nsc_health [aw=isw]  
cdensity nsc_health , hg(area) hs(size)

