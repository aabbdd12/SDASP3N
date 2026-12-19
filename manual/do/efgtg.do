* DASP 3.10, user manual, section 5.5: efgtg
* Inequality within and between groups
*
* Run the lines in their order, one block after the other.
* The data come with DASP. If sysuse does not find them, type once: add_data_examples


*------------------------------------------------------------------------------
* The six zones of Nigeria
*------------------------------------------------------------------------------
sysuse Nigeria_2004I, clear
efgtg income, hsize(hhsize) alpha(0) pline(14897) hgroup(zone) dec(5)


*------------------------------------------------------------------------------
* Exercise: The level of education
*------------------------------------------------------------------------------
* 1 and 2
efgtg income, hsize(hhsize) alpha(0) pline(14897) hgroup(education) dec(5)
imean income, hsize(hhsize) hgroup(education)
* 3
efgtg income, hsize(hhsize) alpha(1) pline(14897) hgroup(education) dec(5)
efgtg income, hsize(hhsize) alpha(1) pline(14897) hgroup(education) ///
      rho(4) dec(5)
