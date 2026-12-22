* DASP 3.10, user manual, section 11.3: cprogtb
* A transfer or a tax? cprogtb
*
* Run the lines in their order, one block after the other.
* The data come with DASP. If sysuse does not find them, type once: add_data_examples


*------------------------------------------------------------------------------
* The first benefit and the tax
*------------------------------------------------------------------------------
sysuse can6, clear
cprogtb B1 T, rank(X) dci(yes)
cprogtb B1 T, rank(X) appr(ir) dci(yes)

cprogtb B1 T, rank(X) appr(ir) dci(yes) ///
      partition(10) lres(1) dgra(0)


*------------------------------------------------------------------------------
* Exercise: The second benefit
*------------------------------------------------------------------------------
cprogtb B2 T, rank(X) appr(ir) dci(yes) ///
      partition(10) lres(1) dgra(0)
