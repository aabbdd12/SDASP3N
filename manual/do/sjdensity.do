* DASP 3.10, user manual, section 12.10: sjdensity
* Joint density
*
* Run the lines in their order, one block after the other.
* The data come with DASP. If sysuse does not find them, type once: add_data_examples
* This file saves data in the working folder.


*------------------------------------------------------------------------------
* Gross and net incomes in Canada
*------------------------------------------------------------------------------
sysuse can6, clear
sjdensity X N, min1(0) max1(60000) min2(0) max2(60000) ///
      lab1(Gross income) lab2(Net income)
