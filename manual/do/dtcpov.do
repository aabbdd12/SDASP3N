* DASP 3.10, user manual, section 6.1: dtcpov
* Chronic and transient poverty
*
* Run the lines in their order, one block after the other.
* The data come with DASP. If sysuse does not find them, type once: add_data_examples


*------------------------------------------------------------------------------
* The approach of Jalan and Ravallion
*------------------------------------------------------------------------------
sysuse china_rur, clear
dtcpov pccon87 pccon89 pccon91 pccon93, pline(1.0) alpha(2.0) hsize(hs) dec(6)


*------------------------------------------------------------------------------
* The bias of a few periods
*------------------------------------------------------------------------------
dtcpov pccon87 pccon89 pccon91 pccon93, pline(1.0) alpha(2.0) hsize(hs) dec(6) cbias(anal)

dtcpov pccon87 pccon89 pccon91 pccon93, pline(1.0) alpha(2.0) hsize(hs) dec(6) ///
    cbias(boot) cens(yes) nrep(100)


*------------------------------------------------------------------------------
* The approach of Duclos, Araar and Giles
*------------------------------------------------------------------------------
dtcpov pccon87 pccon89 pccon91 pccon93, pline(1.0) alpha(2.0) hsize(hs) dec(6) approach(dag)
