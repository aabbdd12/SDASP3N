* DASP 3.10, user manual, section 8.7: dmdafs
* Several dimensions, one by one
*
* Run the lines in their order, one block after the other.
* The data come with DASP. If sysuse does not find them, type once: add_data_examples


*------------------------------------------------------------------------------
* The three dimensions in Cameroon
*------------------------------------------------------------------------------
sysuse imdi_data, clear
svyset psu [pweight=weight], strata(strata)
rename (nsc_hab nsc_etu nsc_san) (housing education health)
dmdafs housing education health, hsize(size) dcut(2) ///
       pl1(1) pl2(1) pl3(1)


*------------------------------------------------------------------------------
* Exercise: Not the same priority in the towns and in the villages
*------------------------------------------------------------------------------
foreach a in 0 1 {
   preserve
   keep if area==`a'
   dmdafs housing education health, hsize(size) dcut(2) ///
          pl1(1) pl2(1) pl3(1) dec(4)
   restore
}
