* DASP 3.10, user manual, section 10.5: diclorenz
* The difference between two Lorenz curves
*
* Run the lines in their order, one block after the other.
* The data come with DASP. If sysuse does not find them, type once: add_data_examples
* This file saves data in the working folder.


*------------------------------------------------------------------------------
* The redistribution in Canada
*------------------------------------------------------------------------------
sysuse can6, clear
diclorenz X N, partition(10) lres(1) dgra(0)
diclorenz X N, legend(ring(0) pos(6) cols(1))


*------------------------------------------------------------------------------
* Has inequality changed in Burkina Faso?
*------------------------------------------------------------------------------
sysuse bkf94I, clear
save data94, replace
sysuse bkf98I, clear
save data98, replace
diclorenz exppc exppcz, file1(data94) file2(data98) ///
      hsize1(size) hsize2(size) legend(ring(0) pos(7) cols(1))
diclorenz exppc exppcz, file1(data94) file2(data98) ///
      hsize1(size) hsize2(size) type(gen) ///
      legend(ring(0) pos(7) cols(1))


*------------------------------------------------------------------------------
* Is the tax progressive?
*------------------------------------------------------------------------------
sysuse can6, clear
diclorenz X T, rank2(X) partition(5) lres(1) dgra(0)
