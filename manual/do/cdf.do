* DASP 3.10, user manual, section 12.6: cdf
* Distribution functions
*
* Run the lines in their order, one block after the other.
* The data come with DASP. If sysuse does not find them, type once: add_data_examples
* This file saves data in the working folder.

sysuse bkf94I, clear
cdf exppc, hsize(size) hgroup(zone) max(200000) ///
      partition(all) xline(41099, lpattern(dash) lcolor(gs8))

cdf exppc, hsize(size) hgroup(zone) max(82198) ///
      partition(2) lres(1) dgra(0)


*------------------------------------------------------------------------------
* The confidence intervals
*------------------------------------------------------------------------------
cdf exppc, hsize(size) hgroup(zone) max(200000) dci(yes)
