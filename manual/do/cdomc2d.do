* DASP 3.10, user manual, section 11.5: cdomc2d
* Comparing two goods
*
* Run the lines in their order, one block after the other.
* The data come with DASP. If sysuse does not find them, type once: add_data_examples


*------------------------------------------------------------------------------
* Less tax on food, more tax on transport
*------------------------------------------------------------------------------
sysuse Namibia_2004, clear
rename (hcons1 hcons3 hcons4 hcons10) ///
       (food housing transport health)
cdomc2d transport food, inc(apci) hsize(hsize) ///
      order(2) pline(262) cnor(yes) est(rat)

cdomc2d transport food, inc(apci) hsize(hsize) ///
      order(2) min(100) max(1100) cnor(yes) est(rat) dci(yes)


*------------------------------------------------------------------------------
* When the order matters
*------------------------------------------------------------------------------
cdomc2d housing food, inc(apci) hsize(hsize) ///
      order(1) min(100) max(1100) cnor(yes) est(rat) dci(yes)
cdomc2d housing food, inc(apci) hsize(hsize) ///
      order(2) min(100) max(1100) cnor(yes) est(rat) dci(yes)
