* DASP 3.10, user manual, section 10.3: dicfgt
* The difference between two FGT curves
*
* Run the lines in their order, one block after the other.
* The data come with DASP. If sysuse does not find them, type once: add_data_examples
* This file saves data in the working folder.


*------------------------------------------------------------------------------
* Has poverty increased between 1994 and 1998?
*------------------------------------------------------------------------------
sysuse bkf94I, clear
save data94, replace
sysuse bkf98I, clear
save data98, replace
dicfgt exppc exppcz, file1(data94) file2(data98) ///
      hsize1(size) hsize2(size) alpha(0) min(0) max(100000) ///
      legend(ring(0) pos(11) cols(1))

dicfgt exppc exppcz, file1(data94) file2(data98) ///
      hsize1(size) hsize2(size) alpha(0) min(0) max(100000) ///
      partition(10) lres(1) dgra(0)


*------------------------------------------------------------------------------
* One part of the population
*------------------------------------------------------------------------------
dicfgt exppc exppcz, file1(data94) file2(data98) ///
      hsize1(size) hsize2(size) cond1(zone==2) cond2(zone==2) ///
      alpha(0) min(0) max(100000) ///
      partition(10) lres(1) dgra(0)
