* DASP 3.10, user manual, section 10.4: hidja
* Vertical equity, horizontal inequity, reranking
*
* Run the lines in their order, one block after the other.
* The data come with DASP. If sysuse does not find them, type once: add_data_examples


*------------------------------------------------------------------------------
* The taxes and the benefits of Canada
*------------------------------------------------------------------------------
sysuse can6, clear
hidja X N, seed(1234) dec(4) nodots


*------------------------------------------------------------------------------
* With the Gini index
*------------------------------------------------------------------------------
hidja X N, epsilon(0) se(none) dec(4)


*------------------------------------------------------------------------------
* Exercise: More weight to the poorest
*------------------------------------------------------------------------------
hidja X N, rho(3) se(none) dec(4)
