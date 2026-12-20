*! _dasp_gpick: takes the options of the graph out of the command typed (DASP 3.10)
*! it changes the local 0 of the caller (the command without these options), and gives the locals _full0 (the command as typed) and _gind (the graph asked for, empty if none)
capture program drop _dasp_gpick
program define _dasp_gpick
version 15
local full `"`0'"'
global dasp_gind ""
syntax [anything(everything equalok)] [, DGRA(string) SGRA(string) EGRA(string) SRES(string) GCOL(string) KEEPorder noVALues INTErval *]
local ask = (!inlist("`dgra'", "", "0") | `"`sgra'"' != "" | `"`egra'"' != "" | `"`sres'"' != "")
c_local _full0 `"`full'"'
if (!`ask') {
	c_local _gind ""
	if ("`dgra'" == "0") {
		if (`"`options'"' != "") c_local 0 `"`anything', `options'"'
		else c_local 0 `"`anything'"'
	}
	exit
}
if (!inlist("`dgra'", "", "0", "1", "2", "3")) {
	di as err "dgra() must be 0 (no graph), 1 (the estimates with their confidence intervals), 2 (horizontal bars) or 3 (vertical bars)"
	exit 198
}
_dasp_gcol `gcol'
* the options of twoway go to the graph, the others stay in the command
local 0 `", `options'"'
syntax [, TITle(string asis) SUBtitle(string asis) NOTE(string asis) CAPtion(string asis) YTItle(string asis) XTITLe(string asis) YLABel(string asis) XLABel(string asis) ///
	YSCale(string asis) XSCale(string asis) YTICk(string asis) XTICk(string asis) YMTIck(string asis) XMTIck(string asis) YMLabel(string asis) XMLabel(string asis) YLIne(string asis) XLIne(string asis) ///
	LEGend(string asis) SCHeme(string asis) GRAPHRegion(string asis) PLOTRegion(string asis) NAME(string asis) XSIze(string asis) YSIze(string asis) ASPECTratio(string asis) SCALE(string asis) PLAY(string asis) *]
local tw ""
foreach o in title subtitle note caption ytitle xtitle ylabel xlabel yscale xscale ytick xtick ymtick xmtick ymlabel xmlabel yline xline legend scheme graphregion plotregion name xsize ysize aspectratio scale play {
	if (`"``o''"' != "") local tw `"`tw' `o'(``o'')"'
}
local draw = (!inlist("`dgra'", "", "0") | `"`sgra'"' != "" | `"`egra'"' != "")
local ty = cond("`dgra'" == "2", "hbar", cond("`dgra'" == "3", "bar", "ci"))
local g "type(`ty') draw(`draw') gcol(`gcol') `keeporder' `values' `interval'"
foreach o in sgra egra sres {
	if (`"``o''"' != "") local g `"`g' `o'(`"``o''"')"'
}
c_local _gind `"`g' `tw'"'
if (`"`options'"' != "") c_local 0 `"`anything', `options'"'
else c_local 0 `"`anything'"'
end
