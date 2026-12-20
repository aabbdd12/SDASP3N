* DASP 3.10, user manual, section 8.12: dsineqs
* Inequality by sources, four indices
*
* Run the lines in their order, one block after the other.
* The data come with DASP. If sysuse does not find them, type once: add_data_examples


*------------------------------------------------------------------------------
* Six sources in Nigeria
*------------------------------------------------------------------------------
sysuse Nigeria_2004I, clear
rename (source1-source6) ///
       (employment agriculture fish business remittances other)
dsineqs employment-other, hsize(hhsize) index(gini) dec(3)


*------------------------------------------------------------------------------
* The mean, or zero?
*------------------------------------------------------------------------------
dsineqs employment-other, hsize(hhsize) method(zero) dec(3)


*------------------------------------------------------------------------------
* Exercise: The very rich
*------------------------------------------------------------------------------
dsineqs employment-other, hsize(hhsize) index(ge) ///
        theta(2) dec(3)
