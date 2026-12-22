* DASP 3.10, user manual, section 14.2: imbi
* Marginal benefit incidence
*
* Run the lines in their order, one block after the other.
* The data come with DASP. If sysuse does not find them, type once: add_data_examples


*------------------------------------------------------------------------------
* Nigeria, 2004
*------------------------------------------------------------------------------
sysuse imbi_data, clear
imbi u_pri e_pri, welfare(pcexpdr) hregion(state)


*------------------------------------------------------------------------------
* The standard errors and the figures
*------------------------------------------------------------------------------
imbi u_pri e_pri, welfare(pcexpdr) hregion(state) dste(1) dgra(1 2) dci(yes)
