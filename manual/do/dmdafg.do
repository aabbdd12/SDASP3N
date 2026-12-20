* DASP 3.10, user manual, section 8.6: dmdafg
* Several dimensions, by groups
*
* Run the lines in their order, one block after the other.
* The data come with DASP. If sysuse does not find them, type once: add_data_examples


*------------------------------------------------------------------------------
* Towns and villages in Cameroon
*------------------------------------------------------------------------------
sysuse imdi_data, clear
svyset psu [pweight=weight], strata(strata)
rename (nsc_hab nsc_etu nsc_san) (housing education health)
dmdafg housing education health, hsize(size) hgroup(area) ///
       dcut(2) pl1(1) pl2(1) pl3(1)


*------------------------------------------------------------------------------
* Exercise: If housing counts double
*------------------------------------------------------------------------------
dmdafg housing education health, hsize(size) hgroup(area) ///
       dcut(2) pl1(1) pl2(1) pl3(1) w1(2) dec(4)
