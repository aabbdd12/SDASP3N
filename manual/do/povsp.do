* DASP 3.10, user manual, section 6.2: povsp
* Counting the periods in poverty
*
* Run the lines in their order, one block after the other.
* The data come with DASP. If sysuse does not find them, type once: add_data_examples


*------------------------------------------------------------------------------
* How many times poor
*------------------------------------------------------------------------------
sysuse china_rur, clear
povsp pccon87 pccon89 pccon91 pccon93 pccon95 pccon97 pccon99 pccon01, pline(1) hsize(hs)

qui povsp pccon87 pccon89 pccon91 pccon93 pccon95 pccon97 pccon99 pccon01, ///
    pline(1) hsize(hs) rule(spell 3)
matrix list r(chronic), format(%9.4f)


*------------------------------------------------------------------------------
* Leaving and entering poverty
*------------------------------------------------------------------------------
povsp pccon87 pccon89 pccon91 pccon93 pccon95 pccon97 pccon99 pccon01, ///
    pline(1) hsize(hs) hazard graph(1 3)


*------------------------------------------------------------------------------
* The moves between two periods
*------------------------------------------------------------------------------
povsp pccon87 pccon89 pccon91 pccon93 pccon95 pccon97 pccon99 pccon01, ///
    pline(1) hsize(hs) trans(3 5)
