{smcl}
{* 22dec2026}{...}
{hline}
{hi:DASP 3.10: Distributive Analysis Stata Package}{right:{bf:PEP}}
help for {hi:cfgt}{right:Dialog box: {bf:{dialog cfgt}}}
{hline}

{title:Title}

{p2colset 5 13 15 2}{...}
{p2col:{bf:cfgt} {hline 2}}FGT curves: a poverty index at every poverty line{p_end}
{p2colreset}{...}


{marker syntax}{...}
{title:Syntax}

{p 8 13 2}
{cmd:cfgt} {varlist} [{cmd:,} {it:options}]

{synoptset 24 tabbed}{...}
{synopthdr}
{synoptline}
{syntab:Main}
{synopt:{opth hs:ize(varname)}}size of the household, to count persons{p_end}
{synopt:{opth hg:roup(varname)}}one curve for each group{p_end}
{synopt:{opt pop(yes)}}with {cmd:hgroup()}, the curve of the population too{p_end}
{synopt:{opt al:pha(#)}}the parameter of the FGT index; default {cmd:alpha(0)}{p_end}
{synopt:{opt type(nor|not)}}normalised curves, the default, or not normalised{p_end}
{synopt:{opt min(#)}}the lowest poverty line of the curves{p_end}
{synopt:{opt max(#)}}the highest poverty line of the curves{p_end}
{synopt:{opt part:ition(#|all)}}the points where the curves are computed{p_end}
{synopt:{opt dif(c1)}}the differences between the first curve and the others{p_end}

{syntab:Confidence interval}
{synopt:{opt dci(yes)}}draw the confidence intervals{p_end}
{synopt:{opt level(#)}}the confidence level; default {cmd:level(95)}{p_end}
{synopt:{opt conf(ts|lb|ub)}}two-sided, the default, lower bound or upper bound{p_end}

{syntab:Values at given points}
{synopt:{opt xval(numlist)}}the curves at these values of z, the poverty line, in a table, with their standard errors{p_end}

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
{cmd:cfgt} draws the FGT index P(z; alpha) as a function of the poverty line z, from {cmd:min()} to {cmd:max()}: one curve for each
variable of {it:varlist}, or one curve for each group of {cmd:hgroup()}. With {cmd:alpha(0)}, the curve gives the headcount at each line:
it is the distribution function of the variable.{p_end}

{pstd}
If the curve of a distribution stays below that of another one at every line between {cmd:min()} and {cmd:max()}, the first
distribution has less poverty for every line in that range, and for every poverty index of order alpha + 1: this is poverty
dominance of order alpha + 1.{p_end}

{pstd}
Section 10.2 of the {browse "https://aabbdd12.github.io/SDASP3N/manual/DASP_MANUAL_V310.pdf#page=220":DASP 3.10 manual} gives the method
and the examples.{p_end}


{marker options}{...}
{title:Options}

{dlgtab:Main}

{phang}
{opth hsize(varname)} is the size of the household. With it, each household counts as many times as it has members: the
curves are those of the persons, not of the households.{p_end}

{phang}
{opth hgroup(varname)} draws one curve for each group, for example rural and urban. With {cmd:hgroup()}, {it:varlist} has one
variable only. The labels of the values of the variable name the curves.{p_end}

{phang}
{opt pop(yes)}: with {cmd:hgroup()}, the curve of the population is drawn too, in black, with or without the confidence
intervals. By default, the curves of the groups only. With {cmd:dif(c1)}, each curve is then the difference with the population.{p_end}

{phang}
{opt alpha(#)} is the parameter of the FGT index, 0 or more: 0 for the headcount, the default, 1 for the poverty gap, 2 for the
squared poverty gap.{p_end}

{phang}
{opt type(nor|not)}: with {cmd:nor}, the default, the gap of a poor person, z - y, is divided by the line z. With {cmd:not}, it is
not divided.{p_end}

{phang}
{opt min(#)} is the lowest poverty line of the curves; by default 0, or the lowest value of the data when it is negative.{p_end}

{phang}
{opt max(#)} is the highest poverty line; by default, the 95th percentile of the variable, rounded (the highest one with several
variables).{p_end}

{phang}
{opt partition(#|all)} sets the points where the curves are computed. By default, {cmd:partition(100)}: 100 intervals of the same
width, so 101 points from {cmd:min()} to {cmd:max()}. With {cmd:partition(all)}, each value of the data is a point: the curve is
exact. {cmd:partition(all)} is for the curves without confidence intervals.{p_end}

{phang}
{opt dif(c1)} draws the difference between the first curve and each of the others. It is for the curves without confidence
intervals; {help dicfgt} gives the confidence interval of a difference.{p_end}

{dlgtab:Confidence interval}

{phang}
{opt dci(yes)} draws the confidence interval of each curve.{p_end}

{phang}
{opt level(#)} is the confidence level, in percent; by default 95.{p_end}

{phang}
{opt conf(ts|lb|ub)} is the kind of interval: two-sided, the default, or with a lower bound only, or with an upper bound only.{p_end}

{dlgtab:Values at given points}

{phang}
{opt xval(numlist)} gives the curves at these values of z, the poverty line, for example {cmd:xval(41099 50000)}: one table for each value, with the estimate, its standard error, t, P>|t| and the
confidence interval of {cmd:level()} and {cmd:conf()}. No graph is drawn. With {cmd:hgroup()} and {cmd:pop(yes)}, the last row of each table is the population, as the curve of the population. The options of the curves, {cmd:lres()}, {cmd:sres()}, {cmd:sgra()} and {cmd:egra()}, are not possible with {cmd:xval()}. Not with {cmd:dif()}:
{help dicfgt} gives a difference at a line, with its standard error. In the dialog box: Estimates, Values at given points (a table).{p_end}

{dlgtab:Results}

{phang}
{opt lres(1)} shows the points of the curves in a table, with their confidence intervals when {cmd:dci(yes)} is given. For a
short table, use {cmd:partition()}, for example {cmd:partition(10)}.{p_end}

{phang}
{opt dec(#)} is the number of decimals of that table: by default 4, or 2 for large numbers.{p_end}

{phang}
{opt sres(filename)} saves the points of the curves in a Stata file: one variable for the lines, then one variable for each
curve, each with its label.{p_end}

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

{p 0 4}{cmd:Example 1:}  The FGT curves of the expenditure per person and per adult equivalent.{p_end}

sysuse bkf94I, clear
cfgt exppc expeq, hsize(size) min(0) max(100000)

{txt}      (Example 1: {stata "dasp_examples ex_cfgt_01":Run in Command Window} || {stata "dasp_examples ex_cfgt_db_01":Run in Dialog Box})


{p 0 4}{cmd:Example 2:}  The poverty gap curves of the two areas, at all the points.{p_end}

sysuse bkf94I, clear
cfgt exppc, hsize(size) hgroup(zone) alpha(1) min(0) max(100000) partition(all)

{txt}      (Example 2: {stata "dasp_examples ex_cfgt_02":Run in Command Window} || {stata "dasp_examples ex_cfgt_db_02":Run in Dialog Box})


{p 0 4}{cmd:Example 3:}  The headcount curves of the two areas, with confidence intervals.{p_end}

sysuse bkf94I, clear
cfgt exppc, hsize(size) hgroup(zone) min(0) max(100000) dci(yes)

{txt}      (Example 3: {stata "dasp_examples ex_cfgt_03":Run in Command Window} || {stata "dasp_examples ex_cfgt_db_03":Run in Dialog Box})


{p 0 4}{cmd:Example 4:}  The difference between the curves of the two areas.{p_end}

sysuse bkf94I, clear
cfgt exppc, hsize(size) hgroup(zone) min(0) max(100000) dif(c1)

{txt}      (Example 4: {stata "dasp_examples ex_cfgt_04":Run in Command Window} || {stata "dasp_examples ex_cfgt_db_04":Run in Dialog Box})


{marker results}{...}
{title:Stored results}

{pstd}
{cmd:cfgt} stores in {cmd:r()}:{p_end}

{synoptset 16 tabbed}{...}
{p2col 5 16 20 2: Scalars}{p_end}
{synopt:{cmd:r(points)}}the number of points of the curves{p_end}
{synopt:{cmd:r(min)}}the lowest poverty line{p_end}
{synopt:{cmd:r(max)}}the highest poverty line{p_end}

{p2col 5 14 18 2: Matrices}{p_end}
{synopt:{cmd:r(est)}}with {cmd:xval()}: the estimates, one row for each curve, one column for each value{p_end}
{synopt:{cmd:r(se)}}their standard errors{p_end}
{synopt:{cmd:r(lb)}, {cmd:r(ub)}}the bounds of their confidence intervals{p_end}

{p2col 5 14 18 2: Macros}{p_end}
{synopt:{cmd:r(xval)}}with {cmd:xval()}: the values{p_end}

{pstd}
With {cmd:xval()} and the standard errors, {cmd:cfgt} also stores the estimates of its table in {cmd:e()}, as the indices do: {cmd:e(b)}, {cmd:e(se)} and {cmd:e(table)} (the rows b, se, t, pvalue, ll, ul, df and crit), one column for each curve and each value; with several values, each value is an equation, named by the value (p = 0.5 gives p_0_5:). Also {cmd:e(xval)}, the values, and {cmd:e(df_r)}, {cmd:e(level)}, {cmd:e(conf)}, {cmd:e(cmd)}, {cmd:e(title)}. Without {cmd:xval()}, {cmd:cfgt} leaves {cmd:e()} as it was: the estimates of a regression, for example, stay.{p_end}


{marker references}{...}
{title:References}

{phang}
Duclos, J.-Y. and Araar, A. (2006). {it:Poverty and Equity: Measurement, Policy and Estimation with DAD}. New York: Springer;
Ottawa: International Development Research Centre.{p_end}

{phang}
Foster, J., Greer, J. and Thorbecke, E. (1984). "A Class of Decomposable Poverty Measures". {it:Econometrica}, 52(3),
761-776.{p_end}

{phang}
Jenkins, S. P. and Lambert, P. J. (1997). "Three 'I's of Poverty Curves, with an Analysis of UK Poverty Trends".
{it:Oxford Economic Papers}, 49(3), 317-327.{p_end}

{phang}
Shorrocks, A. F. (1983). "Ranking Income Distributions". {it:Economica}, 50(197), 3-17.{p_end}


{marker authors}{...}
{title:Authors}

{pstd}
Abdelkrim Araar and Jean-Yves Duclos{p_end}

{pstd}
For a problem or a question, write to {browse "mailto:aabd@ecn.ulaval.ca":Abdelkrim Araar}.{p_end}
