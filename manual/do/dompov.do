* DASP 3.10, user manual, section 12.1: dompov
* Poverty dominance
*
* Run the lines in their order, one block after the other.
* The data come with DASP. If sysuse does not find them, type once: add_data_examples
* This file saves data in the working folder.


*------------------------------------------------------------------------------
* Burkina Faso, 1994 and 1998
*------------------------------------------------------------------------------
sysuse bkf94I, clear
save data94, replace
sysuse bkf98I, clear
save data98, replace
dompov exppc exppcz, file1(data94) hsize1(size) ///
      file2(data98) hsize2(size) order(2) zmin(0) zmax(100000)

dicfgt exppc exppcz, file1(data94) file2(data98) ///
      hsize1(size) hsize2(size) alpha(1) min(0) max(100000) ///
      xline(24263 46776, lpattern(dash) lcolor(gs8)) ///
      legend(ring(0) pos(5) cols(1))

dompov exppc exppcz, file1(data94) hsize1(size) ///
      file2(data98) hsize2(size) order(3) zmin(0) zmax(100000)


*------------------------------------------------------------------------------
* A clear case: the towns and the villages
*------------------------------------------------------------------------------
sysuse bkf94I, clear
dompov exppc exppc, hsize1(size) cond1(zone==1) ///
      hsize2(size) cond2(zone==2) order(1)


*------------------------------------------------------------------------------
* How it is calculated
*------------------------------------------------------------------------------
clear
input y1 y2
 1 2
 2 2
 3 2
10 8
end
dompov y1 y2, order(2)
