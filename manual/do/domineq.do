* DASP 3.10, user manual, section 11.2: domineq
* Inequality dominance
*
* Run the lines in their order, one block after the other.
* The data come with DASP. If sysuse does not find them, type once: add_data_examples


*------------------------------------------------------------------------------
* Two indices, two conclusions
*------------------------------------------------------------------------------
dineq exppc exppcz, file1(data94) hsize1(size) ///
      file2(data98) hsize2(size) index(gini) dec(4)
dineq exppc exppcz, file1(data94) hsize1(size) ///
      file2(data98) hsize2(size) index(atk) epsilon(3) dec(4)

domineq exppc exppcz, file1(data94) hsize1(size) ///
      file2(data98) hsize2(size)


*------------------------------------------------------------------------------
* A clear case
*------------------------------------------------------------------------------
sysuse can6, clear
domineq X N


*------------------------------------------------------------------------------
* Is a tax progressive for everybody?
*------------------------------------------------------------------------------
domineq T X, rank1(X)


*------------------------------------------------------------------------------
* Inequality and welfare
*------------------------------------------------------------------------------
domineq exppc exppcz, file1(data94) hsize1(size) ///
      file2(data98) hsize2(size) type(gen)
