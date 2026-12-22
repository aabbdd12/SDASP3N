* DASP 3.10, user manual, section 9.5: dfgtg2d
* Change by groups
*
* Run the lines in their order, one block after the other.
* The data come with DASP. If sysuse does not find them, type once: add_data_examples
* This file saves data in the working folder.


*------------------------------------------------------------------------------
* Seven groups in Burkina Faso
*------------------------------------------------------------------------------
sysuse bkf94I, clear
save data94, replace
sysuse bkf98I, clear
save data98, replace
dfgtg2d exppc exppcz, file1(data94) file2(data98) ///
        hsize1(size) hsize2(size) hgroup(gse) alpha(0) ///
        pline(41099) ref(0) dec(4)


*------------------------------------------------------------------------------
* Towns and villages
*------------------------------------------------------------------------------
dfgtg2d exppc exppcz, file1(data94) file2(data98) ///
        hsize1(size) hsize2(size) hgroup(zone) alpha(0) ///
        pline(41099) ref(0) dec(4)


*------------------------------------------------------------------------------
* Exercise: Men and women, from 1994 to 1998
*------------------------------------------------------------------------------
dfgtg2d exppc exppcz, file1(data94) file2(data98) ///
        hsize1(size) hsize2(size) hgroup(sex) alpha(1) ///
        pline(41099) ref(0) dec(5)
