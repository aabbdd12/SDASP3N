* DASP 3.10, user manual, section 8.2: dipola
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
dipola exppc exppcz, file1(data94) file2(data98) ///
       hsize1(size) hsize2(size) index(fw) dec(4)


*------------------------------------------------------------------------------
* By area, and with the other index
*------------------------------------------------------------------------------
dipola exppc exppcz, file1(data94) file2(data98) ///
       hsize1(size) hsize2(size) index(fw) ///
       cond1(zone==2) cond2(zone==2)


*------------------------------------------------------------------------------
* Two groups of one survey, and a test
*------------------------------------------------------------------------------
sysuse bkf98I, clear
dipola exppc exppc, hsize1(size) cond1(sex==1) ///
       hsize2(size) cond2(sex==2) index(fw) test(0) dec(4)


*------------------------------------------------------------------------------
* Exercise: Do taxes and transfers make the middle class larger in Canada?
*------------------------------------------------------------------------------
sysuse can6, clear
dipola X N, index(fw)                       // 1
dipola X N                                  // 2
ipola X, index(egr) ng(3)                   // 3
ipola N, index(egr) ng(3)
