* DASP 3.10, user manual, section 9.11: diginis
* Inequality by sources, Gini
*
* Run the lines in their order, one block after the other.
* The data come with DASP. If sysuse does not find them, type once: add_data_examples


*------------------------------------------------------------------------------
* Six sources in Nigeria
*------------------------------------------------------------------------------
sysuse Nigeria_2004I, clear
rename (source1-source6) ///
       (employment agriculture fish business remittances other)
diginis employment-other, hsize(hhsize) dec(3)

diginis employment-other, hsize(hhsize) dgra(1)


*------------------------------------------------------------------------------
* Why this concentration index?
*------------------------------------------------------------------------------
diginis employment-other, hsize(hhsize) appr(lay) dste(0) dec(3)


*------------------------------------------------------------------------------
* The same amount for all
*------------------------------------------------------------------------------
generate basic = 5000
diginis employment-other basic, hsize(hhsize) ///
        appr(ara) dste(0) dec(3)


*------------------------------------------------------------------------------
* Exercise: Verify an elasticity
*------------------------------------------------------------------------------
egen total = rowtotal(employment-other)
ineq total, hsize(hhsize) dec(4)
replace agriculture = 1.1*agriculture
egen total2 = rowtotal(employment-other)
ineq total2, hsize(hhsize) dec(4)
