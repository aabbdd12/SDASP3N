* DASP 3.10, user manual, section 13.7: c_quantile
* Quantile curves
*
* Run the lines in their order, one block after the other.
* The data come with DASP. If sysuse does not find them, type once: add_data_examples


*------------------------------------------------------------------------------
* Gross and net incomes in Canada
*------------------------------------------------------------------------------
sysuse can6, clear
c_quantile X N, min(0) max(0.8) partition(all)

c_quantile X N, min(0) max(0.8) partition(8) lres(1) dgra(0)


*------------------------------------------------------------------------------
* Groups, and shapes
*------------------------------------------------------------------------------
sysuse bkf94I, clear
c_quantile exppc, hsize(size) hgroup(zone) max(0.95) dci(yes)
c_quantile exppc, hsize(size) hgroup(zone) max(0.95) ///
      type(nor) partition(all)


*------------------------------------------------------------------------------
* How it is calculated
*------------------------------------------------------------------------------
clear
input y
 1
 2
 3
10
end
c_quantile y, min(0.5) max(0.7) partition(2) lres(1) dgra(0)

c_quantile y, min(0.5) max(0.7) partition(2) lres(1) dgra(0) ///
      approx(0)

c_quantile y, partition(all)
c_quantile y, partition(all) approx(0)

sysuse bkf94I, clear
c_quantile exppc, hsize(size) hgroup(zone) xval(0.5)
