* DASP 3.10, user manual, section 13.13: decgraph
* The parts of a total, in a graph
*
* Run the lines in their order, one block after the other.
* The data come with DASP. If sysuse does not find them, type once: add_data_examples


*------------------------------------------------------------------------------
* A ring with your data
*------------------------------------------------------------------------------
sysuse bkf94I, clear
collapse (sum) totexp [pw=weight], by(gse)
decgraph ring totexp, names(gse) ///
       center("Expenditures" "Burkina Faso, 1994")


*------------------------------------------------------------------------------
* Two series side by side
*------------------------------------------------------------------------------
sysuse bkf94I, clear
gen persons = weight*size
gen income  = persons*exppc
collapse (sum) persons income, by(gse)
egen tp = total(persons)
egen ti = total(income)
replace persons = 100*persons/tp
replace income  = 100*income/ti
label var persons "Share of the population"
label var income  "Share of the expenditures"
decgraph hist persons income, names(gse) xtitle("%")


*------------------------------------------------------------------------------
* A waterfall with your numbers
*------------------------------------------------------------------------------
clear
input str12 source change
"Wages"   -15
"Farming" -9.5
"Prices"   4
end
decgraph waterfall change, names(source) start(60) ///
       first("1994") last("1998") ytitle("Headcount (%)")
