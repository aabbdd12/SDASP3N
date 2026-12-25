*! version 3.10
* add_data_examples: copies the data of the examples of DASP where sysuse finds them: in the folder PERSONAL, created
* when it does not exist yet (a new computer), or in the folder PLUS when it cannot be created
capture program drop add_data_examples
program define       add_data_examples
local cdir `"`c(pwd)'"'
_dasp_personal
local plus `"`r(plus)'"'
capture qui cd `"`r(personal)'"'
if _rc qui cd `"`plus'"'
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
