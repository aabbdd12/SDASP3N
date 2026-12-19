*! GetLevels_DB: the lists of variables of the dialog boxes of DASP
*! GetLevels_DB source , ndb(dialog) [mia(controls) gro(control) other(source) memory]
*!   source: a file, or the name of an open frame (Stata 16 or higher)
*!   mia(): the controls of this distribution; they list its variables (those of the other distribution are not touched)
*!   gro(): the control of the groups; it lists the variables found in the two distributions (the other one: other() or the data in memory)
capture program drop GetLevels_DB
program define GetLevels_DB
	syntax anything [, mia(string) ndb(string) gro(string) other(string) memory]
	* 1. the names of the variables
	* (called at each letter typed in the field: nothing is said and nothing changes until the name is complete)
	capture _GetLevels_vars `"`anything'"'
	if (_rc) exit
	local mylist `r(vars)'
	local common `mylist'
	if ("`gro'" != "") {
		local two ""
		if (`"`other'"' != "") {
			capture _GetLevels_vars `"`other'"'
			if (_rc == 0) local two `r(vars)'
		}
		else if ("`memory'" != "" & c(k) > 0) {
			quietly describe, varlist
			local two `r(varlist)'
		}
		if ("`two'" != "") local common : list mylist & two
	}
	* 2. the lists of this distribution
	local nvar = wordcount("`mia'")
	tokenize "`mia'"
	forvalues i = 1/`nvar' {
		.dlist_`i' = .dynamic_list_control.new , dialogname(`ndb') controlname(main.``i'')
		.dlist_`i'.setList, newlist(`mylist')
	}
	* 3. the list of the groups; the groups already chosen stay, if the two distributions have them
	if ("`gro'" != "") {
		local was `.`ndb'_dlg.main.`gro'.value'
		local keep : list was & common
		.dlist_g = .dynamic_list_control.new , dialogname(`ndb') controlname(main.`gro')
		.dlist_g.setList, newlist(`common')
		if ("`keep'" != "") .`ndb'_dlg.main.`gro'.setvalue "`keep'"
	}
	capture classutil drop .dlist*
end

capture program drop _GetLevels_vars
program define _GetLevels_vars, rclass
	args source
	local fr = 0
	if (c(stata_version) >= 16 & wordcount(`"`source'"') == 1) {
		capture confirm name `source'
		if (_rc == 0) {
			capture confirm frame `source'
			if (_rc == 0) local fr = 1
		}
	}
	if (`fr') frame `source': quietly describe, varlist
	else quietly describe using `"`source'"', varlist
	return local vars `r(varlist)'
end
