* DASP 3.10, user manual, section 12.11: sjdistrub
* Joint distribution function
*
* Run the lines in their order, one block after the other.
* The data come with DASP. If sysuse does not find them, type once: add_data_examples

sysuse can6, clear
sjdistrub X N, min1(0) max1(60000) min2(0) max2(60000) ///
      lab1(Gross income) lab2(Net income)

sjdistrub X N, max1(40000) par1(2) max2(40000) par2(2) ///
      lres(1) dgra(0)


*------------------------------------------------------------------------------
* Are the two variables linked?
*------------------------------------------------------------------------------
sjdistrub X N, max1(40000) par1(2) max2(40000) par2(2) ///
      lres(1) dgra(0) indep(1)
