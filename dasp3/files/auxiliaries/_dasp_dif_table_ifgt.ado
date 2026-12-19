*! _dasp_dif_table_ifgt: the table of a difference between two poverty indices: _dasp_dif_table with the poverty lines (DASP 3.10)
capture program drop _dasp_dif_table_ifgt
program define _dasp_dif_table_ifgt, rclass
	version 15
	_dasp_dif_table `0'
	return add
end
