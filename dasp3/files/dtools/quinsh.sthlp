{smcl}
{* 22dec2026}{...}
{hline}
{hi:DASP 3.10: Distributive Analysis Stata Package}{right:{bf:PEP}}
help for {hi:quinsh}{right:Dialog box: {bf:{dialog quinsh}}}
{hline}

{title:Title}

{p2colset 5 12 14 2}{...}
{p2col:{bf:quinsh} {hline 2}}The shares of the quantile groups{p_end}
{p2colreset}{...}


{marker syntax}{...}
{title:Syntax}

{p 8 12 2}
{cmd:quinsh} {varlist} [{cmd:,} {it:options}]

{p 4 4 2}
{it:varlist} is the list of the variables whose shares are estimated, for example the expenditure per person.{p_end}

{synoptset 26 tabbed}{...}
{synopthdr}
{synoptline}
{syntab:The groups}
{synopt:{opth hs:ize(varname)}}size of the household; the results then count persons{p_end}
{synopt:{opth rank(varname)}}the variable that makes the groups; default: the variable itself{p_end}
{synopt:{opt par:tition(#)}}the number of groups; default 4{p_end}
{synopt:{opt type(cum)}}the shares added up from the poorest{p_end}
{synopt:{opt vname(name)}}a new variable: the number of the group of each household{p_end}

{syntab:The results}
{synopt:{opt level(#)}}the level of confidence; default 95{p_end}
{synopt:{opt conf(ts|lb|ub)}}a two-sided interval, or one bound; default {cmd:ts}{p_end}
{synopt:{opt dec(#)}}the number of decimals; default 4{p_end}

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
Rank the population from the poorest to the richest, and cut it into groups of the same size: four quartiles, five quintiles, ten
deciles. What share of the total does each one have? {cmd:quinsh} gives it with its standard error.{p_end}

{pstd}
With {cmd:type(cum)}, the shares are added up from the poorest: they are points of the Lorenz curve (see {help clorenz}). Who pays the
taxes, and who receives the transfers? The groups must then be those of the gross income, for all the variables: this is the role
of {cmd:rank()}.{p_end}

{pstd}
Section 13.5 of the {browse "https://aabbdd12.github.io/SDASP3N/manual/DASP_MANUAL_V310.pdf#page=293":DASP 3.10 manual} gives the method and the examples.{p_end}

{marker options}{...}
{title:Options}

{dlgtab:The groups}

{phang}
{opth hsize(varname)} is the size of the household. The results then count persons, not households.{p_end}

{phang}
{opth rank(varname)} is the variable that makes the groups, for example the gross income. By default, the variable
itself.{p_end}

{phang}
{opt partition(#)} is the number of groups of the same size: 4 by default, the quartiles; 5, the quintiles; 10, the
deciles.{p_end}

{phang}
{opt type(cum)}: the shares added up from the poorest group. By default, the share of each group.{p_end}

{phang}
{opt vname(name)} creates a new variable: the number of the group of each household.{p_end}

{dlgtab:The results}

{phang}
{opt level(#)} is the level of confidence, 95 by default, and {opt conf(ts|lb|ub)} the interval: two-sided, the default,
or one bound only.{p_end}

{phang}
{opt dec(#)} is the number of decimals: 4 by default.{p_end}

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
An observation with a missing value in a variable, in {cmd:rank()} or in {cmd:hsize()} is left out, with a message that gives the number of observations
left out.{p_end}


{marker results}{...}
{title:Stored results}

{pstd}
{cmd:quinsh} stores in {cmd:e()} the estimates of its tables, in their order: {cmd:e(b)} and {cmd:e(se)}, the estimates and their standard errors, and {cmd:e(table)}, with the rows b, se, t, pvalue,
ll, ul, df and crit, as the {cmd:r(table)} of Stata. The names come from the tables: the row, after the column as an equation when a table has several columns of estimates. After Example 1, the first
one is {cmd:Quintile_1}: {cmd:display _b[Quintile_1]} gives the estimate, {cmd:display _se[Quintile_1]} its standard error. Also {cmd:e(df_r)}, {cmd:e(level)}, {cmd:e(conf)}, {cmd:e(cmd)},
{cmd:e(cmdline)} and {cmd:e(title)}. The estimates of the user (a regression, for example) are put aside while {cmd:quinsh} runs: they come back when it leaves no table of estimates.{p_end}

{marker examples}{...}
{title:Examples}

{p 4 4 2}Each example runs by a click on the blue links under it: in the Command window, or in the dialog box filled with the same options.{p_end}

{p 0 4}{cmd:Example 1:}  The shares of the total expenditure of the five quintiles.{p_end}

sysuse bkf94I, clear
quinsh exppc, hsize(size) partition(5)

{txt}      (Example 1: {stata "dasp_examples ex_quinsh_01":Run in Command Window} || {stata "dasp_examples ex_quinsh_db_01":Run in Dialog Box})


{p 0 4}{cmd:Example 2:}  The cumulative shares of the ten deciles.{p_end}

sysuse bkf94I, clear
quinsh exppc, hsize(size) partition(10) type(cum)

{txt}      (Example 2: {stata "dasp_examples ex_quinsh_02":Run in Command Window} || {stata "dasp_examples ex_quinsh_db_02":Run in Dialog Box})


{p 0 4}{cmd:Example 3:}  The shares of the gross income, of the tax and of the transfers, with a graph.{p_end}

sysuse can6, clear
quinsh X T B, rank(X) partition(5) dgra(3)

{txt}      (Example 3: {stata "dasp_examples ex_quinsh_03":Run in Command Window} || {stata "dasp_examples ex_quinsh_db_03":Run in Dialog Box})


{marker authors}{...}
{title:Authors}

{pstd}
Abdelkrim Araar and Jean-Yves Duclos{p_end}

{pstd}
For a problem or a question, write to {browse "mailto:aabd@ecn.ulaval.ca":Abdelkrim Araar}.{p_end}
