* DASP 3.10, user manual, section 8.1: ipola
* Polarization in one distribution
*
* Run the lines in their order, one block after the other.
* The data come with DASP. If sysuse does not find them, type once: add_data_examples
* This file saves data in the working folder.


*------------------------------------------------------------------------------
* A first estimate: the index of Duclos, Esteban and Ray
*------------------------------------------------------------------------------
sysuse bkf98I, clear
ipola exppc, hsize(size) hgroup(zone) dec(4)


*------------------------------------------------------------------------------
* The middle class: the index of Foster and Wolfson
*------------------------------------------------------------------------------
ipola exppc, hsize(size) hgroup(zone) index(fw) dec(4)


*------------------------------------------------------------------------------
* How many groups? The index of Esteban, Gradin and Ray
*------------------------------------------------------------------------------
ipola exppc, hsize(size) index(egr) ng(3)


*------------------------------------------------------------------------------
* Social polarization: the index of Permanyer
*------------------------------------------------------------------------------
sysuse imdi_data, clear
ipola pcexp, hsize(size) hgroup(inst_lev) index(ip) dec(4)


*------------------------------------------------------------------------------
* Exercise: Are the households headed by a woman more polarized in Burkina Faso?
*------------------------------------------------------------------------------
sysuse bkf98I, clear
ipola exppc, hsize(size) hgroup(sex) index(fw)         // 1
ipola exppc, hsize(size) hgroup(sex)                   // 2
ineq exppc, hsize(size) hgroup(sex)
ipola exppc, hsize(size) hgroup(sex) index(egr) ng(2)  // 3
