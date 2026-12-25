*! version 3.10
* add_data_examples: copies the data of the examples of DASP where sysuse finds them: in the folder PERSONAL, or
* in the folder PLUS when PERSONAL does not exist yet (a new computer)
capture program drop add_data_examples
program define       add_data_examples
local cdir `"`c(pwd)'"'
capture qui cd `"`c(sysdir_personal)'"'
if _rc qui cd `"`c(sysdir_plus)'"'
local there `"`c(pwd)'"'
capture noisily {
    net from https://aabbdd12.github.io/SDASP3N/dasp3
    net get     dasp_data, force
}
local rc = _rc
qui cd `"`cdir'"'
if `rc' exit `rc'
dis as txt `"The data of the examples are in `there'. To open one: "' as input "sysuse bkf94I, clear"
end
