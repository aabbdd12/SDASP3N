* DASP 3.10, user manual, section 8.9: diginig
* Inequality by groups, Gini
*
* Run the lines in their order, one block after the other.
* The data come with DASP. If sysuse does not find them, type once: add_data_examples


*------------------------------------------------------------------------------
* Four persons, again
*------------------------------------------------------------------------------
clear
input group income
1 100
1 300
2 300
2 900
end
svyset _n
diginig income, hgroup(group) dste(0) dec(3)


*------------------------------------------------------------------------------
* Towns and villages
*------------------------------------------------------------------------------
sysuse bkf94I, clear
diginig exppc, hsize(size) hgroup(zone) dec(3)

diginig exppc, hsize(size) hgroup(zone) dgra(4)


*------------------------------------------------------------------------------
* Exercise: Read the table
*------------------------------------------------------------------------------
diginig exppc, hsize(size) hgroup(sex) dec(3)
