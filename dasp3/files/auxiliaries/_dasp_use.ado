*! _dasp_use: the data of one distribution become the data in memory (DASP 3.10)
*! the frame built by _dasp_files at the beginning of the command, or a file; used after preserve
capture program drop _dasp_use
program define _dasp_use
version 9.2
args source
local is = 0
if (c(stata_version) >= 16 & substr(`"`source'"', 1, 2) == "__") {
	capture confirm frame `source'
	if (_rc == 0) local is = 1
}
if (`is') frame copy `source' `c(frame)', replace
else quietly use `"`source'"', replace
end
