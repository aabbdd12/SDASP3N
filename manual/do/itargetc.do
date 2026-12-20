* DASP 3.10, user manual, section 4.4: itargetc
* Targeting a source of income
*
* Run the lines in their order, one block after the other.
* The data come with DASP. If sysuse does not find them, type once: add_data_examples
* This file saves data in the working folder.


*------------------------------------------------------------------------------
* Each source grows by 1%
*------------------------------------------------------------------------------
sysuse Nigeria_2004I, clear
rename (source1-source6) ///
       (employment agriculture fish business remittances other)
itargetc income, clist(employment-other) alpha(1) pline(12000) ///
         hsize(hhsize) type(prop) prop(1) dec(5)


*------------------------------------------------------------------------------
* The same budget for each source
*------------------------------------------------------------------------------
itargetc income, clist(employment-other) alpha(1) pline(12000) ///
         hsize(hhsize) type(prop) cnor(yes) constam(100) dec(4)


*------------------------------------------------------------------------------
* The same amount for each person who has the source
*------------------------------------------------------------------------------
itargetc income, clist(employment-other) alpha(1) pline(12000) ///
         hsize(hhsize) cnor(yes) constam(100) dec(4)


*------------------------------------------------------------------------------
* A range of poverty lines
*------------------------------------------------------------------------------
itargetc income, clist(employment-other) alpha(0) hsize(hhsize) ///
         type(prop) cnor(yes) constam(100) min(0) max(30000)


*------------------------------------------------------------------------------
* Exercise: The severity of poverty in Nigeria
*------------------------------------------------------------------------------
sysuse Nigeria_2004I, clear
rename (source1-source6) ///
       (employment agriculture fish business remittances other)
* 1
itargetc income, clist(employment-other) alpha(2) pline(12000) ///
         hsize(hhsize) type(prop) cnor(yes) constam(100) dec(4)
* 2
itargetc income, clist(employment-other) alpha(2) pline(12000) ///
         hsize(hhsize) cnor(yes) constam(100) dec(4)
itargetg income, hgroup(sector) alpha(2) pline(12000) ///
         hsize(hhsize) cnor(yes) constam(100) dec(4)
* 3
itargetc income, clist(employment-other) alpha(1) hsize(hhsize) ///
         type(prop) cnor(yes) constam(100) min(0) max(30000)
