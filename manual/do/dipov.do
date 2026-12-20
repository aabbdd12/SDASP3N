* DASP 3.10, user manual, section 3.2: dipov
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
dipov exppc exppcz, file1(data94) file2(data98) ///
      hsize1(size) hsize2(size) pline1(41099) pline2(41099)


*------------------------------------------------------------------------------
* By group
*------------------------------------------------------------------------------
dipov exppc exppcz, file1(data94) file2(data98) ///
      hsize1(size) hsize2(size) pline1(41099) pline2(41099) ///
      hgroup(zone sex)

dipov exppc exppcz, file1(data94) file2(data98) ///
      hsize1(size) hsize2(size) pline1(41099) pline2(41099) ///
      hgroup(zone sex) dgra(1)


*------------------------------------------------------------------------------
* Test a difference
*------------------------------------------------------------------------------
dipov exppc exppcz, file1(data94) file2(data98) ///
      hsize1(size) hsize2(size) pline1(41099) pline2(41099) ///
      cond1(zone==2) cond2(zone==2) test(0)


*------------------------------------------------------------------------------
* One sample: before and after
*------------------------------------------------------------------------------
use data94, clear
generate after = exppc + 1000
dipov exppc after, hsize1(size) hsize2(size) pline1(41099) pline2(41099)


*------------------------------------------------------------------------------
* Where the data come from
*------------------------------------------------------------------------------
frame create y94
frame y94: sysuse bkf94I
frame create y98
frame y98: sysuse bkf98I
dipov exppc exppcz, file1(y94) file2(y98) ///
      hsize1(size) hsize2(size) pline1(41099) pline2(41099)

use data94, clear
dipov exppc exppc, hsize1(size) hsize2(size) ///
      cond1(sex==1) cond2(sex==2) pline1(41099) pline2(41099)


*------------------------------------------------------------------------------
* The lines and the indices
*------------------------------------------------------------------------------
dipov exppc exppcz, file1(data94) file2(data98) ///
      hsize1(size) hsize2(size) opl1(median) prop1(60) opl2(median) prop2(60)


*------------------------------------------------------------------------------
* Exercise: Did poverty change in Burkina Faso between 1994 and 1998?
*------------------------------------------------------------------------------
* the two surveys, in the working folder
sysuse bkf94I, clear
save data94, replace
sysuse bkf98I, clear
save data98, replace
* 1
dipov exppc exppcz, file1(data94) file2(data98) ///
      hsize1(size) hsize2(size) pline1(41099) pline2(41099) ///
      hgroup(zone)
* 2
dipov exppc exppcz, file1(data94) file2(data98) ///
      hsize1(size) hsize2(size) pline1(41099) pline2(41099) ///
      cond1(zone==2 & sex==1) cond2(zone==2 & sex==1) test(0)
* 3: two variables of one file, the data in memory
use data94, clear
generate after2 = exppc + 5000*(zone==1)
dipov exppc after2, hsize1(size) hsize2(size) ///
      pline1(41099) pline2(41099)
