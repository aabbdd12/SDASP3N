* DASP 3.10, user manual, section 13.12: datest
* Test of an estimate
*
* Run the lines in their order, one block after the other.
* The data come with DASP. If sysuse does not find them, type once: add_data_examples

datest 0.40, est(0.4446) ste(0.0161) conf(lb) dgra(1)
