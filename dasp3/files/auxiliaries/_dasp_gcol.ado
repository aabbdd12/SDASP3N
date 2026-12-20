*! _dasp_gcol: the colours of the graphs of DASP, r(c1)...r(c10), and for each one the colour of a text on it, r(i1)...r(i10) (DASP 3.10)
*! _dasp_gcol [soft|vivid|gray] [#]: # is the intensity, from 1 to 100 (the full colour); a number alone is for the vivid colours; nothing: soft
capture program drop _dasp_gcol
program define _dasp_gcol, rclass
version 15
local name ""
local k ""
local bad 0
foreach w in `0' {
	if (inlist("`w'", "soft", "vivid", "gray", "grey") & "`name'" == "") local name = subinstr("`w'", "grey", "gray", 1)
	else {
		capture confirm number `w'
		if (_rc | "`k'" != "") local bad 1
		else if (!inrange(`w', 1, 100)) local bad 1
		else local k `w'
	}
}
if (`bad') {
	di as err "gcol() is a set of colours (soft, vivid or gray), an intensity from 1 to 100, or the two: gcol(gray 60)"
	exit 198
}
if ("`name'" == "") local name = cond("`k'" == "", "soft", "vivid")
if ("`k'" == "") local k 100
if ("`name'" == "soft") local PP `""108 154 200" "241 163 120" "160 166 170" "120 180 158" "176 148 188" "222 200 124" "178 208 234" "248 212 182" "212 128 118" "208 208 208""'
if ("`name'" == "vivid") local PP `""42 109 181" "239 87 19" "95 99 101" "0 128 96" "150 90 160" "200 170 40" "120 170 220" "245 170 120" "192 57 43" "180 180 180""'
if ("`name'" == "gray") local PP `""90 90 90" "195 195 195" "135 135 135" "225 225 225" "110 110 110" "165 165 165" "240 240 240" "210 210 210" "215 215 215" "180 180 180""'
forvalues i = 1/10 {
	local p : word `i' of `PP'
	local c ""
	foreach q of local p {
		local c "`c' `=round(255 - (255 - `q')*`k'/100)'"
	}
	local c = strtrim("`c'")
	tokenize `c'
	return local c`i' "`c'"
	return local i`i' = cond(.299*`1' + .587*`2' + .114*`3' < 140, "white", "45 45 45")
}
return local name "`name'"
return scalar intensity = `k'
end
