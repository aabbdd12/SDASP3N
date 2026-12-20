* DASP 3.10, user manual, section 8.4: dfgtgr
* Growth and redistribution
*
* Run the lines in their order, one block after the other.
* The data come with DASP. If sysuse does not find them, type once: add_data_examples
* This file saves data in the working folder.


*------------------------------------------------------------------------------
* Burkina Faso, from 1994 to 1998
*------------------------------------------------------------------------------
sysuse bkf94I, clear
save data94, replace
sysuse bkf98I, clear
save data98, replace
dfgtgr exppc exppcz, file1(data94) file2(data98) ///
       hsize1(size) hsize2(size) alpha(0) pline(41099) dec(4)


*------------------------------------------------------------------------------
* Towns and villages
*------------------------------------------------------------------------------
dfgtgr exppc exppcz, file1(data94) file2(data98) ///
       hsize1(size) hsize2(size) alpha(0) pline(41099) dec(4) ///
       cond1(zone==2) cond2(zone==2) dgra(1)


*------------------------------------------------------------------------------
* Exercise: What do taxes and transfers do in Canada?
*------------------------------------------------------------------------------
sysuse can6, clear
dfgtgr X N, alpha(0) pline(5000) dec(4)
