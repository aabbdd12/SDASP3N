* DASP 3.10, user manual, section 13.14: indgraph
* An index across groups, in a graph
*
* Run the lines in their order, one block after the other.
* The data come with DASP. If sysuse does not find them, type once: add_data_examples
* This file saves data in the working folder.


*------------------------------------------------------------------------------
* Two years in one graph
*------------------------------------------------------------------------------
sysuse bkf94I, clear
ipov exppc, hsize(size) hgroup(gse) alpha(0) pline(41099) sres(y94)
sysuse bkf98I, clear
ipov exppcz, hsize(size) hgroup(gse) alpha(0) pline(41099) sres(y98)
indgraph ci using y94 y98, series("1994" "1998")


*------------------------------------------------------------------------------
* Bars: a level or a difference
*------------------------------------------------------------------------------
sysuse bkf94I, clear
save data94, replace
sysuse bkf98I, clear
save data98, replace
dipov exppc exppcz, file1(data94) file2(data98) ///
      hsize1(size) hsize2(size) pline1(41099) pline2(41099) ///
      hgroup(gse) dgra(2)

sysuse bkf94I, clear
gen persons = weight*size
gen poor    = persons*(exppc<41099)
collapse (sum) persons poor, by(gse)
gen  head  = 100*poor/persons
egen total = total(persons)
gen  share = 100*persons/total
label var share "Share of the population (%)"
label var head  "Headcount (%)"
indgraph bar share head, names(gse) ytitle("%")


*------------------------------------------------------------------------------
* Your own numbers
*------------------------------------------------------------------------------
clear
input str12 country est lb ub
"Country A" 35 33 37
"Country B" 42 40 44
"Country C" 48 44 52
"Mean"      41 39 43
end
indgraph ci est lb ub, names(country) total("Mean") ///
       xtitle("Gini index (%)")
