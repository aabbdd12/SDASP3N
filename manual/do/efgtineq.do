* DASP 3.10, user manual, section 5.3: efgtineq
* Inequality
*
* Run the lines in their order, one block after the other.
* The data come with DASP. If sysuse does not find them, type once: add_data_examples


*------------------------------------------------------------------------------
* The six zones
*------------------------------------------------------------------------------
sysuse Nigeria_2004I, clear
efgtineq income, hsize(hhsize) alpha(0) pline(14897) ///
         hgroup(zone) dec(4)


*------------------------------------------------------------------------------
* Exercise: Growth against inequality, with a higher line
*------------------------------------------------------------------------------
efgtgr income, hsize(hhsize) alpha(1) pline(50000) dec(4)
efgtineq income, hsize(hhsize) alpha(1) pline(50000) dec(4)
