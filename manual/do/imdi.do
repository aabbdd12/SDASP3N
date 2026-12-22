* DASP 3.10, user manual, section 7.3: imdi
* Inequality in several dimensions
*
* Run the lines in their order, one block after the other.
* The data come with DASP. If sysuse does not find them, type once: add_data_examples


*------------------------------------------------------------------------------
* Three dimensions in Cameroon
*------------------------------------------------------------------------------
sysuse imdi_data, clear
imdi nsc_hab nsc_etu nsc_san, hsize(size)


*------------------------------------------------------------------------------
* The choice of lambda
*------------------------------------------------------------------------------
imdi nsc_hab nsc_etu nsc_san, hsize(size) hgroup(area) lambda(0)
imdi nsc_hab nsc_etu nsc_san, hsize(size) hgroup(area) lambda(0.5)
imdi nsc_hab nsc_etu nsc_san, hsize(size) hgroup(area) lambda(1)


*------------------------------------------------------------------------------
* Exercise: Money, and the living conditions, in Cameroon
*------------------------------------------------------------------------------
sysuse imdi_data, clear
ineq pcexp, hsize(size) hgroup(area)                             // 1
imdi nsc_hab nsc_etu nsc_san, hsize(size) hgroup(area)          // 2
imdi nsc_hab nsc_etu nsc_san, hsize(size) hgroup(inst_lev)      // 3
