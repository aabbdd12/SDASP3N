* DASP 3.10, user manual, section 13.2: dimean
* Differences between two means
*
* Run the lines in their order, one block after the other.
* The data come with DASP. If sysuse does not find them, type once: add_data_examples
* This file saves data in the working folder.


*------------------------------------------------------------------------------
* Burkina Faso, 1994 and 1998
*------------------------------------------------------------------------------
sysuse bkf94I, clear
save data94, replace
sysuse bkf98I, clear
save data98, replace
dimean exppc exppcz, file1(data94) hsize1(size) ///
      file2(data98) hsize2(size) test(0)

dimean exppc exppcz, file1(data94) hsize1(size) ///
      file2(data98) hsize2(size) hgroup(gse) dgra(1)
