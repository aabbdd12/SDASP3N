* DASP 3.10, user manual, section 4.1: itargetg
* Targeting population groups
*
* Run the lines in their order, one block after the other.
* The data come with DASP. If sysuse does not find them, type once: add_data_examples
* This file saves data in the working folder.


*------------------------------------------------------------------------------
* The same amount for each person
*------------------------------------------------------------------------------
sysuse bkf98I, clear
itargetg exppc, alpha(1) pline(80000) hsize(size) hgroup(zone) ///
         constam(1000) dec(4)


*------------------------------------------------------------------------------
* The same budget for each group
*------------------------------------------------------------------------------
itargetg exppc, alpha(1) pline(80000) hsize(size) hgroup(gse) ///
         constam(1000) cnor(yes) dec(4)


*------------------------------------------------------------------------------
* A transfer in proportion to income
*------------------------------------------------------------------------------
itargetg exppc, alpha(1) pline(80000) hsize(size) hgroup(zone) ///
         type(prop) prop(1) dec(4)


*------------------------------------------------------------------------------
* A range of poverty lines
*------------------------------------------------------------------------------
itargetg exppc, alpha(0) hsize(size) hgroup(zone) ///
         constam(1000) cnor(yes) min(0) max(200000)


*------------------------------------------------------------------------------
* Exercise: Which sector should receive the transfer in Nigeria?
*------------------------------------------------------------------------------
sysuse Nigeria_2004I, clear
* 1 and 2
forvalues a = 0/2 {
   itargetg income, alpha(`a') pline(12000) hsize(hhsize) hgroup(sector) ///
            constam(100) cnor(yes) dec(4)
}
* 3
itargetg income, alpha(0) hsize(hhsize) hgroup(sector) ///
         constam(100) cnor(yes) min(0) max(30000)
