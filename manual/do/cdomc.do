* DASP 3.10, user manual, section 12.4: cdomc
* Consumption dominance curves
*
* Run the lines in their order, one block after the other.
* The data come with DASP. If sysuse does not find them, type once: add_data_examples


*------------------------------------------------------------------------------
* One poverty line
*------------------------------------------------------------------------------
sysuse Namibia_2004, clear
rename (hcons1 hcons3 hcons4 hcons10) ///
       (food housing transport health)
cdomc food housing transport health, ///
      inc(apci) hsize(hsize) order(2) pline(262)

ipov apci, hsize(hsize) alpha(1) pline(262) dec(4)
generate apci2 = apci - 0.1*food
ipov apci2, hsize(hsize) alpha(1) pline(262) dec(4)
cdomc food, inc(apci) hsize(hsize) order(2) pline(262) prc(10)


*------------------------------------------------------------------------------
* The same amount for each good
*------------------------------------------------------------------------------
cdomc food housing transport health, ///
      inc(apci) hsize(hsize) order(2) pline(262) cnor(yes)


*------------------------------------------------------------------------------
* All the poverty lines
*------------------------------------------------------------------------------
cdomc food housing transport health, ///
      inc(apci) hsize(hsize) order(2) min(0) max(1000) cnor(yes)
cdomc food housing transport health, ///
      inc(apci) hsize(hsize) order(1) min(0) max(1000) cnor(yes)


*------------------------------------------------------------------------------
* The groups
*------------------------------------------------------------------------------
cdomc food, inc(apci) hsize(hsize) hgroup(zone) ///
      order(2) pline(262)
