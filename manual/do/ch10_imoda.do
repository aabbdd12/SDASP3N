* DASP 3.10, user manual, section 10.4: imoda
* Overlapping deprivations
*
* Run the lines in their order, one block after the other.
* The data come with DASP. If sysuse does not find them, type once: add_data_examples


*------------------------------------------------------------------------------
* Three dimensions in Cameroon
*------------------------------------------------------------------------------
sysuse imdi_data, clear
corr nsc_hab nsc_etu nsc_san [aw=weight]

imoda nsc_hab nsc_etu nsc_san, hsize(size) pl1(1) pl2(1) pl3(1) ///
      sn1(Housing) sn2(Education) sn3(Health)


*------------------------------------------------------------------------------
* One deprivation without the other
*------------------------------------------------------------------------------
imoda nsc_hab nsc_etu nsc_san, hsize(size) pl1(1) pl2(1) pl3(1) ///
      sn1(Housing) sn2(Education) sn3(Health) detail(1)


*------------------------------------------------------------------------------
* Standard errors and groups
*------------------------------------------------------------------------------
svyset psu [pweight=weight], strata(strata)
imoda nsc_hab nsc_etu nsc_san, hsize(size) hgroup(area) ///
      pl1(1) pl2(1) pl3(1) sn1(Housing) sn2(Education) sn3(Health) dste(1)


*------------------------------------------------------------------------------
* Exercise: Which deprivations come together in Cameroon?
*------------------------------------------------------------------------------
sysuse imdi_data, clear
svyset psu [pweight=weight], strata(strata)
* 1 to 3
imoda nsc_hab nsc_etu nsc_san, hsize(size) hgroup(area) ///
      pl1(1) pl2(1) pl3(1) sn1(Housing) sn2(Education) sn3(Health)
* 4
imoda nsc_hab nsc_etu nsc_san, hsize(size) ///
      pl1(0.8) pl2(0.8) pl3(0.8) sn1(Housing) sn2(Education) sn3(Health)
