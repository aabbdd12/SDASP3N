{smcl}
{* 22dec2026}{...}
{hline}
{hi:DASP 3.10: Distributive Analysis Stata Package}{right:{bf:PEP}}
help for {hi:diclorenz}{right:Dialog box: {bf:{dialog diclorenz}}}
{hline}

{title:Title}

{p2colset 5 18 20 2}{...}
{p2col:{bf:diclorenz} {hline 2}}The difference between the Lorenz or concentration curves of two distributions{p_end}
{p2colreset}{...}


{marker syntax}{...}
{title:Syntax}

{p 8 18 2}
{cmd:diclorenz} {it:var1} {it:var2} [{cmd:,} {it:options}]

{p 4 4 2}
{it:var1} is the variable of the first distribution, {it:var2} that of the second one: an income, a tax or a transfer.{p_end}

{synoptset 24 tabbed}{...}
{synopthdr}
{synoptline}
{syntab:The two distributions}
{synopt:{opt file1(name)}}the first distribution: a Stata file or an open frame; default: the data in memory{p_end}
{synopt:{opt file2(name)}}the second distribution, in the same way{p_end}
{synopt:{opt hs:ize1(varname)}}the size of the household, in the first distribution{p_end}
{synopt:{opt hs:ize2(varname)}}the size of the household, in the second distribution{p_end}
{synopt:{opt cond1(exp)}}only the households of the first distribution for which the condition is true{p_end}
{synopt:{opt cond2(exp)}}the same for the second distribution{p_end}
{synopt:{opt rank1(varname)}}the ranking variable of the first distribution: a concentration curve{p_end}
{synopt:{opt rank2(varname)}}the ranking variable of the second distribution{p_end}

