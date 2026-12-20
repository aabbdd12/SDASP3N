*! _dasp_gfgt alpha: r(name), r(change) = the name of the FGT index, and of its change, for the axis of a graph (DASP 3.10)
* the name of an FGT index, in %
capture program drop _dasp_gfgt
program define _dasp_gfgt, rclass
version 9.2
args alpha
local s "FGT index, alpha = `alpha' (%)"
if (`alpha' == 0) local s "Headcount (%)"
if (`alpha' == 1) local s "Poverty gap (%)"
if (`alpha' == 2) local s "Severity (%)"
return local name "`s'"
local c "Change in the FGT index, alpha = `alpha' (points)"
if (`alpha' == 0) local c "Change in the headcount (points)"
if (`alpha' == 1) local c "Change in the poverty gap (points)"
if (`alpha' == 2) local c "Change in the severity (points)"
return local change "`c'"
end
