* DASP 3.10, user manual, section 13.8: cdensity
* Density curves
*
* Run the lines in their order, one block after the other.
* The data come with DASP. If sysuse does not find them, type once: add_data_examples


*------------------------------------------------------------------------------
* Gross and net incomes in Canada
*------------------------------------------------------------------------------
sysuse can6, clear
cdensity X N, min(0) max(60000)


*------------------------------------------------------------------------------
* The choice of the bandwidth
*------------------------------------------------------------------------------
cdensity X, min(0) max(60000) band(300)
cdensity X, min(0) max(60000) band(8000)


*------------------------------------------------------------------------------
* Groups
*------------------------------------------------------------------------------
sysuse bkf94I, clear
cdensity exppc, hsize(size) hgroup(zone) max(200000)
cdensity exppc, hsize(size) hgroup(zone) xval(41099)


*------------------------------------------------------------------------------
* The bounds of the data
*------------------------------------------------------------------------------
clear
set obs 20000
gen u = (_n-1)/(_N-1)
cdensity u, min(0) max(1) ylabel(0(.5)1.5)
cdensity u, min(0) max(1) ylabel(0(.5)1.5) bcor(renor) border(2)
cdensity u, xval(0)
cdensity u, xval(0) bcor(renor) border(2)


*------------------------------------------------------------------------------
* A bandwidth for each household
*------------------------------------------------------------------------------
sysuse bkf94I, clear
cdensity exppc, hsize(size) hgroup(zone) max(400000)
cdensity exppc, hsize(size) hgroup(zone) max(400000) adapt(yes)