{syntab:The curves}
{synopt:{opt ty:pe(nor|gen|abs)}}Lorenz curves, the default, generalised, or absolute{p_end}
{synopt:{opt ethic(balanced)}}the same rank for equal values of the ranking variable{p_end}
{synopt:{opt min(#)} {opt max(#)}}the percentiles, between 0 and 1; default 0 and 1{p_end}
{synopt:{opt part:ition(#)}}the points where the curve is computed; default {cmd:partition(100)}{p_end}

{syntab:The confidence interval}
{synopt:{opt level(#)}}the confidence level, in %; default {cmd:level(95)}{p_end}
{synopt:{opt conf(ts|lb|ub)}}two-sided, the default, lower bound only, or upper bound only{p_end}

{syntab:Values at given points}
{synopt:{opt xval(numlist)}}the difference at these values of p, in a table, with its standard error{p_end}

{syntab:Results}
{synopt:{opt lres(1)}}show the points of the curve in a table{p_end}
{synopt:{opt dec(#)}}the decimals of that table{p_end}
{synopt:{opt sres(filename)}}save the points of the curves in a Stata file{p_end}

{syntab:Graph}
{synopt:{opt dgra(0)}}no graph; by default, the graph is drawn{p_end}
{synopt:{opt dhol(0)}}without the horizontal line at 0{p_end}
{synopt:{opt sgra(filename)}}save the graph in the format of Stata (*.gph){p_end}
{synopt:{opt egra(filename)}}export the graph: fig.png, fig.pdf, fig.emf...{p_end}
{synopt:{it:twoway_options}}any option of {help twoway_options}{p_end}
{synoptline}
{p 4 6 2}The sampling weight of each distribution comes from {help svyset}.{p_end}


{marker description}{...}
{title:Description}

{pstd}
Two Lorenz curves are often very close. Is the distance between them larger than the errors of the surveys? {cmd:diclorenz} draws
the difference between the curves of two distributions, L2(p) − L1(p), at each rank p, with its confidence interval. The curves
can be Lorenz or concentration curves, generalised or not.{p_end}

{pstd}
Above zero, the second curve is higher: up to this rank, the poorest have a larger share in the second distribution. Two indices
can show a small change of inequality; the band says if the survey can see it, and at which ranks. Compare shares with the
Lorenz curves, and amounts with the generalised ones.{p_end}

{pstd}
Section 10.5 of the {browse "https://aabbdd12.github.io/SDASP3N/manual/DASP_MANUAL_V310.pdf#page=233":DASP 3.10 manual} gives
the method and the examples. {help clorenz} draws the curves themselves.{p_end}


{marker options}{...}
{title:Options}

{dlgtab:The two distributions}

{phang}
{opt file1(name)} gives the data of the first distribution: a Stata file, or the name of an open frame (Stata 16 or higher).
By default, the data in memory, as they are, with the changes that are not saved.{p_end}

{phang}
{opt file2(name)} gives the data of the second distribution, in the same way.{p_end}

{phang}
{opt hsize1(varname)} and {opt hsize2(varname)} are the sizes of the households in each distribution: the curves are then those
of the persons.{p_end}

{phang}
{opt cond1(exp)} and {opt cond2(exp)} keep only the households for which the condition is true, for example
{cmd:cond1(sex==1)} and {cmd:cond2(sex==2)}. See {help operator}.{p_end}

{phang}
{opt rank1(varname)} and {opt rank2(varname)} are the variables that rank the persons of each distribution. The curves are then
concentration curves. By default, each variable ranks the persons itself: Lorenz curves.{p_end}

{dlgtab:The curves}

{phang}
{opt type(nor|gen|abs)} is the kind of curve: {cmd:nor}, the default, the Lorenz curve; {cmd:gen}, the generalised Lorenz curve;
{cmd:abs}, the absolute Lorenz curve.{p_end}

{phang}
{opt ethic(balanced)}: the persons with the same value of the ranking variable receive the same rank: the share of the
population with a lower value, plus half of the share of the population with this value. They share their ethical weights. By
default, they keep the order of the data.{p_end}

{phang}
{opt min(#)} and {opt max(#)} are the lowest and the highest percentiles, between 0 and 1: 0 and 1 by default.{p_end}

{phang}
{opt partition(#)} sets the points where the curve is computed. By default, {cmd:partition(100)}: 100 intervals of the same
width, so 101 points from {cmd:min()} to {cmd:max()}. With the confidence interval, a number is needed: {cmd:all} is not
possible.{p_end}

{dlgtab:The confidence interval}

{phang}
{opt level(#)} is the confidence level, in percent: 95 by default.{p_end}

{phang}
{opt conf(ts|lb|ub)} is the kind of interval: two-sided, the default, with a lower bound only, or with an upper bound
only.{p_end}

{dlgtab:Values at given points}

{phang}
{opt xval(numlist)} gives the difference at these values of p, between 0 and 1, for example {cmd:xval(0.3 0.5)}: one table for each value, with the estimate, its standard error, t, P>|t| and the
confidence interval of {cmd:level()} and {cmd:conf()}. No graph is drawn: {cmd:lres()}, {cmd:sres()}, {cmd:sgra()} and {cmd:egra()} are for the curve. In the dialog box: Estimates, Values at given points (a table).{p_end}

{dlgtab:Results}

{phang}
{opt lres(1)} shows the points of the curve in a table, with the standard error, t and the confidence interval of the
difference. For a short table, use {cmd:partition()}, for example {cmd:partition(10)}.{p_end}

{phang}
{opt dec(#)} is the number of decimals of that table: by default 4, or 2 for large numbers.{p_end}

{phang}
{opt sres(filename)} saves the points of the curves in a Stata file: one variable for the percentiles, then one variable for each
curve, each with its label.{p_end}

{dlgtab:Graph}

{phang}
{opt dgra(0)} gives no graph. By default, the graph is drawn.{p_end}

{phang}
{opt dhol(0)} draws the graph without the horizontal line at 0.{p_end}

{phang}
{opt sgra(filename)} saves the graph in the format of Stata (*.gph).{p_end}

{phang}
{opt egra(filename)} exports the graph in the format of the extension of the file: fig.png, fig.pdf or fig.emf, for
example.{p_end}

{phang}
{it:twoway_options} are the options of {help twoway_options}: titles, axes, legend, and so on.{p_end}


{marker formula}{...}
{title:How it is calculated}

{pstd}
At each rank, the difference is L2(p) − L1(p), or the same with the concentration curves C(p), the generalised curves GL(p) or
the absolute ones AL(p). The values dᵢ(p) of {help clorenz} give its standard error. With two surveys, the two variances are added.
With one file, the command first takes the difference between the linearised values of the two curves for each household: the
two incomes of a household move together, and their covariance is taken into account. At p = 0 and p = 1, two Lorenz curves are
always equal, so their difference is zero, without error.{p_end}


{marker remarks}{...}
{title:Remarks}

{pstd}
The sampling design of each distribution comes from {help svyset}, in its own data. Without {cmd:svyset}, each observation has
the same weight and the sample is a simple random sample.{p_end}

{pstd}
An observation with a missing value in a variable of the command is left out, with a message that gives the number of
observations left out.{p_end}


{marker results}{...}
{title:Stored results}

{pstd}
With {cmd:xval()}, {cmd:diclorenz} stores the following in {cmd:r()}:{p_end}

{synoptset 16 tabbed}{...}
{p2col 5 14 18 2: Matrices}{p_end}
{synopt:{cmd:r(est)}}the difference, one column for each value{p_end}
{synopt:{cmd:r(se)}}its standard errors{p_end}
{synopt:{cmd:r(lb)}, {cmd:r(ub)}}the bounds of its confidence intervals{p_end}

{p2col 5 14 18 2: Macros}{p_end}
{synopt:{cmd:r(xval)}}the values{p_end}

{pstd}
With {cmd:xval()} and the standard errors, {cmd:diclorenz} also stores the estimates of its table in {cmd:e()}, as the indices do: {cmd:e(b)}, {cmd:e(se)} and {cmd:e(table)} (the rows b, se, t, pvalue, ll, ul, df and crit), the difference, one column for each value; with several values, each value is an equation, named by the value (p = 0.5 gives p_0_5:). Also {cmd:e(xval)}, the values, and {cmd:e(df_r)}, {cmd:e(level)}, {cmd:e(conf)}, {cmd:e(cmd)}, {cmd:e(title)}. Without {cmd:xval()}, {cmd:diclorenz} leaves {cmd:e()} as it was: the estimates of a regression, for example, stay.{p_end}


{marker examples}{...}
{title:Examples}

{p 4 4 2}Each example runs by a click on the blue links under it: in the Command window, or in the dialog box filled with the same options.{p_end}

{p 0 4}{cmd:Example 1:}  The difference between the Lorenz curves of 1994 and 1998.{p_end}

sysuse bkf98I, clear
save data98, replace
sysuse bkf94I, clear
diclorenz exppc exppcz, hsize1(size) file2(data98) hsize2(size)

{txt}      (Example 1: {stata "dasp_examples ex_diclorenz_01":Run in Command Window} || {stata "dasp_examples ex_diclorenz_db_01":Run in Dialog Box})


{p 0 4}{cmd:Example 2:}  The same with the generalised Lorenz curves.{p_end}

sysuse bkf98I, clear
save data98, replace
sysuse bkf94I, clear
diclorenz exppc exppcz, hsize1(size) file2(data98) hsize2(size) type(gen)

{txt}      (Example 2: {stata "dasp_examples ex_diclorenz_02":Run in Command Window} || {stata "dasp_examples ex_diclorenz_db_02":Run in Dialog Box})


{p 0 4}{cmd:Example 3:}  One file: the Lorenz curves of the gross and of the net incomes.{p_end}

sysuse can6, clear
diclorenz X N, conf(lb)

{txt}      (Example 3: {stata "dasp_examples ex_diclorenz_03":Run in Command Window} || {stata "dasp_examples ex_diclorenz_db_03":Run in Dialog Box})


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
