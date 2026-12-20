* DASP 3.10, user manual, section 5.2: efgtgro
* Growth, four approaches
*
* Run the lines in their order, one block after the other.
* The data come with DASP. If sysuse does not find them, type once: add_data_examples
* This file saves data in the working folder.


*------------------------------------------------------------------------------
* The poverty gap
*------------------------------------------------------------------------------
sysuse Nigeria_2004I, clear
efgtgro income, hsize(hhsize) alpha(1) pline(14897) appr(all) dec(4)


*------------------------------------------------------------------------------
* The headcount, and the round incomes
*------------------------------------------------------------------------------
efgtgro income, hsize(hhsize) alpha(0) pline(14897) appr(all) dec(4)


*------------------------------------------------------------------------------
* A large growth
*------------------------------------------------------------------------------
efgtgro income, hsize(hhsize) alpha(1) pline(14897) appr(all) ///
        est(smelas) perc(20) dec(4)

efgtgro income, hsize(hhsize) alpha(1) pline(14897) appr(all) ///
        est(smelas) min(0) max(100)
