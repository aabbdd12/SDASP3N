* DASP 3.10, user manual, section 10.2: cprog
* Progressivity curves
*
* Run the lines in their order, one block after the other.
* The data come with DASP. If sysuse does not find them, type once: add_data_examples


*------------------------------------------------------------------------------
* Is the tax progressive for everybody?
*------------------------------------------------------------------------------
sysuse can6, clear
cprog T, rank(X) dci(yes) legend(ring(0) pos(11) cols(1))
cprog T, rank(X) dci(yes) partition(10) lres(1) dgra(0)


*------------------------------------------------------------------------------
* Two approaches
*------------------------------------------------------------------------------
cprog B1 B2 B3, rank(X) type(b)
cprog B1 B2 B3, rank(X) type(b) appr(ir)

cprog B1 B2 B3, rank(X) type(b) partition(10) lres(1) dgra(0)
cprog B1 B2 B3, rank(X) type(b) appr(ir) ///
      partition(10) lres(1) dgra(0)
