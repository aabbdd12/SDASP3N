* DASP 3.10, user manual, section 11.3: itargetg2d
* Targeting with two dimensions
*
* Run the lines in their order, one block after the other.
* The data come with DASP. If sysuse does not find them, type once: add_data_examples


*------------------------------------------------------------------------------
* Expenditure and height in Viet Nam
*------------------------------------------------------------------------------
sysuse targeting, clear
itargetg2d tot98eq haz, alpha(0) pline1(1790) pline2(8) hgroup(urban92) ///
           constam(1) slevel(5) so(10)


*------------------------------------------------------------------------------
* How to choose the spill-over
*------------------------------------------------------------------------------
svy: regress haz tot98eq


*------------------------------------------------------------------------------
* Four answers, with the same budget
*------------------------------------------------------------------------------
itargetg2d tot98eq haz, alpha(0) pline1(1790) pline2(8) hgroup(urban92) ///
           constam(100) so(0.02) cnor(yes) dec(4)


*------------------------------------------------------------------------------
* The depth of poverty
*------------------------------------------------------------------------------
itargetg2d tot98eq haz, alpha(1) pline1(1790) pline2(8) hgroup(urban92) ///
           constam(100) so(0.02) cnor(yes) dec(4)


*------------------------------------------------------------------------------
* Exercise: Which zone of Viet Nam comes first?
*------------------------------------------------------------------------------
sysuse targeting, clear
* 1 and 2
forvalues a = 0/1 {
   itargetg2d tot98eq haz, alpha(`a') pline1(1790) pline2(8) ///
              hgroup(prov_mil_1) constam(100) so(0.02) cnor(yes) dec(5)
}
