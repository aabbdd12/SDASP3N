* DASP 3.10, user manual, section 10.4: clorenz
* Lorenz and concentration curves
*
* Run the lines in their order, one block after the other.
* The data come with DASP. If sysuse does not find them, type once: add_data_examples


*------------------------------------------------------------------------------
* How much do taxes and transfers reduce inequality?
*------------------------------------------------------------------------------
sysuse can6, clear
clorenz X N, legend(ring(0) pos(11) cols(1))

clorenz X N, partition(10) lres(1) dgra(0)


*------------------------------------------------------------------------------
* Who pays the tax, and who receives the benefits?
*------------------------------------------------------------------------------
clorenz X T B1 B2 B3, rank(X)

clorenz X T B1 B2 B3, rank(X) partition(10) lres(1) dgra(0)


*------------------------------------------------------------------------------
* Groups
*------------------------------------------------------------------------------
sysuse bkf94I, clear
clorenz exppc, hsize(size) hgroup(zone) pop(yes) ///
      legend(ring(0) pos(11) cols(1))
clorenz exppc, hsize(size) hgroup(zone) pop(yes) dif(ds) ///
      legend(ring(0) pos(6) cols(1))


*------------------------------------------------------------------------------
* Equal, or rich?
*------------------------------------------------------------------------------
clorenz exppc, hsize(size) hgroup(zone) pop(yes) type(gen) ///
      legend(ring(0) pos(11) cols(1))
