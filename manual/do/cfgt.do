* DASP 3.10, user manual, section 10.2: cfgt
* Poverty at every line
*
* Run the lines in their order, one block after the other.
* The data come with DASP. If sysuse does not find them, type once: add_data_examples


*------------------------------------------------------------------------------
* How sensitive is poverty to the line?
*------------------------------------------------------------------------------
sysuse bkf94I, clear
cfgt exppc expeq, hsize(size) min(0) max(100000) ///
      subtitle("Burkina Faso, 1994") legend(ring(0) pos(4) cols(1))


*------------------------------------------------------------------------------
* Towns and villages
*------------------------------------------------------------------------------
cfgt exppc, hsize(size) hgroup(zone) min(0) max(100000) ///
      dci(yes) legend(ring(0) pos(4) cols(1))

cfgt exppc, hsize(size) hgroup(zone) min(0) max(100000) ///
      dci(yes) partition(10) lres(1) dgra(0)


*------------------------------------------------------------------------------
* The size of the gap
*------------------------------------------------------------------------------
cfgt exppc, hsize(size) hgroup(zone) min(0) max(100000) ///
      dif(c1) legend(ring(0) pos(1) cols(1))
cfgt exppc, hsize(size) hgroup(zone) alpha(1) min(0) ///
      max(100000) dif(c1) legend(ring(0) pos(1) cols(1))


*------------------------------------------------------------------------------
* Exercise: Men and women, at every line
*------------------------------------------------------------------------------
cfgt exppc, hsize(size) hgroup(sex) min(0) max(100000) ///
      dci(yes) partition(5) lres(1)
