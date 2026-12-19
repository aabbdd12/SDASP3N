* DASP 3.10, user manual, section 5.4: efgtine
* Inequality, three approaches
*
* Run the lines in their order, one block after the other.
* The data come with DASP. If sysuse does not find them, type once: add_data_examples

sysuse Nigeria_2004I, clear
efgtine income, hsize(hhsize) alpha(1) pline(14897) appr(all) dec(4)


*------------------------------------------------------------------------------
* A change of 10%
*------------------------------------------------------------------------------
efgtine income, hsize(hhsize) alpha(1) pline(14897) appr(all) ///
        est(smelas) perc(10) dec(4)
