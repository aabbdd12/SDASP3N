* DASP 3.10, user manual, section 13.5: quinsh
* Shares of the quantile groups
*
* Run the lines in their order, one block after the other.
* The data come with DASP. If sysuse does not find them, type once: add_data_examples
* This file saves data in the working folder.


*------------------------------------------------------------------------------
* The expenditures of the quintiles
*------------------------------------------------------------------------------
sysuse bkf94I, clear
quinsh exppc, hsize(size) partition(5)


*------------------------------------------------------------------------------
* Taxes and transfers by quintile
*------------------------------------------------------------------------------
sysuse can6, clear
quinsh X T B, rank(X) partition(5) dgra(3)
