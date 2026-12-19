* DASP 3.10, user manual, section 5.1: efgtgr
* Growth
*
* Run the lines in their order, one block after the other.
* The data come with DASP. If sysuse does not find them, type once: add_data_examples


*------------------------------------------------------------------------------
* The headcount of Nigeria
*------------------------------------------------------------------------------
sysuse Nigeria_2004I, clear
efgtgr income, hsize(hhsize) alpha(0) pline(14897) ///
       hgroup(zone) dec(4)


*------------------------------------------------------------------------------
* Where should the growth take place?
*------------------------------------------------------------------------------
efgtgr income, hsize(hhsize) alpha(0) pline(14897) ///
       hgroup(zone) growth(pop) dec(4)


*------------------------------------------------------------------------------
* Exercise: A higher line
*------------------------------------------------------------------------------
* 1 and 3
efgtgr income, hsize(hhsize) alpha(0) pline(50000) hgroup(sector) dec(4)
efgtgr income, hsize(hhsize) alpha(1) pline(50000) hgroup(sector) dec(4)
efgtgr income, hsize(hhsize) alpha(2) pline(50000) hgroup(sector) dec(4)
