*! _dis_dasp_table_pl: the table of the results of ipov (DASP 3.10), drawn by _dasp_tab
capture program drop _dis_dasp_table_pl
program define _dis_dasp_table_pl, rclass
	version 15
	syntax namelist(min=1) [, DF1(string) LEVEL(string) CONF(string) hgroup(string) dec1(int 4) dec2(int 4) pop(int 1) gro(int 1) *]
	_dasp_tabest `namelist', kind(pl) df(`df1') level(`level') conf(`conf') hgroup(`hgroup') dec1(`dec1') dec2(`dec2') pop(`pop') gro(`gro') popm(_ms_pop)
end
