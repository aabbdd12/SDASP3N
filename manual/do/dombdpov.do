* DASP 3.10, user manual, section 12.3: dombdpov
* Poverty dominance with two dimensions
*
* Run the lines in their order, one block after the other.
* The data come with DASP. If sysuse does not find them, type once: add_data_examples
* This file saves data in the working folder.


*------------------------------------------------------------------------------
* The data
*------------------------------------------------------------------------------
sysuse columbia95I, clear
count if haz > 90
save colombia, replace
sysuse dominican_republic95I, clear
count if haz > 90
save dominican, replace


*------------------------------------------------------------------------------
* Colombia and the Dominican Republic
*------------------------------------------------------------------------------
dombdpov haz sprob haz sprob, ///
      file1(colombia) cond1(haz<90) file2(dominican) cond2(haz<90) ///
      min1(-3) max1(6) min2(0.8) max2(1) ///
      lab1("Height-for-age") lab2("Survival probability")

dombdpov haz sprob haz sprob, ///
      file1(colombia) cond1(haz<90) file2(dominican) cond2(haz<90) ///
      min1(-3) max1(6) min2(0.8) max2(0.98) dgra(0)
