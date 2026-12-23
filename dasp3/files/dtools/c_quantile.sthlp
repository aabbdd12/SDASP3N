{smcl}
{* 22dec2026}{...}
{hline}
{hi:DASP 3.10: Distributive Analysis Stata Package}{right:{bf:PEP}}
help for {hi:c_quantile}{right:Dialog box: {bf:{dialog c_quantile}}}
{hline}

{title:Title}

{p2colset 5 18 20 2}{...}
{p2col:{bf:c_quantile} {hline 2}}Quantile curves{p_end}
{p2colreset}{...}


{marker syntax}{...}
{title:Syntax}

{p 8 16 2}
{cmd:c_quantile} {varlist} [{cmd:,} {it:options}]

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
{synopt:{opt min(#)} {opt max(#)}}the range of the percentiles, between 0 and 1; default 0 and 1{p_end}
{synopt:{opt part:ition(#|all)}}the points where the curves are computed{p_end}
{synopt:{opt type(nor|abs)}}the quantiles divided by the mean, or minus the mean{p_end}
{synopt:{opt approx(0|1)}}between two values of the data: a straight line (1), the default, or the exact definition (0){p_end}
{synopt:{opt dif(c1)}}each curve minus the first one{p_end}

{syntab:Confidence interval}
{synopt:{opt dci(yes)}}draw the confidence intervals{p_end}
{synopt:{opt level(#)}}the confidence level; default {cmd:level(95)}{p_end}
{synopt:{opt conf(ts|lb|ub)}}two-sided, the default, lower bound or upper bound{p_end}

{syntab:Values at given points}
{synopt:{opt xval(numlist)}}the curves at these values of p, in a table, with their standard errors{p_end}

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
{cmd:c_quantile} draws the quantile curve Q(p): rank the persons from the poorest to the richest; Q(p) is the income of the
person at the rank p, for every p from {cmd:min()} to {cmd:max()}. Q(0.5) is the median. One curve for each variable of
{it:varlist}, or one curve for each group of {cmd:hgroup()}.{p_end}

{pstd}
Each curve has its own ranks: the person at the rank 0.8 of one variable is perhaps not the one at the rank 0.8 of another. The
vertical distance between two curves compares two distributions; for the change of each household, see {help cnpe}.{p_end}

{pstd}
Section 13.7 of the {browse "https://aabbdd12.github.io/SDASP3N/manual/DASP_MANUAL_V310.pdf#page=299":DASP 3.10 manual} gives the method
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
{opt min(#)} is the lowest percentile of the curves, between 0 and 1; by default 0.{p_end}

{phang}
{opt max(#)} is the highest percentile; by default 1. With {cmd:max(0.95)}, the few highest values do not flatten the curve.{p_end}

{phang}
{opt partition(#|all)} sets the points where the curves are computed. By default, {cmd:partition(100)}: 100 intervals of the same
width, so 101 points from {cmd:min()} to {cmd:max()}. With {cmd:partition(all)}, each value of the data is a point: the curve is
exact. {cmd:partition(all)} is for the curves without confidence intervals.{p_end}

{phang}
{opt type(nor|abs)} gives the quantiles divided by the mean of their curve, with {cmd:nor}, or minus that mean, with
{cmd:abs}. By default, the quantiles.{p_end}

{phang}
{opt approx(0|1)} says what the curve does between two values of the data. With {cmd:approx(1)}, the default, it follows a straight
line. With {cmd:approx(0)}, there is no approximation: Q(p) is the lowest value y with F(y) >= p, so it is always a value of the data, and the
curve goes up by steps. This is the median of {help ipov} with {cmd:opl(median)}, and the quantiles of {help ineq} with {cmd:index(qr)}. In a large survey, the two curves are almost the
same; with few observations, they are different. In the dialog box: Between two values of the data.{p_end}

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
{opt xval(numlist)} gives the curves at these values of p, between 0 and 1, for example {cmd:xval(0.1 0.5 0.9)}: one table for each value, with the estimate, its standard error, t, P>|t| and the
confidence interval of {cmd:level()} and {cmd:conf()}. No graph is drawn. With {cmd:hgroup()} and {cmd:pop(yes)}, the last row of each table is the population, as the curve of the population. The
options of the curves, {cmd:lres()}, {cmd:sres()}, {cmd:sgra()} and {cmd:egra()}, are not possible with {cmd:xval()}. Not with {cmd:dif()}. In the
dialog box: Estimates, Values at given points (a table).{p_end}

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
The quantile is the inverse of the distribution function: Q(p) is the income y with F(y) = p. In the data, F goes up by jumps, and most often no
income has exactly F(y) = p. By default, the command follows a straight line between the income just below and the one just above. With {cmd:approx(0)}, it takes the one just above. For example, the
incomes 1, 2, 3 and 10 have the shares 0.25, 0.5, 0.75 and 1. The quantile Q(0.6) is 2 + 0.4 x (3 - 2) = 2.4 by default, and 3 with {cmd:approx(0)}. The standard error of a quantile is that of the
share below it, divided by the density at
this income:{p_end}

{p 8 8 2}SE(Q(p)) = SE(F(Q(p))) / f(Q(p)){p_end}

{pstd}
where f is the density of {help cdensity}, with the bandwidth of Silverman (1986). Where there are few persons, the density is
low and the quantile is not precise.{p_end}


{marker remarks}{...}
{title:Remarks}

{pstd}
The sampling design comes from {help svyset}: the weight, the strata and the primary sampling units. Without {cmd:svyset}, each
observation has the same weight and the sample is a simple random sample.{p_end}

{pstd}
An observation with a missing value in a variable of the command is left out, with a message that gives the number of observations
left out.{p_end}


{marker examples}{...}
{title:Examples}

{p 4 4 2}Each example runs by a click on the blue links under it: in the Command window, or in the dialog box filled with the same options.{p_end}

{p 0 4}{cmd:Example 1:}  The quantile curves of the two areas, at all the points.{p_end}

sysuse bkf94I, clear
c_quantile exppc, hsize(size) hgroup(zone) max(0.95) partition(all)

{txt}      (Example 1: {stata "dasp_examples ex_c_quantile_01":Run in Command Window} || {stata "dasp_examples ex_c_quantile_db_01":Run in Dialog Box})


{p 0 4}{cmd:Example 2:}  The same, normalised by the mean.{p_end}

sysuse bkf94I, clear
c_quantile exppc, hsize(size) hgroup(zone) max(0.95) type(nor)

{txt}      (Example 2: {stata "dasp_examples ex_c_quantile_02":Run in Command Window} || {stata "dasp_examples ex_c_quantile_db_02":Run in Dialog Box})


{p 0 4}{cmd:Example 3:}  The same, with confidence intervals.{p_end}

sysuse bkf94I, clear
c_quantile exppc, hsize(size) hgroup(zone) max(0.95) dci(yes)

{txt}      (Example 3: {stata "dasp_examples ex_c_quantile_03":Run in Command Window} || {stata "dasp_examples ex_c_quantile_db_03":Run in Dialog Box})


{p 0 4}{cmd:Example 4:}  The median of each area by its definition, a value of the data, with its standard error.{p_end}

sysuse bkf94I, clear
c_quantile exppc, hsize(size) hgroup(zone) xval(0.5) approx(0)

{txt}      (Example 4: {stata "dasp_examples ex_c_quantile_04":Run in Command Window} || {stata "dasp_examples ex_c_quantile_db_04":Run in Dialog Box})


{marker results}{...}
{title:Stored results}

{pstd}
{cmd:c_quantile} stores in {cmd:r()}:{p_end}

{synoptset 14 tabbed}{...}
{p2col 5 14 18 2: Scalars}{p_end}
{synopt:{cmd:r(points)}}the number of points of the curves{p_end}
{synopt:{cmd:r(min)}}the lowest percentile{p_end}
{synopt:{cmd:r(max)}}the highest percentile{p_end}

{p2col 5 14 18 2: Matrices}{p_end}
{synopt:{cmd:r(est)}}with {cmd:xval()}: the estimates, one row for each curve, one column for each value{p_end}
{synopt:{cmd:r(se)}}their standard errors{p_end}
{synopt:{cmd:r(lb)}, {cmd:r(ub)}}the bounds of their confidence intervals{p_end}

{p2col 5 14 18 2: Macros}{p_end}
{synopt:{cmd:r(xval)}}with {cmd:xval()}: the values{p_end}

{pstd}
With {cmd:xval()} and the standard errors, {cmd:c_quantile} also stores the estimates of its table in {cmd:e()}, as the indices do: {cmd:e(b)}, {cmd:e(se)} and {cmd:e(table)} (the rows b, se, t,
pvalue, ll, ul, df and crit), one column for each curve and each value; with several values, each value is an equation, named by the value (p = 0.5 gives p_0_5:). Also {cmd:e(xval)}, the values, and
{cmd:e(df_r)}, {cmd:e(level)}, {cmd:e(conf)}, {cmd:e(cmd)}, {cmd:e(title)}. Without {cmd:xval()}, {cmd:c_quantile} leaves {cmd:e()} as it was: the estimates of a regression, for example, stay.{p_end}


{marker references}{...}
{title:References}

{phang}
Duclos, J.-Y. and Araar, A. (2006). {it:Poverty and Equity: Measurement, Policy and Estimation with DAD}. New York: Springer;
Ottawa: International Development Research Centre.{p_end}

{phang}
Silverman, B. W. (1986). {it:Density Estimation for Statistics and Data Analysis}. London: Chapman and Hall.{p_end}


{marker authors}{...}
{title:Authors}

{pstd}
Abdelkrim Araar and Jean-Yves Duclos{p_end}

{pstd}
For a problem or a question, write to {browse "mailto:aabd@ecn.ulaval.ca":Abdelkrim Araar}.{p_end}
