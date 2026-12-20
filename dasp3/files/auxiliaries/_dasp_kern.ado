*! _dasp_kern: loads the kernel computations of DASP, in Mata (DASP 3.10)
*! The functions are in _dasp_kern.mata; they are read once a session, or again after clear mata.
capture program drop _dasp_kern
program define _dasp_kern
	version 15
	capture mata: mata describe _dk_domout()
	if _rc {
		capture mata: mata drop _dk_*()
		quietly findfile _dasp_kern.mata
		quietly run `"`r(fn)'"'
	}
end
