{smcl}
{* 22dec2026}{...}
{hline}
{hi:DASP 3.10: Distributive Analysis Stata Package}{right:{bf:PEP}}
help for {hi:iprop}{right:Dialog box: {bf:{dialog iprop}}}
{hline}

{title:Title}

{p2colset 5 11 13 2}{...}
{p2col:{bf:iprop} {hline 2}}The shares of the population in the categories of a variable{p_end}
{p2colreset}{...}


{marker syntax}{...}
{title:Syntax}

{p 8 11 2}
{cmd:iprop} {varlist} [{cmd:,} {it:options}]

{p 4 4 2}
{it:varlist} is one to five variables with categories, for example the area or the socio-economic group.{p_end}

{synoptset 26 tabbed}{...}
{synopthdr}
{synoptline}
{syntab:The households}
{synopt:{opth hs:ize(varname)}}size of the household; the results then count persons{p_end}

{syntab:The results}
{synopt:{opt level(#)}}the level of confidence; default 95{p_end}
{synopt:{opt conf(ts|lb|ub)}}a two-sided interval, or one bound; default {cmd:ts}{p_end}
{synopt:{opt dec(#)}}the number of decimals; default: automatic{p_end}

{syntab:The graph}
{synopt:{opt dgra(1|2|3)}}points with their intervals, horizontal bars or vertical bars; default: no graph{p_end}
{synopt:{opt inte:rval}}with the bars, the confidence intervals too{p_end}
{synopt:{opt keep:order}}the groups in the order of their codes{p_end}
{synopt:{opt noval:ues}}without the numbers at the right of the intervals{p_end}
{synopt:{opt gcol(colours)}}the colours: soft, the default, vivid or gray, and their intensity{p_end}
{synopt:{opt sres(filename)}}keep the estimates in a Stata file, for {help indgraph}{p_end}
{synopt:{opt sgra(filename)}}save the graph (*.gph){p_end}
{synopt:{opt egra(filename)}}export the graph: fig.png, fig.pdf, fig.eps...{p_end}
{synoptline}
{p 4 6 2}The sampling weight comes from {help svyset}.{p_end}


{marker description}{...}
{title:Description}

{pstd}
A group can be very poor and very small. So the size of each group is as important as its index. {cmd:iprop} estimates the share of
the population in each category of a variable, with its standard error and its confidence interval.{p_end}

{pstd}
With {cmd:hsize()}, it is a share of the persons; without it, a share of the households.{p_end}

{pstd}
Section 13.3 of the {browse "https://aabbdd12.github.io/SDASP3N/manual/DASP_MANUAL_V310.pdf#page=290":DASP 3.10 manual} gives the method and the examples.{p_end}

{marker options}{...}
{title:Options}

{dlgtab:The households}

{phang}
{opth hsize(varname)} is the size of the household. The results then count persons, not households.{p_end}

{dlgtab:The results}

{phang}
{opt level(#)} is the level of confidence, 95 by default, and {opt conf(ts|lb|ub)} the interval: two-sided, the default,
or one bound only.{p_end}

{phang}
{opt dec(#)} is the number of decimals. By default, it follows the size of the estimates.{p_end}

{dlgtab:The graph}

{phang}
{opt dgra(1|2|3)} draws the estimates: 1, a point and a line, the estimate and its confidence interval; 2, horizontal bars;
3, vertical bars. With groups, the population is drawn apart. By default, no graph.{p_end}

{phang}
{opt interval} draws the confidence intervals on the bars too, with {cmd:dgra(2)} or {cmd:dgra(3)}.{p_end}

{phang}
{opt keeporder} draws the groups in the order of their codes. By default, the largest estimate comes first.{p_end}

{phang}
{opt novalues} draws the intervals without the numbers at their right.{p_end}

{phang}
{opt gcol(colours)} sets the colours: {cmd:soft}, the default, {cmd:vivid}, or {cmd:gray} for printing. A number from 1 to
100 is their intensity, 100 the full colour: {cmd:gcol(soft 60)}, or {cmd:gcol(60)} for the vivid colours.{p_end}

{phang}
{opt sres(filename)} keeps the estimates in a Stata file. The command {help indgraph} compares several of these files in one
graph, for example two years.{p_end}

{phang}
{opt sgra(filename)} saves the graph in the format of Stata (*.gph); {opt egra(filename)} exports it in the format of the
extension of the file: fig.png, fig.pdf or fig.eps, for example. The options of {help twoway_options} are accepted, for example
{cmd:title()}.{p_end}


{marker remarks}{...}
{title:Remarks}

{pstd}
The sampling design comes from {help svyset}: the weight, the strata and the primary sampling units. Without {cmd:svyset},
each observation has the same weight and the sample is a simple random sample.{p_end}

{pstd}
An observation with a missing value in a variable or in {cmd:hsize()} is left out, with a message that gives the number of observations
left out.{p_end}


{marker results}{...}
{title:Stored results}

{pstd}
{cmd:iprop} stores in {cmd:e()} the estimates of its table, in the same order: the categories of each variable. Their names are the labels of the categories made names ({cmd:Male}, {cmd:Female}...);
with several variables, each one is an equation, as in {cmd:sex:Male}.{p_end}

{synoptset 20 tabbed}{...}
{p2col 5 20 24 2: Scalars}{p_end}
{synopt:{cmd:e(N)}}the number of observations{p_end}
{synopt:{cmd:e(df_r)}}the degrees of freedom: the primary sampling units minus the strata{p_end}
{synopt:{cmd:e(level)}}the confidence level{p_end}
{synopt:{cmd:e(df)}}the same as {cmd:e(df_r)}{p_end}

{p2col 5 20 24 2: Macros}{p_end}
{synopt:{cmd:e(cmd)}}{cmd:iprop}{p_end}
{synopt:{cmd:e(cmdline)}}the command as typed{p_end}
{synopt:{cmd:e(title)}}the estimate, for example {cmd:Proportion}{p_end}
{synopt:{cmd:e(conf)}}the type of interval: {cmd:ts}, {cmd:lb} or {cmd:ub}{p_end}

{p2col 5 20 24 2: Matrices}{p_end}
{synopt:{cmd:e(b)}}the estimates, one column for each{p_end}
{synopt:{cmd:e(se)}}their standard errors{p_end}
{synopt:{cmd:e(table)}}one column for each estimate; the rows {cmd:b}, {cmd:se}, {cmd:t}, {cmd:pvalue}, {cmd:ll}, {cmd:ul}, {cmd:df} and {cmd:crit}, as {cmd:r(table)} after an estimation command of
Stata; {cmd:ll} and {cmd:ul} are the bounds of the table{p_end}
{synopt:{cmd:e(est)}, {cmd:e(std)}}the estimates and their standard errors in one column{p_end}

{pstd}
After {cmd:iprop zone, hsize(size)}, {cmd:display _b[Urban]} gives the share of the population in the urban area, and {cmd:matrix list e(table)} the table with its bounds.{p_end}

{marker examples}{...}
{title:Examples}

{p 4 4 2}Each example runs by a click on the blue links under it: in the Command window, or in the dialog box filled with the same options.{p_end}

{p 0 4}{cmd:Example 1:}  The shares of the areas and of the socio-economic groups.{p_end}

sysuse bkf94I, clear
iprop zone gse, hsize(size)

{txt}      (Example 1: {stata "dasp_examples ex_iprop_01":Run in Command Window} || {stata "dasp_examples ex_iprop_db_01":Run in Dialog Box})


{p 0 4}{cmd:Example 2:}  The shares of the socio-economic groups, with a graph.{p_end}

sysuse bkf94I, clear
iprop gse, hsize(size) dgra(2)

{txt}      (Example 2: {stata "dasp_examples ex_iprop_02":Run in Command Window} || {stata "dasp_examples ex_iprop_db_02":Run in Dialog Box})


{marker authors}{...}
{title:Authors}

{pstd}
Abdelkrim Araar and Jean-Yves Duclos{p_end}

{pstd}
For a problem or a question, write to {browse "mailto:aabd@ecn.ulaval.ca":Abdelkrim Araar}.{p_end}
