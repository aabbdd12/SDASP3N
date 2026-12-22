* DASP 3.10, user manual, section 11.1: iprog
* Indices of progressivity
*
* Run the lines in their order, one block after the other.
* The data come with DASP. If sysuse does not find them, type once: add_data_examples


*------------------------------------------------------------------------------
* A tax
*------------------------------------------------------------------------------
sysuse can6, clear
iprog T, ginc(X) dec(4)


*------------------------------------------------------------------------------
* Transfers
*------------------------------------------------------------------------------
iprog B1 B2 B3, ginc(X) type(b) dec(4)


*------------------------------------------------------------------------------
* The effect on inequality
*------------------------------------------------------------------------------
iprog T, ginc(X) index(rs) dec(4)
iprog B1 B2 B3, ginc(X) type(b) index(rs) dec(4)

tabstat X T B1 B2 B3 N, stat(mean) format(%9.0fc)


*------------------------------------------------------------------------------
* A regressive tax
*------------------------------------------------------------------------------
sysuse vat_source_mx_2012, clear
svyset _n [pweight=factor_hog]
egen iva = rowtotal(iva1_eq-iva10_eq)
iprog iva, ginc(Xeq_12) dec(4)

iprog iva1_eq iva2_eq iva3_eq iva8_eq, ginc(Xeq_12) dec(4)
