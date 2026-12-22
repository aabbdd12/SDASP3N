* DASP 3.10, user manual, section 9.2: dfgtg
* Poverty by groups
*
* Run the lines in their order, one block after the other.
* The data come with DASP. If sysuse does not find them, type once: add_data_examples


*------------------------------------------------------------------------------
* Who contributes the most to poverty?
*------------------------------------------------------------------------------
sysuse bkf94I, clear
dfgtg exppc, hsize(size) hgroup(gse) alpha(1) pline(41099)

dfgtg exppc, hsize(size) hgroup(gse) alpha(1) pline(41099) dgra(5)


*------------------------------------------------------------------------------
* The same table, shorter
*------------------------------------------------------------------------------
dfgtg exppc, hsize(size) hgroup(gse) alpha(1) pline(41099) ///
      dec(4) dste(0)


*------------------------------------------------------------------------------
* Exercise: Men and women, towns and villages
*------------------------------------------------------------------------------
sysuse bkf94I, clear
dfgtg exppc, hsize(size) hgroup(sex) alpha(0) pline(41099) dec(4)
dfgtg exppc, hsize(size) hgroup(zone) alpha(1) pline(41099) dec(4)
