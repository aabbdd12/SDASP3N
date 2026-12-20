*! _dasp_files: the two distributions of a comparison (DASP 3.10)
*! _dasp_files frame1 frame2 copy1 copy2 file1 file2 : builds the two frames at the beginning of a command, and gives their names
*! back in the locals file1 and file2 of this command. A distribution comes from
*!   file#() empty            : the data in memory, as they are, with the changes that are not saved
*!   the name of an open frame: the data of this frame, as they are
*!   anything else            : a file
*! The names of the frames are the tempnames of the command: Stata drops these frames when the command ends, after an error too.
*! The data in memory and the open frames are copied, never changed. The same source twice gives one frame: the sample is the same.
*! Before Stata 16 (no frames), the copies are the temporary files copy1 and copy2.
*! Both distributions in memory: nothing to build, the command works on one sample as before.
capture program drop _dasp_files
program define _dasp_files
version 9.2
args frame1 frame2 copy1 copy2 file1 file2 vars1 vars2
local fr = (c(stata_version) >= 16)
forvalues j = 1/2 {
	local k`j' "file"
	if (`"`file`j''"' == "") local k`j' "memory"
	else {
		_dasp_isframe `"`file`j''"'
		if (r(frame)) {
			if (substr("`file`j''", 1, 2) == "__") local k`j' "built"
			else if ("`file`j''" == c(frame)) local k`j' "memory"
			else local k`j' "frame"
		}
	}
}
if ("`k1'" == "memory" & "`k2'" == "memory") {
	c_local file1 ""
	c_local file2 ""
	if (`"`vars1'`vars2'"' == "") exit
	if (c(k) == 0) exit
	qui _dasp_left `vars1' `vars2', count
	if (r(N) == 0) exit
	* missing values: the command works on a copy without these observations, the same one twice
	if (`fr') {
		frame copy `c(frame)' `frame1'
		frame `frame1': _dasp_left `vars1' `vars2'
		c_local file1 "`frame1'"
		c_local file2 "`frame1'"
	}
	else {
		preserve
		_dasp_left `vars1' `vars2'
		quietly save `"`copy1'"', replace
		restore
		c_local file1 `"`copy1'"'
		c_local file2 `"`copy1'"'
	}
	exit
}
if (("`k1'" == "memory" | "`k2'" == "memory") & c(k) == 0) {
	di as err "One distribution is the data in memory, but there are no data in memory."
	exit 459
}
* the two frames were built by the command that calls this one
if ("`k1'" == "built" & "`k2'" == "built") exit
local same = ("`k1'" == "`k2'" & subinstr(`"`file1'|"', ".dta|", "|", 1) == subinstr(`"`file2'|"', ".dta|", "|", 1))
forvalues j = 1/2 {
	if ("`k`j''" == "frame") di as txt "Distribution `j': frame " as res "`file`j''"
	if (`j' == 2 & `same') {
		if (`fr') c_local file2 "`frame1'"
		else c_local file2 `"`file1'"'
		continue
	}
	if ("`k`j''" == "built") continue
	if (`fr') {
		if ("`k`j''" == "memory") frame copy `c(frame)' `frame`j''
		if ("`k`j''" == "frame") frame copy `file`j'' `frame`j''
		if ("`k`j''" == "file") {
			frame create `frame`j''
			frame `frame`j'': quietly use `"`file`j''"'
		}
		c_local file`j' "`frame`j''"
		if (`same') frame `frame`j'': _dasp_left `vars1' `vars2'
		else frame `frame`j'': _dasp_left `vars`j'', dist(`j')
	}
	else if ("`k`j''" == "memory") {
		_dasp_files_keep `"`copy`j''"'
		c_local file`j' `"`copy`j''"'
		local file`j' `"`copy`j''"'
	}
	if (!`fr' & `"`vars1'`vars2'"' != "") {
		* Stata 15: a copy without the observations with missing values, when there are some
		preserve
		if (`same') local v "`vars1' `vars2'"
		else local v "`vars`j''"
		local d = cond(`same', "", "`j'")
		quietly use `"`file`j''"', clear
		qui _dasp_left `v', count
		if (r(N) > 0) {
			_dasp_left `v', dist(`d')
			quietly save `"`copy`j''"', replace
			local file`j' `"`copy`j''"'
			if (`same') local file2 `"`copy1'"'
			c_local file`j' `"`copy`j''"'
		}
		restore
	}
}
* one distribution has a sampling design and the other one has none: the design was probably forgotten
if (`fr' & !`same') {
	forvalues j = 1/2 {
		capture frame `frame`j'': quietly svyset
		local set`j' `"`r(settings)'"'
		local no`j' = (`"`set`j''"' == ", clear" | (substr(`"`set`j''"', 1, 3) == "_n," & strpos(`"`set`j''"', "weight") == 0))
	}
	if (`no1' != `no2') di as txt "Warning : distribution " cond(`no1', 1, 2) " has no sampling design (svyset), but the other one has: each of its households counts for one"
}
end

* Stata 15: the data in memory copied in a file; they keep the name of their file and their mark "not saved"
capture program drop _dasp_files_keep
program define _dasp_files_keep
version 9.2
args copy
preserve
quietly save `"`copy'"', replace
restore
end

* r(frame) = 1 if this is the name of an open frame
capture program drop _dasp_isframe
program define _dasp_isframe, rclass
version 9.2
args name
local is = 0
if (c(stata_version) >= 16 & wordcount(`"`name'"') == 1) {
	capture confirm name `name'
	if (_rc == 0) {
		capture confirm frame `name'
		if (_rc == 0) local is = 1
	}
}
return scalar frame = `is'
end
