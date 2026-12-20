* DASP 3.10, user manual, section 13.3: cpropoorp
* Primal pro-poor curves
*
* Run the lines in their order, one block after the other.
* The data come with DASP. If sysuse does not find them, type once: add_data_examples
* This file saves data in the working folder.


*------------------------------------------------------------------------------
* Burkina Faso: the absolute curve
*------------------------------------------------------------------------------
sysuse bkf94I, clear
save data94, replace
sysuse bkf98I, clear
save data98, replace

cpropoorp exppc exppcz, file1(data94) hsize1(size) ///
      file2(data98) hsize2(size) max(60000)

cpropoorp exppc exppcz, file1(data94) hsize1(size) ///
      file2(data98) hsize2(size) max(60000) partition(6) lres(1) dgra(0)


*------------------------------------------------------------------------------
* Burkina Faso: the relative curve
*------------------------------------------------------------------------------
cpropoorp exppc exppcz, file1(data94) hsize1(size) ///
      file2(data98) hsize2(size) max(60000) app(rel)

cpropoorp exppc exppcz, file1(data94) hsize1(size) ///
      file2(data98) hsize2(size) max(60000) app(rel) partition(6) lres(1) dgra(0)

cpropoorp exppc exppcz, file1(data94) hsize1(size) ///
      file2(data98) hsize2(size) max(60000) app(rel) order(2)
