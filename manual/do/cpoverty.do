* DASP 3.10, user manual, section 10.6: cpoverty
* The curves of the poverty gaps
*
* Run the lines in their order, one block after the other.
* The data come with DASP. If sysuse does not find them, type once: add_data_examples


*------------------------------------------------------------------------------
* Towns and villages, again
*------------------------------------------------------------------------------
sysuse bkf94I, clear
cpoverty exppc, hsize(size) hgroup(zone) pline(41099) ///
      legend(ring(0) pos(1) cols(1))
cpoverty exppc, hsize(size) hgroup(zone) pline(41099) ///
      curve(cpg) legend(ring(0) pos(3) cols(1))

cpoverty exppc, hsize(size) hgroup(zone) pline(41099) ///
      curve(cpg) partition(10) lres(1) dgra(0)


*------------------------------------------------------------------------------
* Values at given ranks, with their standard errors
*------------------------------------------------------------------------------
cpoverty exppc, hsize(size) hgroup(zone) pline(41099) ///
      curve(cpg) xval(0.2 1)


*------------------------------------------------------------------------------
* Exercise: The gaps of men and women
*------------------------------------------------------------------------------
cpoverty exppc, hsize(size) hgroup(sex) pline(41099) ///
      curve(cpg) partition(10) lres(1)
