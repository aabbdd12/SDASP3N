{smcl}
{* 22dec2026}{...}
{hline}
{hi:DASP 3.10: Distributive Analysis Stata Package}{right:{bf:PEP}}
help for {hi:cpoverty}{right:Dialog box: {bf:{dialog cpoverty}}}
{hline}

{title:Title}

{p2colset 5 17 19 2}{...}
{p2col:{bf:cpoverty} {hline 2}}Poverty gap curves and cumulative poverty gap (TIP) curves{p_end}
{p2colreset}{...}


{marker syntax}{...}
{title:Syntax}

{p 8 17 2}
{cmd:cpoverty} {varlist}{cmd:,} {opt pl:ine(#)} [{it:options}]

{synoptset 24 tabbed}{...}
{synopthdr}
{synoptline}
{syntab:Main}
{synopt:{opth hs:ize(varname)}}size of the household; the curves then count persons{p_end}
{synopt:{opth hg:roup(varname)}}one curve for each group{p_end}
{synopt:{opt pop(yes)}}with {cmd:hgroup()}, the curve of the population too{p_end}
{p2coldent:* {opt pl:ine(#)}}the poverty line{p_end}
{synopt:{opt curve(pg|cpg)}}the poverty gap at each percentile, the default, or the cumulative gaps{p_end}
{synopt:{opt type(nor|not)}}the gaps divided by the line, the default, or not{p_end}
{synopt:{opt approx(0|1)}}the quantiles between two values of the data: a straight line (1), the default, or the exact definition (0){p_end}
{synopt:{opt min(#)}}the lowest percentile, between 0 and 1; default {cmd:min(0)}{p_end}
{synopt:{opt max(#)}}the highest percentile; default {cmd:max(1)}{p_end}
{synopt:{opt part:ition(#|all)}}the points where the curves are computed; default {cmd:partition(100)}{p_end}
{synopt:{opt dif(c1)}}the differences between the first curve and the others{p_end}

{syntab:Confidence interval}
{synopt:{opt dci(yes)}}draw the confidence interval of each curve{p_end}
{synopt:{opt level(#)}}the confidence level, in percent; default {cmd:level(95)}{p_end}
{synopt:{opt conf(ts|lb|ub)}}two-sided, the default, or with a lower or an upper bound only{p_end}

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
{p 4 6 2}* This option is required.{p_end}
{p 4 6 2}The sampling weight comes from {help svyset}.{p_end}


{marker description}{...}
{title:Description}

{pstd}
With one poverty line, three questions remain. How many persons are poor? How far are they from the line? Are some of them much
farther than the others? {cmd:cpoverty} shows the three answers in one graph.{p_end}

{phang2}
{bf:The poverty gap curve}, {cmd:curve(pg)}: at the percentile p, the gap of the person at that rank, g(p) = max(0, z - Q(p)),
where Q(p) is the quantile of the living standard at p. With {cmd:type(nor)}, the gap is divided by the line z.{p_end}

{phang2}
{bf:The cumulative poverty gap curve}, {cmd:curve(cpg)}: at the percentile p, the sum of the gaps of the poorest p of the
population, divided by its size. This is the TIP curve of Jenkins and Lambert (1997), for "Three I's of Poverty": the percentile
where it becomes flat is the incidence of poverty, its height the intensity, and its curvature the inequality among the
poor.{p_end}

{pstd}
Section 10.6 of the {browse "https://aabbdd12.github.io/SDASP3N/manual/DASP_MANUAL_V310.pdf#page=238":DASP 3.10 manual} gives
the method and the examples.{p_end}


{marker options}{...}
{title:Options}

{dlgtab:Main}

{phang}
{opth hsize(varname)} is the size of the household: the curves are then those of the persons, not of the households.{p_end}

{phang}
{opth hgroup(varname)} draws one curve for each group. With {cmd:hgroup()}, {it:varlist} has one variable only.{p_end}

{phang}
{opt pop(yes)}: with {cmd:hgroup()}, the curve of the population is drawn too, in black. By default, the curves of the groups
only. With {cmd:dif(c1)}, each curve is then the difference with the population.{p_end}

{phang}
{opt pline(#)} is the poverty line. It is required.{p_end}

{phang}
{opt curve(pg|cpg)}: {cmd:pg}, the default, draws the poverty gap at each percentile; {cmd:cpg} draws the cumulative gaps, the
TIP curve.{p_end}

{phang}
{opt type(nor|not)}: with {cmd:nor}, the default, the gaps are divided by the line; with {cmd:not}, they are not.{p_end}

{phang}
{opt approx(0|1)} says what the curve does between two values of the data. With {cmd:approx(1)}, the default, it follows a straight
line. With {cmd:approx(0)}, there is no approximation: Q(p) is the lowest value y with F(y) >= p, so it is always a value of the data, and the
curve goes down by steps. This is the median of {help ipov} with {cmd:opl(median)}, and the quantiles of {help ineq} with {cmd:index(qr)}. In a large survey, the two curves are almost the
same; with few observations, they are different. It is for {cmd:curve(pg)}: the cumulative curve is exact in the two cases. With {cmd:approx(0)}, the curve starts at the gap of the poorest person, not
at the line. In the dialog box: Between two values.{p_end}

{phang}
{opt min(#)} and {opt max(#)} are the lowest and the highest percentiles of the curves, between 0 and 1: 0 and 1 by
default.{p_end}

{phang}
{opt partition(#|all)} sets the points where the curves are computed. By default, {cmd:partition(100)}: 100 intervals of the
same width, so 101 points from {cmd:min()} to {cmd:max()}. With {cmd:partition(all)}, each value of the data is a point: the
curve is exact.{p_end}

{phang}
{opt dif(c1)} draws the difference between the first curve and each of the others. Not with {cmd:dci(yes)}.{p_end}

{dlgtab:Confidence interval}

{phang}
{opt dci(yes)} draws the confidence interval of each curve. The curves are the same as without it.{p_end}

{phang}
{opt level(#)} is the confidence level, in percent; by default 95.{p_end}

{phang}
{opt conf(ts|lb|ub)} is the kind of interval: two-sided, the default, or with a lower bound only, or with an upper bound only.{p_end}

{dlgtab:Values at given points}

{phang}
{opt xval(numlist)} gives the curves at these values of p, between 0 and 1, for example {cmd:xval(0.2 0.5)}: one table for each value, with the estimate, its standard error, t, P>|t| and the
confidence interval of {cmd:level()} and {cmd:conf()}. No graph is drawn. With {cmd:hgroup()} and {cmd:pop(yes)}, the last row of each table is the population, as the curve of the population. The
options of the curves, {cmd:lres()}, {cmd:sres()}, {cmd:sgra()} and {cmd:egra()}, are not possible with {cmd:xval()}. Not with {cmd:dif()}. In the
dialog box: Estimates, Values at given points (a table).{p_end}

{dlgtab:Results}

{phang}
{opt lres(1)} shows the points of the curves in a table. For a short table, use {cmd:partition()}, for example
{cmd:partition(10)}.{p_end}

{phang}
{opt dec(#)} is the number of decimals of that table: by default 4, or 2 for large numbers.{p_end}

{phang}
{opt sres(filename)} saves the points of the curves in a Stata file: one variable for the percentiles, then one variable for
each curve, each with its label.{p_end}

{dlgtab:Graph}

{phang}
{opt dgra(0)} gives no graph. By default, the graph is drawn.{p_end}

{phang}
{opt sgra(filename)} saves the graph in the format of Stata (*.gph).{p_end}

{phang}
{opt egra(filename)} exports the graph in the format of the extension of the file: fig.png, fig.pdf or fig.emf, for
example.{p_end}

{phang}
{opt gcol(colours)} sets the colours of the curves: {cmd:vivid}, the default, {cmd:soft} or {cmd:gray}, and an intensity from 1
to 100, for example {cmd:gcol(gray 80)}. The options {cmd:lcolor()}, {cmd:lpattern()} and {cmd:lwidth()} change the lines one
by one, in the order of the legend.{p_end}

{phang}
{it:twoway_options} are the options of {help twoway_options}: titles, axes, legend, and so on.{p_end}


{marker remarks}{...}
{title:Remarks}

{pstd}
The sampling design comes from {help svyset}: the weight, the strata and the primary sampling units. Without {cmd:svyset},
each observation has the same weight and the sample is a simple random sample.{p_end}

{pstd}
The standard errors of the curves take the sampling design into account. The poverty gap at p is z - Q(p) while Q(p) is below the line: its standard error is the one of the quantile Q(p), as in
{help c_quantile}, with the density at Q(p) estimated by a Gaussian kernel and the bandwidth of Silverman. Above the line, the gap is 0, and so is its standard error. Below F(z), the share of the
poor, the cumulative gap is z p - GL(p), divided by z with {cmd:type(nor)}, with GL the generalised Lorenz curve: its standard error is the one of GL(p). Above F(z), it is the mean of the gaps: with
{cmd:type(nor)}, the index FGT of alpha 1 of {help ipov}, with the same standard error.{p_end}

{pstd}
An observation with a missing value in a variable of the command is left out, with a message that gives the number of
observations left out.{p_end}


{marker results}{...}
{title:Stored results}

{pstd}
{cmd:cpoverty} stores the following in {cmd:r()}:{p_end}

{synoptset 16 tabbed}{...}
{p2col 5 16 20 2: Scalars}{p_end}
{synopt:{cmd:r(points)}}the number of points of the curves{p_end}
{synopt:{cmd:r(min)}}the lowest percentile{p_end}
{synopt:{cmd:r(max)}}the highest percentile{p_end}
{synopt:{cmd:r(pline)}}the poverty line{p_end}

{p2col 5 14 18 2: Matrices}{p_end}
{synopt:{cmd:r(est)}}with {cmd:xval()}: the estimates, one row for each curve, one column for each value{p_end}
{synopt:{cmd:r(se)}}their standard errors{p_end}
{synopt:{cmd:r(lb)}, {cmd:r(ub)}}the bounds of their confidence intervals{p_end}

{p2col 5 14 18 2: Macros}{p_end}
{synopt:{cmd:r(xval)}}with {cmd:xval()}: the values{p_end}

{pstd}
With {cmd:xval()} and the standard errors, {cmd:cpoverty} also stores the estimates of its table in {cmd:e()}, as the indices do: {cmd:e(b)}, {cmd:e(se)} and {cmd:e(table)} (the rows b, se, t, pvalue,
ll, ul, df and crit), one column for each curve and each value; with several values, each value is an equation, named by the value (p = 0.5 gives p_0_5:). Also {cmd:e(xval)}, the values, and
{cmd:e(df_r)}, {cmd:e(level)}, {cmd:e(conf)}, {cmd:e(cmd)}, {cmd:e(title)}. Without {cmd:xval()}, {cmd:cpoverty} leaves {cmd:e()} as it was: the estimates of a regression, for example, stay.{p_end}


{marker examples}{...}
{title:Examples}

{p 4 4 2}Each example runs by a click on the blue links under it: in the Command window, or in the dialog box filled with the same options.{p_end}

{p 0 4}{cmd:Example 1:}  The poverty gap curves of the two areas.{p_end}

sysuse bkf94I, clear
cpoverty exppc, hsize(size) hgroup(zone) pline(41099)

{txt}      (Example 1: {stata "dasp_examples ex_cpoverty_01":Run in Command Window} || {stata "dasp_examples ex_cpoverty_db_01":Run in Dialog Box})


{p 0 4}{cmd:Example 2:}  The cumulative poverty gap curves, at all the points.{p_end}

sysuse bkf94I, clear
cpoverty exppc, hsize(size) hgroup(zone) pline(41099) curve(cpg) partition(all)

{txt}      (Example 2: {stata "dasp_examples ex_cpoverty_02":Run in Command Window} || {stata "dasp_examples ex_cpoverty_db_02":Run in Dialog Box})


{p 0 4}{cmd:Example 3:}  The difference between the cumulative curves of two variables.{p_end}

sysuse bkf94I, clear
cpoverty exppc expeq, hsize(size) pline(41099) curve(cpg) dif(c1)

{txt}      (Example 3: {stata "dasp_examples ex_cpoverty_03":Run in Command Window} || {stata "dasp_examples ex_cpoverty_db_03":Run in Dialog Box})


{marker references}{...}
{title:References}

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
