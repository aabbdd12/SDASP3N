*! _dasp_kern: loads the kernel computations of DASP, in Mata (DASP 3.10)
*! The functions are in _dasp_kern.mata; they are read once a session, and again when the file has changed (its stamp).
capture program drop _dasp_kern
program define _dasp_kern
	version 15
	* the kernel in memory, and its stamp: read the file again if it is another one (after an update of DASP)
	local s ""
	capture mata: st_local("s", _dk_stamp())
	if ("`s'" != "a084028d9919") {
		capture mata: mata drop _dk_*()
		quietly findfile _dasp_kern.mata
		quietly run `"`r(fn)'"'
	}
end
