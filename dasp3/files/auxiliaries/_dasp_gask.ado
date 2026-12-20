*! _dasp_gask: dgra(), sgra(), egra() of the decompositions: r(ask) = 1 if a graph is asked for (DASP 3.10)
* the options of a graph, when no graph is asked for: an unknown option is refused, as without graph
capture program drop _dasp_gask
program define _dasp_gask, rclass
version 9.2
syntax [, DGRA(int 0) SGRA(string) EGRA(string) TYPES(string) *]
local ask = (`dgra' != 0 | `"`sgra'"' != "" | `"`egra'"' != "")
if ("`types'" == "") local types "1"
if (`dgra' != 0 & !`: list dgra in types') {
	di as err "dgra() must be 0 (no graph) or the type of the graph: `types'"
	exit 198
}
if (!`ask' & `"`options'"' != "") {
	di as err `"option `options' not allowed"'
	exit 198
}
if (`ask') {
	local 0 `", `options'"'
	syntax [, GCOL(string) *]
	_dasp_gcol `gcol'
}
return scalar ask = `ask'
return scalar type = max(1, `dgra')
end
