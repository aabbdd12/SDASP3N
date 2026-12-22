* DASP 3.10, user manual, section 13.9: cnpe
* Nonparametric regression
*
* Run the lines in their order, one block after the other.
* The data come with DASP. If sysuse does not find them, type once: add_data_examples


*------------------------------------------------------------------------------
* Taxes and transfers in Canada
*------------------------------------------------------------------------------
sysuse can6, clear
cnpe T B, xvar(X) min(0) max(60000)


*------------------------------------------------------------------------------
* The marginal rates
*------------------------------------------------------------------------------
cnpe T B, xvar(X) min(0) max(60000) type(dnp)

cnpe T B, xvar(X) xval(30000) dci(yes)
cnpe T B, xvar(X) xval(30000) type(dnp)


*------------------------------------------------------------------------------
* Groups: the size of the households
*------------------------------------------------------------------------------
sysuse bkf94I, clear
cnpe size, xvar(exppc) hgroup(zone) max(200000) dci(yes)

cnpe size, xvar(exppc) hgroup(zone) max(200000) dci(yes) ///
    band(group) adapt(yes) scatter(yes)
