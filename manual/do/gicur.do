* DASP 3.10, user manual, section 14.2: gicur
* The growth incidence curve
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

gicur exppc exppcz, file1(data94) hsize1(size) ///
      file2(data98) hsize2(size)

gicur exppc exppcz, file1(data94) hsize1(size) ///
      file2(data98) hsize2(size) min(0.05) max(0.95)

gicur exppc exppcz, file1(data94) hsize1(size) ///
      file2(data98) hsize2(size) partition(10) lres(1) dgra(0)
