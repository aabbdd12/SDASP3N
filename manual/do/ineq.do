* DASP 3.10, user manual, section 7.1: ineq
* Inequality in one distribution
*
* Run the lines in their order, one block after the other.
* The data come with DASP. If sysuse does not find them, type once: add_data_examples
* This file saves data in the working folder.


*------------------------------------------------------------------------------
* A first estimate
*------------------------------------------------------------------------------
sysuse bkf98I, clear
ineq exppc, hsize(size)


*------------------------------------------------------------------------------
* Ratios between the rich and the poor
*------------------------------------------------------------------------------
ineq exppc, hsize(size) hgroup(zone) ///
     index(qr) p1(0.9) p2(0.1)
ineq exppc, hsize(size) hgroup(zone) ///
     index(sr) p1(0.9) p2(1) p3(0) p4(0.4)


*------------------------------------------------------------------------------
* Which index? The same data without five households
*------------------------------------------------------------------------------
gsort -exppc
ineq exppc, hsize(size) index(covar)
drop in 1/5
ineq exppc, hsize(size) index(covar)


*------------------------------------------------------------------------------
* Groups
*------------------------------------------------------------------------------
sysuse bkf98I, clear
ineq exppc, hsize(size) hgroup(gse sex)

ineq exppc, hsize(size) hgroup(gse) dgra(1)

ineq exppc, hsize(size) hgroup(gse) index(atk)


*------------------------------------------------------------------------------
* Concentration: who receives a transfer?
*------------------------------------------------------------------------------
sysuse can6, clear
ineq B1 B2 B3, index(conc) rank(X)

ineq B2, index(conc) rank(X) ethic(balanced)


*------------------------------------------------------------------------------
* Exercise: How much do taxes and transfers reduce inequality in Canada?
*------------------------------------------------------------------------------
sysuse can6, clear
ineq X N                                    // 1
ineq T N, index(conc) rank(X)               // 2
