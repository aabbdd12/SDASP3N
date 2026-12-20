* DASP 3.10, user manual, section 8.10: dsineqg
* Inequality by groups, four indices
*
* Run the lines in their order, one block after the other.
* The data come with DASP. If sysuse does not find them, type once: add_data_examples


*------------------------------------------------------------------------------
* Seven groups
*------------------------------------------------------------------------------
sysuse bkf94I, clear
dsineqg exppc, hsize(size) hgroup(gse) index(gini) dec(3)


*------------------------------------------------------------------------------
* Exercise: Men and women
*------------------------------------------------------------------------------
dsineqg exppc, hsize(size) hgroup(sex) index(gini) dec(3)
dsineqg exppc, hsize(size) hgroup(sex) index(atk) ///
        epsilon(1) dec(3)
