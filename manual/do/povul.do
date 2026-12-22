* DASP 3.10, user manual, section 6.3: povul
* Vulnerability to poverty
*
* Run the lines in their order, one block after the other.
* The data come with DASP. If sysuse does not find them, type once: add_data_examples


*------------------------------------------------------------------------------
* Burkina Faso, 1998
*------------------------------------------------------------------------------
sysuse bkf98I, clear
povul exppc size i.sex i.zone i.gse, pline(80000) hsize(size)

povul exppc size i.sex i.zone i.gse, pline(80000) hsize(size) hgroup(zone) twostage


*------------------------------------------------------------------------------
* The test: what the model announced, and what happened
*------------------------------------------------------------------------------
sysuse china_rur, clear
povul pccon99 hs i.strata, pline(1) hsize(hs) test(pccon01)


*------------------------------------------------------------------------------
* The model of the shock
*------------------------------------------------------------------------------
sysuse bkf98I, clear
povul exppc size i.sex i.zone i.gse, pline(80000) hsize(size) vmodel(kernel) compare
