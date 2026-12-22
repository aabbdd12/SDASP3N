* DASP 3.10, user manual, section 7.2: dineq
* The difference between two distributions
*
* Run the lines in their order, one block after the other.
* The data come with DASP. If sysuse does not find them, type once: add_data_examples
* This file saves data in the working folder.


*------------------------------------------------------------------------------
* Two surveys
*------------------------------------------------------------------------------
sysuse bkf94I, clear
save data94, replace
sysuse bkf98I, clear
save data98, replace
dineq exppc exppcz, file1(data94) file2(data98) ///
      hsize1(size) hsize2(size)


*------------------------------------------------------------------------------
* By group
*------------------------------------------------------------------------------
dineq exppc exppcz, file1(data94) file2(data98) ///
      hsize1(size) hsize2(size) hgroup(zone)


*------------------------------------------------------------------------------
* One sample: before and after taxes
*------------------------------------------------------------------------------
sysuse can6, clear
dineq X N

dineq X N, index(conc) rank1(X) rank2(X)
dineq N N, index(conc) rank1(X) rank2(N)


*------------------------------------------------------------------------------
* Two groups of one survey, and a test
*------------------------------------------------------------------------------
sysuse bkf98I, clear
dineq exppc exppc, hsize1(size) cond1(sex==1) ///
      hsize2(size) cond2(sex==2) index(entropy) theta(0) test(0)


*------------------------------------------------------------------------------
* Exercise: How much did inequality change in Burkina Faso between 1994 and 1998?
*------------------------------------------------------------------------------
dineq expeq expeqz, file1(data94) file2(data98) ///
      hsize1(size) hsize2(size) test(0)                 // 1
dineq expeq expeqz, file1(data94) file2(data98) ///
      hsize1(size) hsize2(size) index(qr) p1(0.9) p2(0.1)   // 2
