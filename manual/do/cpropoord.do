* DASP 3.10, user manual, section 13.4: cpropoord
* Dual pro-poor curves
*
* Run the lines in their order, one block after the other.
* The data come with DASP. If sysuse does not find them, type once: add_data_examples
* This file saves data in the working folder.


*------------------------------------------------------------------------------
* Burkina Faso: the quantiles
*------------------------------------------------------------------------------
sysuse bkf94I, clear
save data94, replace
sysuse bkf98I, clear
save data98, replace

cpropoord exppc exppcz, file1(data94) hsize1(size) ///
      file2(data98) hsize2(size) crv(1) max(0.9)
cpropoord exppc exppcz, file1(data94) hsize1(size) ///
      file2(data98) hsize2(size) crv(3) max(0.9)

cpropoord exppc exppcz, file1(data94) hsize1(size) ///
      file2(data98) hsize2(size) crv(3) max(0.9) partition(9) lres(1) dgra(0)


*------------------------------------------------------------------------------
* Burkina Faso: the generalised Lorenz curves
*------------------------------------------------------------------------------
cpropoord exppc exppcz, file1(data94) hsize1(size) ///
      file2(data98) hsize2(size) crv(4)
cpropoord exppc exppcz, file1(data94) hsize1(size) ///
      file2(data98) hsize2(size) crv(6)

cpropoord exppc exppcz, file1(data94) hsize1(size) ///
      file2(data98) hsize2(size) crv(6) partition(10) lres(1) dgra(0)


*------------------------------------------------------------------------------
* The same households: non-anonymous curves
*------------------------------------------------------------------------------
sysuse china_rur, clear
svyset

gicur pccon91 pccon01, hsize1(hs) hsize2(hs) min(0.02) max(0.98)
cpropoord pccon91 pccon01, hsize1(hs) hsize2(hs) crv(2) ///
      nona(initial) min(0.02) max(0.98)

cpropoord pccon91 pccon01, hsize1(hs) hsize2(hs) crv(2) ///
      nona(initial) partition(10) lres(1) dgra(0)
