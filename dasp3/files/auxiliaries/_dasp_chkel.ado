*! _dasp_chkel: the poverty line and the parameter alpha of the elasticities, with clear messages (DASP 3.10)
capture program drop _dasp_chkel
program define _dasp_chkel
version 9.2
syntax [, PLine(string) ALpha(string)]
capture confirm number `pline'
local bad = _rc
if (!`bad') local bad = (`pline' <= 0)
if (`bad') {
	di as err "option pline() is required: the poverty line, a positive number"
	exit 198
}
if (`alpha' != 0 & `alpha' < 1) {
	di as err "option alpha() incorrectly specified: 0, or a number from 1"
	exit 198
}
end
