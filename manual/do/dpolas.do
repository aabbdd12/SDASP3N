* DASP 3.10, user manual, section 8.16: dpolas
* Polarization by sources
*
* Run the lines in their order, one block after the other.
* The data come with DASP. If sysuse does not find them, type once: add_data_examples


*------------------------------------------------------------------------------
* Six sources in Nigeria
*------------------------------------------------------------------------------
sysuse Nigeria_2004I, clear
rename (source1-source6) ///
       (employment agriculture fish business remittances other)
dpolas employment-other, hsize(hhsize) dec(3)


*------------------------------------------------------------------------------
* Exercise: Read the table again
*------------------------------------------------------------------------------
dpolas employment-other, hsize(hhsize) alpha(1) dec(3)
