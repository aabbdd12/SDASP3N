*! _dasp_ethic: the option ethic() of the commands that rank the households by a variable (DASP 3.10)
*   _dasp_ethic "option" typed_text      checks the option, keeps it in the global DASP_ETHIC for the programs called after, and takes it out of the text (local 0 of the command)
*   ethic(balanced): the households with the same value of the ranking variable share their ethical weights; by default they keep the order of the data
capture program drop _dasp_ethic
program define _dasp_ethic
	version 15
	gettoken e 0 : 0
	if !inlist(`"`e'"', "", "balanced") {
		display as err `"ethic(`e'): write ethic(balanced), to give the same rank to the households with the same value of the ranking variable, or leave the option out, to keep the order of the data"'
		exit 198
	}
	global DASP_ETHIC `"`e'"'
	if `"`e'"' != "" {
		local 0 = ustrregexra(`"`0'"', "(?i)\bethic\([^)]*\)", "")
		c_local 0 `"`0'"'
	}
end
