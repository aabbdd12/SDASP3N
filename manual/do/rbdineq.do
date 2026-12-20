* DASP 3.10, user manual, section 8.13: rbdineq
* What explains inequality
*
* Run the lines in their order, one block after the other.
* The data come with DASP. If sysuse does not find them, type once: add_data_examples


*------------------------------------------------------------------------------
* Region, sector and size in Nigeria
*------------------------------------------------------------------------------
sysuse Nigeria_2004I, clear
label define sector 1 "urban" 2 "rural", replace
label values sector sector
rbdineq income i.zone i.sector hhsize, hsize(hhsize) ///
        dregres(1) dec(3)


*------------------------------------------------------------------------------
* The category of reference
*------------------------------------------------------------------------------
rbdineq income i.zone i.sector hhsize, hsize(hhsize) ///
        refcat(mean) dec(3)

rbdineq income ib6.education ib6.zone, hsize(hhsize) ///
        refcat(mean) dec(3)


*------------------------------------------------------------------------------
* Taxes and transfers in Canada
*------------------------------------------------------------------------------
sysuse can6, clear
rbdineq X T B, dregres(1) dec(3)

rbdineq X T B, index(ge) theta(0.7) ///
        model(semilog) dregres(1) dec(3)


*------------------------------------------------------------------------------
* The formulas, without Shapley
*------------------------------------------------------------------------------
rbdineq X T B, index(scvar) appr(analytic) ///
        noconstant dregres(1) dec(3)


*------------------------------------------------------------------------------
* Exercise: One variable less
*------------------------------------------------------------------------------
sysuse Nigeria_2004I, clear
rbdineq income i.zone i.sector, hsize(hhsize) dec(3)
