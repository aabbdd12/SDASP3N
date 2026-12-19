* DASP 3.10, user manual, section 5.6: efgtc
* Inequality of the sources of income
*
* Run the lines in their order, one block after the other.
* The data come with DASP. If sysuse does not find them, type once: add_data_examples


*------------------------------------------------------------------------------
* Six sources of income
*------------------------------------------------------------------------------
sysuse Nigeria_2004I, clear
rename (source1-source6) ///
       (employment agriculture fish business remittances other)
efgtc employment-other, tot(income) hsize(hhsize) alpha(0) ///
      pline(14897) dec(5)


*------------------------------------------------------------------------------
* Only the persons who have the source
*------------------------------------------------------------------------------
efgtc employment-other, tot(income) hsize(hhsize) alpha(0) ///
      pline(14897) appr(trn) dec(5)


*------------------------------------------------------------------------------
* Exercise: One dollar a day
*------------------------------------------------------------------------------
efgtc employment-other, tot(income) hsize(hhsize) alpha(0) ///
      pline(50000) dec(5)
