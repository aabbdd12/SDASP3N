* DASP 3.10, user manual, chapter 1
* Getting started
*
* Run the lines in their order, one block after the other.
* The data come with DASP. If sysuse does not find them, type once: add_data_examples
* This file saves data in the working folder.


*------------------------------------------------------------------------------
* Prepare a data file
*------------------------------------------------------------------------------
sysuse bkf94, clear
label variable exppc  "Total household expenditures per capita"
label variable gse    "Socio-economic group of the household head"
label variable zone   "Residential area"
label define lvzone 1 "Rural" 2 "Urban"
label values zone lvzone
label define lvgse 1 "Wage-earner (public sector)" ///
   2 "Wage-earner (private sector)" 3 "Artisan or trader" ///
   4 "Other type of earner" 5 "Crop farmer" 6 "Subsistence farmer" ///
   7 "Inactive"
label values gse lvgse

svyset psu [pweight=weight], strata(strata)

svydescribe

save survey94, replace


*------------------------------------------------------------------------------
* Why the design matters
*------------------------------------------------------------------------------
svyset, clear
ipov exppc, hsize(size) pline(41099)
svyset [pweight=weight]
ipov exppc, hsize(size) pline(41099)
svyset psu [pweight=weight]
ipov exppc, hsize(size) pline(41099)
svyset psu [pweight=weight], strata(strata)
ipov exppc, hsize(size) pline(41099)


*------------------------------------------------------------------------------
* Persons or households?
*------------------------------------------------------------------------------
ipov exppc, pline(41099)


*------------------------------------------------------------------------------
* Missing values
*------------------------------------------------------------------------------
use survey94, clear
replace exppc = . in 1/100
ipov exppc, hsize(size) pline(41099)


*------------------------------------------------------------------------------
* Three ways to run a command
*------------------------------------------------------------------------------
* Poverty in Burkina Faso, 1994
use survey94, clear
ipov exppc, hsize(size) pline(41099)                 // the country
ipov exppc, hsize(size) pline(41099) hgroup(zone)    // rural and urban areas


*------------------------------------------------------------------------------
* One or two distributions
*------------------------------------------------------------------------------
sysuse bkf98I, clear
save survey98, replace
* two files
dimean exppc exppcz, file1(survey94) hsize1(size) ///
                      file2(survey98) hsize2(size)
* the first one in memory
use survey94, clear
dimean exppc exppcz, hsize1(size) file2(survey98) hsize2(size)
* the second one in a frame
frame create y98
frame y98: use survey98
dimean exppc exppcz, hsize1(size) file2(y98) hsize2(size)


*------------------------------------------------------------------------------
* Two parts of one file
*------------------------------------------------------------------------------
dimean exppc exppc, hsize1(size) cond1(sex==1) ///
                     hsize2(size) cond2(sex==2)


*------------------------------------------------------------------------------
* The same households, or other ones?
*------------------------------------------------------------------------------
* expenditures per person and per adult equivalent, the same households
dimean exppc expeq, hsize1(size) hsize2(size)
* the same data, under another name
save copy94, replace
dimean exppc expeq, file1(survey94) hsize1(size) file2(copy94) hsize2(size)


*------------------------------------------------------------------------------
* Save the results
*------------------------------------------------------------------------------
ipov exppc, hsize(size) hgroup(zone) pline(41099) ///
      xfil(poverty) xshe(Headcount)
ipov exppc, hsize(size) hgroup(zone) pline(41099) alpha(1) ///
      xfil(poverty) xshe(Gap) modrep(modify)

cfgt exppc, hsize(size) hgroup(zone) min(0) max(100000) ///
      sres(curves) sgra(curves) egra(curves.pdf)


*------------------------------------------------------------------------------
* Exercise: The first steps with a survey
*------------------------------------------------------------------------------
sysuse bkf94, clear
* 1
svyset psu [pweight=weight], strata(strata)
svydescribe
* 2
imean exppc, hsize(size) dec(0)
* 3
imean exppc, dec(0)
* 4
svyset, clear
imean exppc, hsize(size) dec(0)
