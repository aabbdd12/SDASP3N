*! _dis_dasp_table_2d: the table of the results of dipov and dineq (DASP 3.10), drawn by _dasp_tab, and the test of the difference
capture program drop _dis_dasp_table_2d
program define _dis_dasp_table_2d, rclass
version 15
syntax namelist(min=1) [, DF(string) LEVEL(string) CONF(string) hgroup(string) dec1(int 4) dec2(int 4) pop(int 1) gro(int 1) FILE1(string) FILE2(string) test(string) index(string) *]
preserve
if (`"`file1'"' != "" & `"`file1'"' != `"`file2'"') qui _dasp_use "`file1'"
if "`level'" == "" local level 95
_dasp_tabest `namelist', kind(two) df(`df') level(`level') conf(`conf') hgroup(`hgroup') dec1(`dec1') dec2(`dec2') pop(`pop') gro(`gro') popm(_mss_pop)
if (`"`test'"' != "") {
	local name = cond("`index'" == "mean", "mean", upper("`index'"))
	_dasp_test, est(`=el(_ms_pop, 1, 5)') se(`=el(_ms_pop, 1, 6)') value(`test') df(`df') slevel(`=100 - `level'') conf(`conf') what("diff = `name'(D2) - `name'(D1)")
}
end
