{smcl}
{* 22dec2026}{...}
{hline}
{hi:DASP 3.10: Distributive Analysis Stata Package}{right:{bf:PEP}}
help for {hi:clorenz}{right:Dialog box: {bf:{dialog clorenz}}}
{hline}

{title:Title}

{p2colset 5 16 18 2}{...}
{p2col:{bf:clorenz} {hline 2}}Lorenz and concentration curves{p_end}
{p2colreset}{...}


{marker syntax}{...}
{title:Syntax}

{p 8 16 2}
{cmd:clorenz} {varlist} [{cmd:,} {it:options}]

{p 4 4 2}
{it:varlist} is one or several variables, for example the income per person, a tax or a transfer. With {cmd:hgroup()}, give one
variable only.{p_end}

{synoptset 24 tabbed}{...}
{synopthdr}
{synoptline}
{syntab:The persons}
{synopt:{opth hs:ize(varname)}}size of the household; the results then count persons{p_end}
{synopt:{opth hg:roup(varname)}}one curve for each group{p_end}
{synopt:{opt pop(yes)}}with {cmd:hgroup()}, the curve of the population too{p_end}

{syntab:The curves}
{synopt:{opth rank(varname)}}the ranking variable: concentration curves{p_end}
{synopt:{opt ethic(balanced)}}the same rank for equal values of the ranking variable{p_end}
{synopt:{opt type(nor|gen|abs)}}Lorenz curve, the default, generalised, or absolute{p_end}
{synopt:{opt min(#)} {opt max(#)}}the percentiles, between 0 and 1; default 0 and 1{p_end}
{synopt:{opt part:ition(#|all)}}the points where the curves are computed{p_end}
{synopt:{opt dif(ds|c1)}}the line at 45 degrees minus the curve, or the differences with the first curve{p_end}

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
Which part of the incomes goes to the poorest half of the population? The {it:Lorenz curve} answers for the half, for the tenth,
and for every other share. The {it:concentration curve} does the same for another variable: the part of a tax that the poorest
half pays, or the part of a transfer that it receives. {cmd:clorenz} draws both.{p_end}

{pstd}
The persons stand in line, from the poorest to the richest. Horizontal axis: the share p of the population, starting from the
poorest. Vertical axis: what these persons have, as a share of the total. If everybody had the same income, the curve would be
the line at 45 degrees. The further the curve is from this line, the higher the inequality.{p_end}

{phang2}
A Lorenz curve closer to the line at 45 degrees means less inequality, for all the usual indices.{p_end}

{phang2}
A tax whose concentration curve is below the Lorenz curve is progressive. A benefit whose curve is above the line at 45 degrees
gives more to the poor than to the rich.{p_end}

{phang2}
The generalised Lorenz curve counts the level of the incomes and their equality: if a curve is higher at every rank, the
distribution is better for those who prefer more to less and less inequality to more (Shorrocks 1983).{p_end}

{pstd}
Section 10.4 of the {browse "https://aabbdd12.github.io/SDASP3N/manual/DASP_MANUAL_V310.pdf#page=227":DASP 3.10 manual} gives
the method and the examples. {help diclorenz} draws the difference between two curves, with its confidence interval.{p_end}


{marker options}{...}
{title:Options}

{dlgtab:The persons}

{phang}
{opth hsize(varname)} is the size of the household. The results then count persons, not households.{p_end}

{phang}
{opth hgroup(varname)} draws one curve for each group. Give one variable only.{p_end}

{phang}
{opt pop(yes)}: with {cmd:hgroup()}, the curve of the population is drawn too, in black, with or without the confidence
intervals. By default, the curves of the groups only.{p_end}

{dlgtab:The curves}

{phang}
{opth rank(varname)} is the variable that ranks the persons. The curves are then concentration curves. By default, each
variable ranks the persons itself: Lorenz curves.{p_end}

{phang}
{opt ethic(balanced)}: the persons with the same value of the ranking variable receive the same rank: the share of the
population with a lower value, plus half of the share of the population with this value. They share their ethical weights,
and the curve is a straight line between them. By default, they keep the order of the data, and a concentration curve can
depend a little on it.{p_end}

{phang}
{opt type(nor|gen|abs)} is the kind of curve: {cmd:nor}, the default, the Lorenz curve; {cmd:gen}, the generalised Lorenz curve,
the Lorenz curve multiplied by the mean; {cmd:abs}, the absolute Lorenz curve.{p_end}

{phang}
{opt min(#)} and {opt max(#)} are the lowest and the highest percentiles of the curves, between 0 and 1: 0 and 1 by default.{p_end}

{phang}
{opt partition(#|all)} sets the points where the curves are computed. By default, {cmd:partition(100)}: 100 intervals of the same
width, so 101 points from {cmd:min()} to {cmd:max()}. With {cmd:partition(all)}, each value of the data is a point: the curve is
exact. {cmd:partition(all)} is for the curves without confidence intervals.{p_end}

{phang}
{opt dif(ds|c1)}: {cmd:ds} draws the deficit share, the line at 45 degrees minus the curve, p − L(p), with {cmd:type(nor)};
{cmd:c1} draws the differences with the first curve or, with {cmd:hgroup()}, with the population. It is for the curves without
confidence intervals; {help diclorenz} gives the confidence interval of a difference.{p_end}

{dlgtab:Confidence interval}

{phang}
{opt dci(yes)} draws the confidence interval of each curve.{p_end}

{phang}
{opt level(#)} is the confidence level, in percent; by default 95.{p_end}

{phang}
{opt conf(ts|lb|ub)} is the kind of interval: two-sided, the default, or with a lower bound only, or with an upper bound only.{p_end}

{dlgtab:Values at given points}

{phang}
{opt xval(numlist)} gives the curves at these values of p, between 0 and 1, for example {cmd:xval(0.3 0.5)}: one table for each value, with the estimate, its standard error, t, P>|t| and the
confidence interval of {cmd:level()} and {cmd:conf()}. No graph is drawn. With {cmd:hgroup()} and {cmd:pop(yes)}, the last row of each table is the population, as the curve of the population. The options of the curves, {cmd:lres()}, {cmd:sres()}, {cmd:sgra()} and {cmd:egra()}, are not possible with {cmd:xval()}. Not with {cmd:dif()}:
{help diclorenz} gives a difference at a value, with its standard error. In the dialog box: Estimates, Values at given points (a table).{p_end}

{dlgtab:Results}

{phang}
{opt lres(1)} shows the points of the curves in a table, with their confidence intervals when {cmd:dci(yes)} is given. For a
short table, use {cmd:partition()}, for example {cmd:partition(10)}.{p_end}

{phang}
{opt dec(#)} is the number of decimals of that table.{p_end}

{phang}
{opt sres(filename)} saves the points of the curves in a Stata file: one variable for the percentiles, then one variable for each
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


{marker formula}{...}
{title:How it is calculated}

{pstd}
Let Q(p) be the income at rank p, μ the mean and wᵢ the weight of the person i. The generalised Lorenz curve adds up the incomes
of those who are at this rank or below, and divides by the whole population; the Lorenz curve divides it by the mean; the
absolute one subtracts from it the share p of the mean:{p_end}

      GL(p) = Σ wᵢ yᵢ over the persons with yᵢ ≤ Q(p), divided by Σᵢ wᵢ

      L(p) = GL(p) / μ          AL(p) = GL(p) − p μ

{pstd}
The concentration curve of a variable t, for example a tax, keeps the order of the persons by their income, their rank Rᵢ:{p_end}

      C(p) = Σ wᵢ tᵢ over the persons with Rᵢ ≤ p, divided by Σᵢ wᵢ tᵢ

{pstd}
Between two persons, the curve is a straight line. The quantile Q(p) is also an estimate: for this reason, each household
receives the value dᵢ(p) = p Q(p) + yᵢ − Q(p) if its income is Q(p) or less, and dᵢ(p) = p Q(p) if not. The mean of these values
is GL(p), and its standard error takes the sampling design into account.{p_end}


{marker remarks}{...}
{title:Remarks}

{pstd}
The sampling design comes from {help svyset}: the weight, the strata and the primary sampling units. Without {cmd:svyset}, each
observation has the same weight and the sample is a simple random sample.{p_end}

{pstd}
An observation with a missing value in a variable of the command is left out, with a message that gives the number of
observations left out.{p_end}


{marker examples}{...}
{title:Examples}

{p 4 4 2}Each example runs by a click on the blue links under it: in the Command window, or in the dialog box filled with the same options.{p_end}

{p 0 4}{cmd:Example 1:}  The Lorenz curves of the gross and of the net incomes.{p_end}

sysuse can6, clear
clorenz X N

{txt}      (Example 1: {stata "dasp_examples ex_clorenz_01":Run in Command Window} || {stata "dasp_examples ex_clorenz_db_01":Run in Dialog Box})


{p 0 4}{cmd:Example 2:}  The concentration curve of the tax.{p_end}

sysuse can6, clear
clorenz X T, rank(X)

{txt}      (Example 2: {stata "dasp_examples ex_clorenz_02":Run in Command Window} || {stata "dasp_examples ex_clorenz_db_02":Run in Dialog Box})


{p 0 4}{cmd:Example 3:}  The difference between the two Lorenz curves, at all the points.{p_end}

sysuse can6, clear
clorenz X N, partition(all) dif(ds)

{txt}      (Example 3: {stata "dasp_examples ex_clorenz_03":Run in Command Window} || {stata "dasp_examples ex_clorenz_db_03":Run in Dialog Box})


{p 0 4}{cmd:Example 4:}  The Lorenz curves of the two areas.{p_end}

sysuse bkf94I, clear
clorenz exppc, hsize(size) hgroup(zone)

{txt}      (Example 4: {stata "dasp_examples ex_clorenz_04":Run in Command Window} || {stata "dasp_examples ex_clorenz_db_04":Run in Dialog Box})


{p 0 4}{cmd:Example 5:}  The same, with confidence intervals.{p_end}

sysuse bkf94I, clear
clorenz exppc, hsize(size) hgroup(zone) dci(yes)

{txt}      (Example 5: {stata "dasp_examples ex_clorenz_05":Run in Command Window} || {stata "dasp_examples ex_clorenz_db_05":Run in Dialog Box})


{p 0 4}{cmd:Example 6:}  The generalised Lorenz curves, and their difference with the first one.{p_end}

sysuse bkf94I, clear
clorenz exppc, hsize(size) hgroup(zone) type(gen) dif(c1)

{txt}      (Example 6: {stata "dasp_examples ex_clorenz_06":Run in Command Window} || {stata "dasp_examples ex_clorenz_db_06":Run in Dialog Box})


{marker results}{...}
{title:Stored results}

{pstd}
{cmd:clorenz} stores in {cmd:r()}:{p_end}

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
With {cmd:xval()} and the standard errors, {cmd:clorenz} also stores the estimates of its table in {cmd:e()}, as the indices do: {cmd:e(b)}, {cmd:e(se)} and {cmd:e(table)} (the rows b, se, t, pvalue, ll, ul, df and crit), one column for each curve and each value; with several values, each value is an equation, named by the value (p = 0.5 gives p_0_5:). Also {cmd:e(xval)}, the values, and {cmd:e(df_r)}, {cmd:e(level)}, {cmd:e(conf)}, {cmd:e(cmd)}, {cmd:e(title)}. Without {cmd:xval()}, {cmd:clorenz} leaves {cmd:e()} as it was: the estimates of a regression, for example, stay.{p_end}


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
