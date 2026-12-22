* DASP 3.10, user manual, section 9.8: dentropyg
* Inequality by groups, entropy
*
* Run the lines in their order, one block after the other.
* The data come with DASP. If sysuse does not find them, type once: add_data_examples


*------------------------------------------------------------------------------
* Four persons
*------------------------------------------------------------------------------
clear
input group income
1 100
1 300
2 300
2 900
end
svyset _n
dentropyg income, hgroup(group) theta(0) dste(0) dec(3)


*------------------------------------------------------------------------------
* Towns and villages
*------------------------------------------------------------------------------
sysuse bkf94I, clear
dentropyg exppc, hsize(size) hgroup(zone) theta(0) dec(3)


*------------------------------------------------------------------------------
* Seven groups, in a graph
*------------------------------------------------------------------------------
dentropyg exppc, hsize(size) hgroup(gse) theta(0) dgra(1)


*------------------------------------------------------------------------------
* Exercise: Men and women; 1994 and 1998
*------------------------------------------------------------------------------
sysuse bkf94I, clear
dentropyg exppc, hsize(size) hgroup(sex) theta(0) dec(3)
sysuse bkf98I, clear
dentropyg exppcz, hsize(size) hgroup(zone) theta(0) dec(3)
