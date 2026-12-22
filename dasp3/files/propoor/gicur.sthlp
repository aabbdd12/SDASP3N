{smcl}
{* 22dec2026}{...}
{hline}
{hi:DASP 3.10: Distributive Analysis Stata Package}{right:{bf:PEP}}
help for {hi:gicur}{right:Dialog box: {bf:{dialog gicur}}}
{hline}

{title:Title}

{p2colset 5 11 13 2}{...}
{p2col:{bf:gicur} {hline 2}}The growth incidence curve{p_end}
{p2colreset}{...}


{marker syntax}{...}
{title:Syntax}

{p 8 11 2}
{cmd:gicur} {it:var1} {it:var2} [{cmd:,} {it:options}]

{p 4 4 2}
{it:var1} is the variable of welfare of the first distribution (the first year), {it:var2} the one of the second distribution.{p_end}

{synoptset 26 tabbed}{...}
{synopthdr}
{synoptline}
{syntab:The two distributions}
{synopt:{opt file1(name)} {opt file2(name)}}the data of each distribution: a file, or an open frame; default: the data in memory{p_end}
{synopt:{opt hsize1(varname)} {opt hsize2(varname)}}size of the household; the results then count persons{p_end}
{synopt:{opt cond1(condition)} {opt cond2(condition)}}keep a part of the population, for example {cmd:cond1(zone==2)}{p_end}

{syntab:The curve}
{synopt:{opt min(#)} {opt max(#)}}the range of the percentiles; default 0 and 1{p_end}
{synopt:{opt xval(numlist)}}the curve at these values, in a table; no graph{p_end}
{synopt:{opt partition(#)}}the number of intervals; default 100{p_end}
{synopt:{opt level(#)}}the level of confidence; default 95{p_end}
{synopt:{opt conf(ts|lb|ub)}}a two-sided interval, or one bound; default {cmd:ts}{p_end}
{synopt:{opt lres(1)}}list the points of the curve{p_end}
{synopt:{opt dec(#)}}the decimals of this list{p_end}
{synopt:{opt sres(filename)}}save the points of the curve{p_end}
{synopt:{opt dgra(0)}}without the graph{p_end}
{synopt:{opt sgra(filename)}}save the graph{p_end}
{synopt:{opt egra(filename)}}export the graph as an image{p_end}
{synoptline}
{p 4 6 2}The sampling weight comes from {help svyset}.{p_end}


{marker description}{...}
{title:Description}

{pstd}
The growth incidence curve of Ravallion and Chen (2003) gives the growth rate at each rank of the population. Take the person at
the rank p in each year: the poorest 10%, the median... By how much did her income grow? {cmd:gicur} draws the curve
Q₂(p)/Q₁(p) − 1 with its confidence interval.{p_end}

{pstd}
At p = 1, the curve compares the highest income of each survey: one household in each sample; at p close to 0, the lowest ones.
These values say little about the population: draw the curve between the 5th and the 95th percentiles, with {cmd:min(0.05)} and
{cmd:max(0.95)}. The curve is the curve {cmd:crv(2)} of {help cpropoord}, which also gives the non-anonymous curve.{p_end}

{pstd}
Section 14.2 of the {browse "https://aabbdd12.github.io/SDASP3N/manual/DASP_MANUAL_V310.pdf#page=332":DASP 3.10 manual} gives the method and the examples.{p_end}

{marker options}{...}
{title:Options}

{dlgtab:The two distributions}

{phang}
{opt file1(name)} and {opt file2(name)} give the data of each distribution, for example two years: a stored file, or the
name of an open frame (Stata 16 or higher). By default, the data in memory, with the changes that are not saved.{p_end}

{phang}
{opt hsize1(varname)} and {opt hsize2(varname)} are the sizes of the households. The results then count persons, not
households.{p_end}

{phang}
{opt cond1(condition)} and {opt cond2(condition)} keep a part of the population of each distribution, for example
{cmd:cond1(zone==2)}.{p_end}

{dlgtab:The curve}

{phang}
{opt min(#)} and {opt max(#)} give the range of the percentiles: 0 and 1 by default.{p_end}

{phang}
{opt xval(numlist)} gives the curve at these values, in a table with its standard error, t, P>|t| and the confidence
interval, and no graph: one table for each value.{p_end}

{phang}
{opt partition(#)} is the number of intervals: 100 by default, so 101 points.{p_end}

{phang}
{opt level(#)} is the level of confidence, 95 by default, and {opt conf(ts|lb|ub)} the interval: two-sided, the default,
or one bound only.{p_end}

{phang}
{opt lres(1)} lists the points of the curve, with {opt dec(#)} decimals; {opt sres(filename)} saves them in a Stata file.
{opt dgra(0)} gives the points without the graph.{p_end}

{phang}
{opt sgra(filename)} saves the graph in the Stata format (*.gph); {opt egra(filename)} exports it (*.png, *.pdf, *.emf...).
The options of {help twoway_options} are accepted, for example {cmd:title()}.{p_end}


{marker remarks}{...}
{title:Remarks}

{pstd}
Each distribution takes its sampling design from {help svyset}, in its own file: the weight, the strata and the primary
sampling units. Without {cmd:svyset}, each observation has the same weight. When the two distributions come from the same
file, the covariance of the two estimates enters the standard errors.{p_end}

{pstd}
An observation with a missing value in a variable or a size is left out, with a message that gives the number of observations
left out.{p_end}


{marker results}{...}
{title:Stored results}

{p 0 4} With xval(): r(est), r(se), r(lb), r(ub), matrices with one column for each value: the estimate, its standard error and the bounds of its confidence interval; r(xval), the values. r(gr): the growth of the mean. {p_end}

{marker examples}{...}
{title:Examples}

{p 4 4 2}Each example runs by a click on the blue links under it: in the Command window, or in the dialog box filled with the same options.{p_end}

{p 0 4}{cmd:Example 1:}  The growth incidence curve between 1994 and 1998.{p_end}

sysuse bkf94I, clear
save file_1994, replace
sysuse bkf98I, clear
save file_1998, replace
gicur exppc exppc, file1(file_1994) hsize1(size) file2(file_1998) hsize2(size)

{txt}      (Example 1: {stata "dasp_examples ex_gicur_01":Run in Command Window} || {stata "dasp_examples ex_gicur_db_01":Run in Dialog Box})


{p 0 4}{cmd:Example 2:}  The same, from the percentile 0.05 to 0.95, with a lower bound.{p_end}

sysuse bkf94I, clear
save file_1994, replace
sysuse bkf98I, clear
save file_1998, replace
gicur exppc exppc, file1(file_1994) hsize1(size) file2(file_1998) hsize2(size) min(0.05) max(0.95) conf(lb)

{txt}      (Example 2: {stata "dasp_examples ex_gicur_02":Run in Command Window} || {stata "dasp_examples ex_gicur_db_02":Run in Dialog Box})


{marker references}{...}
{title:References}

{phang}
Ravallion, M. and S. Chen (2003). "Measuring Pro-poor Growth". {it:Economics Letters}, 78(1), 93-99.{p_end}


{marker authors}{...}
{title:Authors}

{pstd}
Abdelkrim Araar and Jean-Yves Duclos{p_end}

{pstd}
For a problem or a question, write to {browse "mailto:aabd@ecn.ulaval.ca":Abdelkrim Araar}.{p_end}
