* DASP 3.10, user manual, section 13.3: iprop
* Shares of the population
*
* Run the lines in their order, one block after the other.
* The data come with DASP. If sysuse does not find them, type once: add_data_examples

sysuse bkf94I, clear
iprop zone gse, hsize(size)

iprop gse, hsize(size) dgra(2)
