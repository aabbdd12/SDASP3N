{smcl}
{* 22dec2026}{...}
{hline}
{hi:DASP 3.10: Distributive Analysis Stata Package}{right:{bf:PEP}}
help for {hi:cdf}{right:Dialog box: {bf:{dialog cdf}}}
{hline}

{title:Title}

{p2colset 5 11 13 2}{...}
{p2col:{bf:cdf} {hline 2}}Cumulative distribution functions{p_end}
{p2colreset}{...}


{marker syntax}{...}
{title:Syntax}

{p 8 16 2}
{cmd:cdf} {varlist} [{cmd:,} {it:options}]

{p 4 4 2}
{it:varlist} is one or several variables, for example the income per person. With {cmd:hgroup()}, give one variable
only.{p_end}

{synoptset 24 tabbed}{...}
{synopthdr}
{synoptline}
{syntab:The curves}
{synopt:{opth hs:ize(varname)}}size of the household; the results then count persons{p_end}
{synopt:{opth hg:roup(varname)}}one curve for each group{p_end}
{synopt:{opt pop(yes)}}with {cmd:hgroup()}, the curve of the population too{p_end}
{synopt:{opt min(#)} {opt max(#)}}the range of the horizontal axis{p_end}
{synopt:{opt part:ition(#|all)}}the points where the curves are computed{p_end}
{synopt:{opt dif(c1)}}each curve minus the first one{p_end}

{syntab:Confidence interval}
{synopt:{opt dci(yes)}}draw the confidence intervals{p_end}
{synopt:{opt level(#)}}the confidence level; default {cmd:level(95)}{p_end}
{synopt:{opt conf(ts|lb|ub)}}two-sided, the default, lower bound or upper bound{p_end}

{syntab:Values at given points}
{synopt:{opt xval(numlist)}}the curves at these values of y, in a table, with their standard errors{p_end}

{syntab:Results}
{synopt:{opt lres(1)}}show the points of the curves in a table{p_end}
{synopt:{opt dec(#)}}the decimals of that table{p_end}
{synopt:{opt sres(filename)}}save the points of the curves in a Stata file{p_end}

{syntab:Graph}
{synopt:{opt dgra(0)}}no graph; by default, the graph is drawn{p_end}
{synopt:{opt sgra(filename)}}save the graph in the format of Stata (*.gph){p_end}
{synopt:{opt egra(filename)}}export the graph: fig.png, fig.pdf, fig.emf...{p_end}
{synopt:{opt gcol(colours)}}the colours: vivid, the default, soft or gray{p_end}
{synopt:{it:twoway_options}}any option of {help twoway_options}{p_end}
{synoptline}
{p 4 6 2}The sampling weight comes from {help svyset}.{p_end}

{marker description}{...}
{title:Description}

{pstd}
{cmd:cdf} draws the cumulative distribution function F(y): the share of the population with an income of y or less, for every
value y from {cmd:min()} to {cmd:max()}. One curve for each variable of {it:varlist}, or one curve for each group of {cmd:hgroup()}.{p_end}

{pstd}
At a poverty line z, the distribution function is the headcount: F(z) = P(z; 0). A curve that is always above another one
means more poverty for every line in that range.{p_end}

{pstd}
Section 13.6 of the {browse "https://aabbdd12.github.io/SDASP3N/manual/DASP_MANUAL_V310.pdf#page=296":DASP 3.10 manual} gives the method
and the examples.{p_end}


{marker options}{...}
{title:Options}

{dlgtab:The curves}

{phang}
{opth hsize(varname)} is the size of the household. With it, each household counts as many times as it has members: the
curves are those of the persons, not of the households.{p_end}

{phang}
{opth hgroup(varname)} draws one curve for each group, for example rural and urban. With {cmd:hgroup()}, {it:varlist} has one
variable only. The labels of the values of the variable name the curves.{p_end}

{phang}
{opt pop(yes)}: with {cmd:hgroup()}, the curve of the population is drawn too, in black, with or without the confidence
intervals. By default, the curves of the groups only. With {cmd:dif(c1)}, each curve is then the difference with the population. In the dialog box, it is the first box of the tab Graphical Results.{p_end}

{phang}
{opt min(#)} is the lowest value of the horizontal axis; by default 0, or the lowest value of the data when it is negative.{p_end}

{phang}
{opt max(#)} is the highest value; by default, the 95th percentile of the variable, rounded (the highest one with several
variables).{p_end}

{phang}
{opt partition(#|all)} sets the points where the curves are computed. By default, {cmd:partition(100)}: 100 intervals of the same
width, so 101 points from {cmd:min()} to {cmd:max()}. With {cmd:partition(all)}, each value of the data is a point: the curve is
exact. {cmd:partition(all)} is for the curves without confidence intervals.{p_end}

{phang}
{opt dif(c1)} draws each curve minus the first one or, with {cmd:pop(yes)}, minus the population. It is for the curves
without confidence intervals.{p_end}

{dlgtab:Confidence interval}

{phang}
{opt dci(yes)} draws the confidence interval of each curve.{p_end}

{phang}
{opt level(#)} is the confidence level, in percent; by default 95.{p_end}

{phang}
{opt conf(ts|lb|ub)} is the kind of interval: two-sided, the default, or with a lower bound only, or with an upper bound only.{p_end}

{dlgtab:Values at given points}

{phang}
{opt xval(numlist)} gives the curves at these values of y, for example {cmd:xval(41099 82198)}: one table for each value, with the estimate, its standard error, t, P>|t| and the confidence interval of
{cmd:level()} and {cmd:conf()}. No graph is drawn. With {cmd:hgroup()} and {cmd:pop(yes)}, the last row of each table is the population, as the curve of the population. The options of the curves, {cmd:lres()}, {cmd:sres()}, {cmd:sgra()} and {cmd:egra()}, are not possible with {cmd:xval()}. Not with {cmd:dif()}. In the dialog box: Estimates,
Values at given points (a table).{p_end}

{dlgtab:Results}

{phang}
{opt lres(1)} shows the points of the curves in a table, with their confidence intervals when {cmd:dci(yes)} is given. For a
short table, use {cmd:partition()}, for example {cmd:partition(10)}.{p_end}

{phang}
{opt dec(#)} is the number of decimals of that table.{p_end}

{phang}
{opt sres(filename)} saves the points of the curves in a Stata file: one variable for the horizontal axis, then one variable
for each curve, each with its label.{p_end}

{dlgtab:Graph}

{phang}
{opt dgra(0)} gives no graph. By default, the graph is drawn.{p_end}

{phang}
{opt sgra(filename)} saves the graph in the format of Stata (*.gph).{p_end}

{phang}
{opt egra(filename)} exports the graph in the format of the extension of the file: fig.png, fig.pdf or fig.emf, for
example.{p_end}

{phang}
{opt gcol(colours)} sets the colours of the curves: {cmd:vivid}, the default, {cmd:soft} or {cmd:gray}, and an intensity from 1 to
100, for example {cmd:gcol(gray 80)}. The options of Stata {cmd:lcolor()}, {cmd:lpattern()} and {cmd:lwidth()} change the lines
one by one, in the order of the legend: {cmd:lcolor(gs9 navy red)}.{p_end}

{phang}
{it:twoway_options} are the options of {help twoway_options}: titles, axes, legend, and so on.{p_end}


{marker formula}{...}
{title:How it is calculated}

{pstd}
The function is a share of the population, a ratio of two totals of weights:{p_end}

             Σᵢ wᵢ I(yᵢ ≤ y)
      F(y) = ───────────────
                 Σᵢ wᵢ

{pstd}
where wᵢ is the sampling weight, times the size of the household with {cmd:hsize()}. At each value of the data, the curve
makes a small step. The standard error is that of a share, as in {help iprop}.{p_end}


{marker remarks}{...}
{title:Remarks}

{pstd}
The sampling design comes from {help svyset}: the weight, the strata and the primary sampling units. Without {cmd:svyset}, each
observation has the same weight and the sample is a simple random sample.{p_end}

{pstd}
An observation with a missing value in a variable of the command is left out, with a message that gives the number of observations
left out.{p_end}

{pstd}
The options {cmd:alpha()} and {cmd:type()} of the former versions are still read: with {cmd:alpha()} above 0, the command
draws the FGT curves of {help cfgt}.{p_end}


{marker examples}{...}
{title:Examples}

{p 4 4 2}Each example runs by a click on the blue links under it: in the Command window, or in the dialog box filled with the same options.{p_end}

{p 0 4}{cmd:Example 1:}  The distribution functions of the expenditure per person and per adult equivalent.{p_end}

sysuse bkf94I, clear
cdf exppc expeq, hsize(size)

{txt}      (Example 1: {stata "dasp_examples ex_cdf_01":Run in Command Window} || {stata "dasp_examples ex_cdf_db_01":Run in Dialog Box})


{p 0 4}{cmd:Example 2:}  The distribution functions of the two areas, at all the points.{p_end}

sysuse bkf94I, clear
cdf exppc, hsize(size) hgroup(zone) max(200000) partition(all)

{txt}      (Example 2: {stata "dasp_examples ex_cdf_02":Run in Command Window} || {stata "dasp_examples ex_cdf_db_02":Run in Dialog Box})


{p 0 4}{cmd:Example 3:}  The same, with confidence intervals.{p_end}

sysuse bkf94I, clear
cdf exppc, hsize(size) hgroup(zone) max(200000) dci(yes)

{txt}      (Example 3: {stata "dasp_examples ex_cdf_03":Run in Command Window} || {stata "dasp_examples ex_cdf_db_03":Run in Dialog Box})


{marker results}{...}
{title:Stored results}

{pstd}
{cmd:cdf} stores in {cmd:r()}:{p_end}

{synoptset 14 tabbed}{...}
{p2col 5 14 18 2: Scalars}{p_end}
{synopt:{cmd:r(points)}}the number of points of the curves{p_end}
{synopt:{cmd:r(min)}}the lowest value of the horizontal axis{p_end}
{synopt:{cmd:r(max)}}the highest value of the horizontal axis{p_end}

{p2col 5 14 18 2: Matrices}{p_end}
{synopt:{cmd:r(est)}}with {cmd:xval()}: the estimates, one row for each curve, one column for each value{p_end}
{synopt:{cmd:r(se)}}their standard errors{p_end}
{synopt:{cmd:r(lb)}, {cmd:r(ub)}}the bounds of their confidence intervals{p_end}

{p2col 5 14 18 2: Macros}{p_end}
{synopt:{cmd:r(xval)}}with {cmd:xval()}: the values{p_end}

{pstd}
With {cmd:xval()} and the standard errors, {cmd:cdf} also stores the estimates of its table in {cmd:e()}, as the indices do: {cmd:e(b)}, {cmd:e(se)} and {cmd:e(table)} (the rows b, se, t, pvalue, ll, ul, df and crit), one column for each curve and each value; with several values, each value is an equation, named by the value (p = 0.5 gives p_0_5:). Also {cmd:e(xval)}, the values, and {cmd:e(df_r)}, {cmd:e(level)}, {cmd:e(conf)}, {cmd:e(cmd)}, {cmd:e(title)}. Without {cmd:xval()}, {cmd:cdf} leaves {cmd:e()} as it was: the estimates of a regression, for example, stay.{p_end}


{marker references}{...}
{title:References}

{phang}
Duclos, J.-Y. and Araar, A. (2006). {it:Poverty and Equity: Measurement, Policy and Estimation with DAD}. New York: Springer;
Ottawa: International Development Research Centre.{p_end}


{marker authors}{...}
{title:Authors}

{pstd}
Abdelkrim Araar and Jean-Yves Duclos{p_end}

{pstd}
For a problem or a question, write to {browse "mailto:aabd@ecn.ulaval.ca":Abdelkrim Araar}.{p_end}
