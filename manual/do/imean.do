* DASP 3.10, user manual, section 13.1: imean
* Means
*
* Run the lines in their order, one block after the other.
* The data come with DASP. If sysuse does not find them, type once: add_data_examples
* This file saves data in the working folder.


*------------------------------------------------------------------------------
* Persons or households
*------------------------------------------------------------------------------
sysuse bkf94I, clear
imean exppc, dec(0)
imean exppc, hsize(size) dec(0)


*------------------------------------------------------------------------------
* The means of the groups
*------------------------------------------------------------------------------
imean exppc, hsize(size) hgroup(zone gse) dgra(1)
