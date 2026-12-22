{smcl}
{* 22dec2026}{...}
{hline}
{hi:DASP 3.10: Distributive Analysis Stata Package}{right:{bf:PEP}}
help for {hi:cpropoord}{right:Dialog box: {bf:{dialog cpropoord}}}
{hline}

{title:Title}

{p2colset 5 15 17 2}{...}
{p2col:{bf:cpropoord} {hline 2}}Dual pro-poor curves{p_end}
{p2colreset}{...}


{marker syntax}{...}
{title:Syntax}

{p 8 15 2}
{cmd:cpropoord} {it:var1} {it:var2} [{cmd:,} {it:options}]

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
{synopt:{opt crv(#)}}the curve: 1 to 6; default 1{p_end}
{synopt:{opt nona(initial|final)}}with one file: rank the two years by the first or by the second variable{p_end}
{synopt:{opt smooth(yes|no)}}with {cmd:nona()}: the expected value of the other variable; default {cmd:yes}{p_end}
{synopt:{opt band(#)}}the bandwidth of this regression; default: the rule of Silverman{p_end}
{synopt:{opt min(#)} {opt max(#)}}the range of the percentiles; default 0 and 1{p_end}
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
The dual curve looks at the ranks of the population. At the order 1, it compares the quantiles: the income of the person at the
rank p. At the order 2, it compares the generalised Lorenz curves: the incomes of the poorest p, added up and divided by the
population. {cmd:cpropoord} draws one of six curves, with its confidence interval:{p_end}

      crv(1)   Q₂(p) − Q₁(p)               absolutely pro-poor, at the order 1
      crv(2)   Q₂(p)/Q₁(p) − 1             absolutely, at the order 1: the growth incidence curve
      crv(3)   Q₂(p)/Q₁(p) − μ₂/μ₁         relatively, at the order 1
      crv(4)   GL₂(p) − GL₁(p)             absolutely, at the order 2
      crv(5)   GL₂(p)/GL₁(p) − 1           absolutely, at the order 2
      crv(6)   GL₂(p)/GL₁(p) − μ₂/μ₁       relatively, at the order 2

{pstd}
The anonymous curves compare the person at the rank p in each year: these are not the same persons. With panel data, the same
households are observed two times: {cmd:nona()} follows them.{p_end}

{pstd}
Section 14.4 of the {browse "https://aabbdd12.github.io/SDASP3N/manual/DASP_MANUAL_V310.pdf#page=339":DASP 3.10 manual} gives the method and the examples.{p_end}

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
{opt crv(#)} chooses the curve, from 1 to 6, as in the table above: 1 by default.{p_end}

{phang}
{opt nona(initial|final)}: with panel data in one file, the two years are ranked by the income of the first year,
{cmd:initial}, or of the second one, {cmd:final}. Did the households that were poor in the first year gain?{p_end}

{phang}
{opt smooth(yes|no)}: with {cmd:nona()}, the income of the other year is replaced by its expected value given the income
that ranks: a local regression of degree 2, as in {help cnpe}, with the bandwidth {opt band(#)} (by default, the rule of
Silverman). The standard error takes into account the estimation of the rank, of this regression and of the means. With
{cmd:smooth(no)}, the curve at a rank is the value of one household.{p_end}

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

{p 0 4} With xval(): r(est), r(se), r(lb), r(ub), matrices with one column for each value: the estimate, its standard error and the bounds of its confidence interval; r(xval), the values. r(gr): the growth of the mean. {p_end}

{pstd}
With {cmd:xval()} and the standard errors, {cmd:cpropoord} also stores the estimates of its table in {cmd:e()}, as the indices do: {cmd:e(b)}, {cmd:e(se)} and {cmd:e(table)} (the rows b, se, t,
pvalue, ll, ul, df and crit), the difference, one column for each value; with several values, each value is an equation, named by the value (p = 0.5 gives p_0_5:). Also {cmd:e(xval)}, the values, and
{cmd:e(df_r)}, {cmd:e(level)}, {cmd:e(conf)}, {cmd:e(cmd)}, {cmd:e(title)}. Without {cmd:xval()}, {cmd:cpropoord} leaves {cmd:e()} as it was: the estimates of a regression, for example, stay.{p_end}

{marker examples}{...}
{title:Examples}

{p 4 4 2}Each example runs by a click on the blue links under it: in the Command window, or in the dialog box filled with the same options.{p_end}

{p 0 4}{cmd:Example 1:}  The dual pro-poor curve of order 1, up to the percentile 0.9.{p_end}

sysuse bkf94I, clear
save file_1994, replace
sysuse bkf98I, clear
save file_1998, replace
cpropoord exppc exppc, file1(file_1994) hsize1(size) file2(file_1998) hsize2(size) crv(1) max(0.9)

{txt}      (Example 1: {stata "dasp_examples ex_cpropoord_01":Run in Command Window} || {stata "dasp_examples ex_cpropoord_db_01":Run in Dialog Box})


{p 0 4}{cmd:Example 2:}  The relative curve of order 1.{p_end}

sysuse bkf94I, clear
save file_1994, replace
sysuse bkf98I, clear
save file_1998, replace
cpropoord exppc exppc, file1(file_1994) hsize1(size) file2(file_1998) hsize2(size) crv(3)

{txt}      (Example 2: {stata "dasp_examples ex_cpropoord_02":Run in Command Window} || {stata "dasp_examples ex_cpropoord_db_02":Run in Dialog Box})


{p 0 4}{cmd:Example 3:}  The relative curve of order 2, with a lower bound.{p_end}

sysuse bkf94I, clear
save file_1994, replace
sysuse bkf98I, clear
save file_1998, replace
cpropoord exppc exppc, file1(file_1994) hsize1(size) file2(file_1998) hsize2(size) crv(6) conf(lb)

{txt}      (Example 3: {stata "dasp_examples ex_cpropoord_03":Run in Command Window} || {stata "dasp_examples ex_cpropoord_db_03":Run in Dialog Box})


{p 0 4}{cmd:Example 4:}  The non-anonymous curve of one file: the same households.{p_end}

sysuse bkf98I, clear
cpropoord exppc exppcz, hsize1(size) hsize2(size) crv(2) nona(initial)

{txt}      (Example 4: {stata "dasp_examples ex_cpropoord_04":Run in Command Window} || {stata "dasp_examples ex_cpropoord_db_04":Run in Dialog Box})


{marker references}{...}
{title:References}

{phang}
Duclos, J.-Y. (2009). "What is Pro-poor?". {it:Social Choice and Welfare}, 32(1), 37-58.{p_end}

{phang}
Ravallion, M. and S. Chen (2003). "Measuring Pro-poor Growth". {it:Economics Letters}, 78(1), 93-99.{p_end}


{marker authors}{...}
{title:Authors}

{pstd}
Abdelkrim Araar and Jean-Yves Duclos{p_end}

{pstd}
For a problem or a question, write to {browse "mailto:aabd@ecn.ulaval.ca":Abdelkrim Araar}.{p_end}
