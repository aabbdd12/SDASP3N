{smcl}
{* 22dec2026}{...}
{hline}
{hi:DASP 3.10: Distributive Analysis Stata Package}{right:{bf:PEP}}
help for {hi:dicfgt}{right:Dialog box: {bf:{dialog dicfgt}}}
{hline}

{title:Title}

{p2colset 5 15 17 2}{...}
{p2col:{bf:dicfgt} {hline 2}}The difference between two FGT curves, with its confidence interval{p_end}
{p2colreset}{...}


{marker syntax}{...}
{title:Syntax}

{p 8 15 2}
{cmd:dicfgt} {it:var1} {it:var2} [{cmd:,} {it:options}]

{p 4 4 2}
{it:var1} is the living standard of the first distribution, {it:var2} that of the second one.{p_end}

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

{syntab:The curves}
{synopt:{opt al:pha(#)}}the parameter of the FGT index; default {cmd:alpha(0)}{p_end}
{synopt:{opt ty:pe(nor|not)}}the gap divided by the line, the default, or not{p_end}
{synopt:{opt min(#)}}the lowest poverty line; default {cmd:min(0)}{p_end}
{synopt:{opt max(#)}}the highest poverty line{p_end}
{synopt:{opt part:ition(#)}}the points where the curve is computed; default {cmd:partition(100)}{p_end}

{syntab:The confidence interval}
{synopt:{opt level(#)}}the confidence level, in %; default {cmd:level(95)}{p_end}
{synopt:{opt conf(ts|lb|ub)}}two-sided, the default, lower bound only, or upper bound only{p_end}

{syntab:Values at given points}
{synopt:{opt xval(numlist)}}the difference at these values of z, in a table, with its standard error{p_end}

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
Has poverty changed between two surveys, for any poverty line? {cmd:dicfgt} draws the difference between the FGT curves of two
distributions, P2(z; alpha) - P1(z; alpha), for the lines z from {cmd:min()} to {cmd:max()}, with its confidence interval. It
does for all the lines what {help dipov} does for one.{p_end}

{pstd}
Where the whole interval is above 0, the second distribution has significantly more poverty at those lines; where it is below
0, it has significantly less. As with {help dipov}, two samples are independent, while two distributions of the same households
(two groups of one survey, or incomes before and after a policy) are compared with their covariance.{p_end}

{pstd}
Section 10.3 of the {browse "https://aabbdd12.github.io/SDASP3N/manual/DASP_MANUAL_V310.pdf#page=224":DASP 3.10 manual} gives
the method and the examples.{p_end}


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

{dlgtab:The curves}

{phang}
{opt alpha(#)} is the parameter of the FGT index, 0 or more: 0 for the headcount, the default, 1 for the poverty gap, 2 for the
squared poverty gap.{p_end}

{phang}
{opt type(nor|not)}: with {cmd:nor}, the default, the gap of a poor person is divided by the line; with {cmd:not}, it is
not.{p_end}

{phang}
{opt min(#)} is the lowest poverty line of the curve: 0 by default.{p_end}

{phang}
{opt max(#)} is the highest poverty line of the curve. By default, the highest of the 95th percentiles of the two distributions,
rounded.{p_end}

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
{opt xval(numlist)} gives the difference at these values of z, the poverty line, for example {cmd:xval(41099)}: one table for each value, with the estimate, its standard error, t, P>|t| and the
confidence interval of {cmd:level()} and {cmd:conf()}. No graph is drawn: {cmd:lres()}, {cmd:sres()}, {cmd:sgra()} and {cmd:egra()} are for the curve. In the dialog box: Estimates, Values at given points (a table).{p_end}

{dlgtab:Results}

{phang}
{opt lres(1)} shows the points of the curve in a table, with the standard error, t and the confidence interval of the
difference. For a short table, use {cmd:partition()}, for example {cmd:partition(10)}.{p_end}

{phang}
{opt dec(#)} is the number of decimals of that table: by default 4, or 2 for large numbers.{p_end}

{phang}
{opt sres(filename)} saves the points of the curves in a Stata file: one variable for the lines, then one variable for each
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
With {cmd:xval()}, {cmd:dicfgt} stores the following in {cmd:r()}:{p_end}

{synoptset 16 tabbed}{...}
{p2col 5 14 18 2: Matrices}{p_end}
{synopt:{cmd:r(est)}}the difference, one column for each value{p_end}
{synopt:{cmd:r(se)}}its standard errors{p_end}
{synopt:{cmd:r(lb)}, {cmd:r(ub)}}the bounds of its confidence intervals{p_end}

{p2col 5 14 18 2: Macros}{p_end}
{synopt:{cmd:r(xval)}}the values{p_end}

{pstd}
With {cmd:xval()} and the standard errors, {cmd:dicfgt} also stores the estimates of its table in {cmd:e()}, as the indices do: {cmd:e(b)}, {cmd:e(se)} and {cmd:e(table)} (the rows b, se, t, pvalue, ll, ul, df and crit), the difference, one column for each value; with several values, each value is an equation, named by the value (p = 0.5 gives p_0_5:). Also {cmd:e(xval)}, the values, and {cmd:e(df_r)}, {cmd:e(level)}, {cmd:e(conf)}, {cmd:e(cmd)}, {cmd:e(title)}. Without {cmd:xval()}, {cmd:dicfgt} leaves {cmd:e()} as it was: the estimates of a regression, for example, stay.{p_end}


{marker examples}{...}
{title:Examples}

{p 4 4 2}Each example runs by a click on the blue links under it: in the Command window, or in the dialog box filled with the same options.{p_end}

{p 0 4}{cmd:Example 1:}  The difference between the headcount curves of the men and of the women.{p_end}

sysuse bkf98I, clear
dicfgt exppc exppc, hsize1(size) cond1(sex==1) hsize2(size) cond2(sex==2) alpha(0) min(0) max(100000)

{txt}      (Example 1: {stata "dasp_examples ex_dicfgt_01":Run in Command Window} || {stata "dasp_examples ex_dicfgt_db_01":Run in Dialog Box})


{p 0 4}{cmd:Example 2:}  1994 and 1998: the poverty gap curves, with the second distribution in a file.{p_end}

sysuse bkf98I, clear
save data98, replace
sysuse bkf94I, clear
dicfgt exppc exppcz, hsize1(size) file2(data98) hsize2(size) alpha(1) min(0) max(100000) partition(200)

{txt}      (Example 2: {stata "dasp_examples ex_dicfgt_02":Run in Command Window} || {stata "dasp_examples ex_dicfgt_db_02":Run in Dialog Box})


{marker references}{...}
{title:References}

{phang}
Duclos, J.-Y. and Araar, A. (2006). {it:Poverty and Equity: Measurement, Policy and Estimation with DAD}. New York: Springer;
Ottawa: International Development Research Centre.{p_end}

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
