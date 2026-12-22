* DASP 3.10, user manual, section 9.15: dpolag
* Polarization by groups
*
* Run the lines in their order, one block after the other.
* The data come with DASP. If sysuse does not find them, type once: add_data_examples


*------------------------------------------------------------------------------
* Towns and villages
*------------------------------------------------------------------------------
sysuse bkf98I, clear
dpolag exppcz, hgroup(zone) hsize(size)


*------------------------------------------------------------------------------
* Seven groups
*------------------------------------------------------------------------------
dpolag exppcz, hgroup(gse) hsize(size) dgra(1)


*------------------------------------------------------------------------------
* Exercise: Four years before
*------------------------------------------------------------------------------
sysuse bkf94I, clear
dpolag exppc, hgroup(zone) hsize(size)
