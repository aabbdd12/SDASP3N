* DASP 3.10, user manual, section 11.2: ogtpr
* Sharing a fixed budget between groups
*
* Run the lines in their order, one block after the other.
* The data come with DASP. If sysuse does not find them, type once: add_data_examples


*------------------------------------------------------------------------------
* A budget of 4,000 francs per head
*------------------------------------------------------------------------------
sysuse bkf98I, clear
ogtpr exppc, hgroup(gse) hsize(size) alpha(0) pline(80000) ///
      trans(4000) part(1000) ered(1)


*------------------------------------------------------------------------------
* The best group depends on the index
*------------------------------------------------------------------------------
ogtpr exppc, hgroup(gse) hsize(size) alpha(1) pline(80000) ///
      trans(4000) ered(1)


*------------------------------------------------------------------------------
* How it is calculated
*------------------------------------------------------------------------------
ogtpr exppc, hgroup(gse) hsize(size) alpha(0) pline(80000) ///
      trans(4000) ered(1)


*------------------------------------------------------------------------------
* Exercise: Which information helps the most to find the poor?
*------------------------------------------------------------------------------
sysuse bkf98I, clear
* 1 and 2
foreach g in strata gse zone {
   ogtpr exppc, hgroup(`g') hsize(size) alpha(0) pline(80000) ///
         trans(4000) ered(1)
}
* 3
ogtpr exppc, hgroup(gse) hsize(size) alpha(0) pline(80000) ///
      trans(8000) ered(1)
