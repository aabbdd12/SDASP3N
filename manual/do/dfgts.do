* DASP 3.10, user manual, section 8.3: dfgts
* Poverty by sources of income
*
* Run the lines in their order, one block after the other.
* The data come with DASP. If sysuse does not find them, type once: add_data_examples


*------------------------------------------------------------------------------
* Six sources of income in Nigeria
*------------------------------------------------------------------------------
sysuse Nigeria_2004I, clear
rename (source1-source6) ///
       (employment agriculture fish business remittances other)
dfgts employment-other, hsize(hhsize) alpha(0) pline(15000)

dfgts employment-other, hsize(hhsize) alpha(0) pline(15000) dgra(5)


*------------------------------------------------------------------------------
* Alone, or after the others
*------------------------------------------------------------------------------
dfgts employment-other, hsize(hhsize) alpha(0) pline(15000) dste(0)


*------------------------------------------------------------------------------
* Exercise: Two sectors, two ways of living
*------------------------------------------------------------------------------
sysuse Nigeria_2004I, clear
rename (source1-source6) ///
       (employment agriculture fish business remittances other)
foreach s in 1 2 {
   preserve
   keep if sector==`s'
   dfgts employment-other, hsize(hhsize) alpha(1) pline(15000) dec(4)
   restore
}
