{smcl}
{* 22dec2026}{...}
{hline}
{hi:DASP 3.10: Distributive Analysis Stata Package}{right:{bf:PEP}}
help for {hi:cpropoorp}{right:Dialog box: {bf:{dialog cpropoorp}}}
{hline}

{title:Title}

{p2colset 5 15 17 2}{...}
{p2col:{bf:cpropoorp} {hline 2}}Primal pro-poor curves{p_end}
{p2colreset}{...}


{marker syntax}{...}
{title:Syntax}

{p 8 15 2}
{cmd:cpropoorp} {it:var1} {it:var2} [{cmd:,} {it:options}]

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
{synopt:{opt order(#)}}the order: 1, 2 or 3; default 1{p_end}
{synopt:{opt app(abs|rel)}}the absolute or the relative curve; default {cmd:abs}{p_end}
{synopt:{opt cons(#)}}with {cmd:app(abs)}: the amount added to the line of the second distribution; default 0{p_end}
{synopt:{opt min(#)} {opt max(#)}}the range of the poverty lines; default 0 and the higher of the two 95th percentiles{p_end}
{synopt:{opt xval(numlist)}}the curve at these values, in a table; no graph{p_end}
{synopt:{opt partition(#)}}the number of intervals; default 100{p_end}
{synopt:{opt level(#)}}the level of confidence; default 95{p_end}
{synopt:{opt conf(ts|lb|ub)}}a two-sided interval, or one bound; default {cmd:ts}{p_end}
{synopt:{opt lres(1)}}list the points of the curve{p_end}
{synopt:{opt dec(#)}}the decimals of this list{p_end}
{synopt:{opt sres(filename)}}save the points of the curve{p_end}
{synopt:{opt dgra(0)}}without the graph{p_end}
{synopt:{opt dhol(0)}}without the line at 0{p_end}
{synopt:{opt sgra(filename)}}save the graph{p_end}
{synopt:{opt egra(filename)}}export the graph as an image{p_end}
{synoptline}
{p 4 6 2}The sampling weight comes from {help svyset}.{p_end}


{marker description}{...}
{title:Description}

{pstd}
The primal curve looks at poverty itself. For each poverty line z, {cmd:cpropoorp} gives the change of the FGT index between the two
distributions, with its confidence interval. If poverty falls for all the lines that we can accept, the growth is pro-poor,
whatever the line.{p_end}

{pstd}
The order of the curve gives the index: α is the order minus 1. The {it:absolute} curve compares the two distributions at the same
line, or at a line higher by an amount m in the second distribution ({cmd:cons()}). The {it:relative} curve, {cmd:app(rel)}, moves
the line of the second distribution with the mean.{p_end}

{pstd}
Section 14.3 of the {browse "https://aabbdd12.github.io/SDASP3N/manual/DASP_MANUAL_V310.pdf#page=335":DASP 3.10 manual} gives the method and the examples.{p_end}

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
{opt order(#)} is the order of the curve: 1, the headcount, the default; 2, the poverty gap; 3, the squared gap.{p_end}

{phang}
{opt app(abs|rel)}: {cmd:abs}, the absolute curve, the default; {cmd:rel}, the relative curve: the line of the second
distribution moves with the mean. {opt cons(#)}, with {cmd:app(abs)}, adds an amount to the line of the second distribution: 0 by
default.{p_end}

{phang}
{opt min(#)} and {opt max(#)} give the range of the poverty lines: by default, from 0 to the higher of the 95th percentiles of
the two distributions, a round number.{p_end}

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
{opt dhol(0)} draws the curve without the horizontal line at 0.{p_end}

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

{p 0 4} With xval(): r(est), r(se), r(lb), r(ub), matrices with one column for each value: the estimate, its standard error and the bounds of its confidence interval; r(xval), the values. {p_end}

{pstd}
With {cmd:xval()} and the standard errors, {cmd:cpropoorp} also stores the estimates of its table in {cmd:e()}, as the indices do: {cmd:e(b)}, {cmd:e(se)} and {cmd:e(table)} (the rows b, se, t,
pvalue, ll, ul, df and crit), the difference, one column for each value; with several values, each value is an equation, named by the value (p = 0.5 gives p_0_5:). Also {cmd:e(xval)}, the values, and
{cmd:e(df_r)}, {cmd:e(level)}, {cmd:e(conf)}, {cmd:e(cmd)}, {cmd:e(title)}. Without {cmd:xval()}, {cmd:cpropoorp} leaves {cmd:e()} as it was: the estimates of a regression, for example, stay.{p_end}

{marker examples}{...}
{title:Examples}

{p 4 4 2}Each example runs by a click on the blue links under it: in the Command window, or in the dialog box filled with the same options.{p_end}

{p 0 4}{cmd:Example 1:}  The primal pro-poor curve: the change of the headcount at each line.{p_end}

sysuse bkf94I, clear
save file_1994, replace
sysuse bkf98I, clear
save file_1998, replace
cpropoorp exppc exppc, file1(file_1994) hsize1(size) file2(file_1998) hsize2(size) max(60000)

{txt}      (Example 1: {stata "dasp_examples ex_cpropoorp_01":Run in Command Window} || {stata "dasp_examples ex_cpropoorp_db_01":Run in Dialog Box})


{p 0 4}{cmd:Example 2:}  The relative curve.{p_end}

sysuse bkf94I, clear
save file_1994, replace
sysuse bkf98I, clear
save file_1998, replace
cpropoorp exppc exppc, file1(file_1994) hsize1(size) file2(file_1998) hsize2(size) max(60000) app(rel)

{txt}      (Example 2: {stata "dasp_examples ex_cpropoorp_02":Run in Command Window} || {stata "dasp_examples ex_cpropoorp_db_02":Run in Dialog Box})


{p 0 4}{cmd:Example 3:}  The relative curve of order 2, with an upper bound.{p_end}

sysuse bkf94I, clear
save file_1994, replace
sysuse bkf98I, clear
save file_1998, replace
cpropoorp exppc exppc, file1(file_1994) hsize1(size) file2(file_1998) hsize2(size) max(60000) app(rel) order(2) conf(ub)

{txt}      (Example 3: {stata "dasp_examples ex_cpropoorp_03":Run in Command Window} || {stata "dasp_examples ex_cpropoorp_db_03":Run in Dialog Box})


{p 0 4}{cmd:Example 4:}  The towns and the villages of one file.{p_end}

sysuse bkf94I, clear
cpropoorp exppc exppc, hsize1(size) hsize2(size) cond1(zone==1) cond2(zone==2) max(60000)

{txt}      (Example 4: {stata "dasp_examples ex_cpropoorp_04":Run in Command Window} || {stata "dasp_examples ex_cpropoorp_db_04":Run in Dialog Box})


{marker references}{...}
{title:References}

{phang}
Duclos, J.-Y. (2009). "What is Pro-poor?". {it:Social Choice and Welfare}, 32(1), 37-58.{p_end}


{marker authors}{...}
{title:Authors}

{pstd}
Abdelkrim Araar and Jean-Yves Duclos{p_end}

{pstd}
For a problem or a question, write to {browse "mailto:aabd@ecn.ulaval.ca":Abdelkrim Araar}.{p_end}
