* DASP 3.10, user manual, section 10.3: imdpov
* Poverty in several dimensions
*
* Run the lines in their order, one block after the other.
* The data come with DASP. If sysuse does not find them, type once: add_data_examples


*------------------------------------------------------------------------------
* Two dimensions in Peru
*------------------------------------------------------------------------------
sysuse peru94_A_I, clear
imdpov exppc pliterate, index(1) alpha(0) hsize(size) pl1(400) pl2(0.9)


*------------------------------------------------------------------------------
* The index of Alkire and Foster
*------------------------------------------------------------------------------
sysuse imdi_data, clear
svyset psu [pweight=weight], strata(strata)
rename (nsc_hab nsc_etu nsc_san) (housing education health)
imdpov housing education health, index(8) dcut(2) hsize(size) ///
       hgroup(area) pl1(1) pl2(1) pl3(1)


*------------------------------------------------------------------------------
* More than ten dimensions
*------------------------------------------------------------------------------
generate str9 dimension = ""
replace dimension = "housing"   in 1
replace dimension = "education" in 2
replace dimension = "health"    in 3
generate line = 1 in 1/3
imdpov dimension, pinfo(vars) plv(line) index(8) dcut(2) hsize(size)


*------------------------------------------------------------------------------
* Exercise: How much is bi-dimensional poverty in Peru in 1994?
*------------------------------------------------------------------------------
sysuse peru94_A_I, clear
* 1
imdpov exppc pliterate, index(1) alpha(1) hsize(size) pl1(400) pl2(0.9)
* 2
imdpov exppc pliterate, index(7) alpha(1) gamma(1) hsize(size) pl1(400) pl2(0.9)
* 3
imdpov exppc pliterate, index(7) alpha(2) gamma(1) hsize(size) pl1(400) pl2(0.9)
* 4
imdpov exppc pliterate, index(6) hsize(size) pl1(400) pl2(0.9)
imdpov exppc pliterate, index(5) hsize(size) pl1(400) pl2(0.9)
