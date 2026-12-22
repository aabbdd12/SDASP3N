{smcl}
{* 22dec2026}{...}
{hline}
{hi:DASP 3.10: Distributive Analysis Stata Package}{right:{bf:PEP}}
help for {hi:itargetg}{right:Dialog box: {bf:{dialog itargetg}}}
{hline}

{title:Title}

{p2colset 5 17 19 2}{...}
{p2col:{bf:itargetg} {hline 2}}Poverty and the targeting of population groups{p_end}
{p2colreset}{...}


{marker syntax}{...}
{title:Syntax}

{p 8 17 2}
{cmd:itargetg} {varlist}{cmd:,} [{it:options}]

{p 4 4 2}
{it:varlist} is the variable of welfare, for example the expenditure per person.{p_end}

{synoptset 24 tabbed}{...}
{synopthdr}
{synoptline}
{syntab:The persons}
{synopt:{opth hs:ize(varname)}}size of the household; the results then count persons{p_end}
{synopt:{opth hg:roup(varname)}}the groups to compare{p_end}

{syntab:The index}
{synopt:{opt al:pha(#)}}the parameter of the FGT index; default 0{p_end}
{synopt:{opt pline(#)}}one poverty line: the results are in a table{p_end}
{synopt:{opt min(#)} {opt max(#)}}a range of poverty lines: the results are curves; default 0 to the 95th percentile{p_end}

{syntab:The transfer}
{synopt:{opt type(lump|prop)}}the same amount for each person, the default, or a percentage of the income{p_end}
{synopt:{opt constam(#)}}the amount, with {cmd:type(lump)}; default 1{p_end}
{synopt:{opt prop(#)}}the percentage, with {cmd:type(prop)}; default 1{p_end}
{synopt:{opt cnor(yes|no)}}the same budget for each group; default {cmd:cnor(no)}{p_end}

{syntab:The table}
{synopt:{opt dec(#)}}the number of decimals; default 9{p_end}
{synopt:{opt dste(0|1)}}the standard errors under the estimates, the default, or not{p_end}

{syntab:The curves}
{synopt:{opt dci(yes|no)}}the confidence interval; default {cmd:dci(no)}{p_end}
{synopt:{opt level(#)}}its level, in %; default 95{p_end}
{synopt:{opt conf(ts|lb|ub)}}its type: two-sided, the default, lower bound or upper bound{p_end}
{synopt:{opt dif(c1)}}the difference between each curve and the first one{p_end}
{synopt:{opt lres(0|1)}}list the points of the curves{p_end}
{synopt:{opt sres(filename)}}save the points of the curves in a Stata file{p_end}
{synopt:{opt dgra(0|1)}}draw the graph, the default, or not{p_end}
{synopt:{opt sgra(filename)}}save the graph{p_end}
{synopt:{opt egra(filename)}}export the graph as an image{p_end}
{synopt:{it:twoway_options}}any option of {help twoway_options}{p_end}
{synoptline}
{p 4 6 2}The sampling weight comes from {help svyset}.{p_end}


{marker description}{...}
{title:Description}

{pstd}
{cmd:itargetg} gives a small amount to every person of one group, and estimates how much poverty falls in this group and in the
whole population. It does it for each group, so that the groups can be compared. With one poverty line, the results are in a
table: the share of the group in the population, its FGT index, the impact on the poverty of the group and the impact on the
poverty of the population, with their standard errors. With a range of lines, {cmd:min()} and {cmd:max()}, the impacts are
curves along the poverty line.{p_end}

{pstd}
The best group depends on the index:{p_end}

{phang2}
{bf:For the headcount}, {cmd:alpha(0)}: the persons {it:just below} the line count, because the transfer takes them above it.{p_end}

{phang2}
{bf:For the poverty gap}, {cmd:alpha(1)}: {it:all} the poor of the group count, because each one comes closer to the line.{p_end}

{phang2}
{bf:For the severity}, {cmd:alpha(2)}: the poor again, and above all the poorest.{p_end}

{pstd}
Section 4.1 of the {browse "https://aabbdd12.github.io/SDASP3N/manual/DASP_MANUAL_V310.pdf#page=50":DASP 3.10 manual} gives
the method and the examples. {help ogtpr} looks for the amounts of each group that reduce poverty the most with a fixed
budget.{p_end}


{marker options}{...}
{title:Options}

{dlgtab:The persons}

{phang}
{opth hsize(varname)} is the size of the household. For example, if the welfare is the expenditure per person, each household
then counts as many times as it has members.{p_end}

{phang}
{opth hgroup(varname)} is a numeric variable of groups, for example 1 for the rural areas and 2 for the urban areas. The
labels of its values name the groups in the table and in the graph. Without {cmd:hgroup()}, the transfer goes to the whole
population.{p_end}

{dlgtab:The index}

{phang}
{opt alpha(#)} is the parameter of the FGT index: 0 by default, the headcount.{p_end}

{phang}
{opt pline(#)} is the poverty line. The results are then in a table.{p_end}

{phang}
{opt min(#)} and {opt max(#)} give a range of poverty lines: the results are then curves, drawn at 101 lines from {cmd:min()} to
{cmd:max()}. Without {cmd:pline()} and {cmd:max()}, the range goes from 0 to the 95th percentile of the welfare of the persons, a
round number (271,290 gives 300,000). With {cmd:max()} and without {cmd:min()}, it starts at the lowest welfare.{p_end}

{dlgtab:The transfer}

{phang}
{opt type(lump|prop)} is the scheme of the transfer: {cmd:lump}, the default, gives the same amount to each person of the group;
{cmd:prop} increases the income of each person of the group by a percentage.{p_end}

{phang}
{opt constam(#)} is the amount of {cmd:type(lump)}: 1 by default. With {cmd:cnor(yes)}, it is the budget per head of the
whole population, for the two types of transfer.{p_end}

{phang}
{opt prop(#)} is the percentage of {cmd:type(prop)}: 1 by default.{p_end}

{phang}
{opt cnor(yes|no)}: with {cmd:cnor(yes)}, each group receives the same budget: the impact is divided by the cost of the
transfer, per head of the population. A large group then no longer wins only because it is large. By default, {cmd:cnor(no)}.{p_end}

{dlgtab:The table}

{phang}
{opt dec(#)} is the number of decimals: 9 by default.{p_end}

{phang}
{opt dste(0|1)}: with {cmd:dste(1)}, the default, the standard errors are shown between parentheses under the estimates;
{cmd:dste(0)} does not show them.{p_end}

{dlgtab:The curves}

{phang}
{opt dci(yes|no)}: with {cmd:dci(yes)}, the graph shows the confidence interval of each curve.{p_end}

{phang}
{opt level(#)} is the level of the confidence interval, in %: 95 by default.{p_end}

{phang}
{opt conf(ts|lb|ub)} is the type of the confidence interval: {cmd:ts}, two-sided, the default; {cmd:lb}, a lower bound;
{cmd:ub}, an upper bound.{p_end}

{phang}
{opt dif(c1)} draws the difference between each curve and the first one.{p_end}

{phang}
{opt lres(1)} lists the coordinates of the points of the curves.{p_end}

{phang}
{opt sres(filename)} saves the coordinates of the points of the curves in a Stata file.{p_end}

{phang}
{opt dgra(0)} does not draw the graph. By default, it is drawn.{p_end}

{phang}
{opt sgra(filename)} saves the graph in the Stata format (*.gph).{p_end}

{phang}
{opt egra(filename)} exports the graph as an image (*.png, *.eps, *.wmf...).{p_end}

{phang}
{it:twoway_options} are any of the options of {help twoway_options}: titles, axes, legend...{p_end}


{marker remarks}{...}
{title:Remarks}

{pstd}
The sampling design comes from {help svyset}: the weight, the strata and the primary sampling units. Without {cmd:svyset},
each observation has the same weight and the sample is a simple random sample.{p_end}

{pstd}
An observation with a missing value in the welfare, in {cmd:hsize()} or in {cmd:hgroup()} is left out, with a message that gives
the number of observations left out.{p_end}


{marker results}{...}
{title:Stored results}

{pstd}
{cmd:itargetg} stores in {cmd:e()} the estimates of its tables, in their order: {cmd:e(b)} and {cmd:e(se)}, the estimates and their standard errors, and {cmd:e(table)}, with the rows b, se, t, pvalue, ll, ul, df and crit, as the {cmd:r(table)} of Stata. The names come from the tables: the row, after the column as an equation when a table has several columns of estimates. After Example 1, the first one is {cmd:Population_Share:Sector_1}: {cmd:display _b[Population_Share:Sector_1]} gives the estimate, {cmd:display _se[Population_Share:Sector_1]} its standard error. Also {cmd:e(df_r)}, {cmd:e(level)}, {cmd:e(conf)}, {cmd:e(cmd)}, {cmd:e(cmdline)} and {cmd:e(title)}. The estimates of the user (a regression, for example) are put aside while {cmd:itargetg} runs: they come back when it leaves no table of estimates.{p_end}


{marker examples}{...}
{title:Examples}

{p 4 4 2}Each example runs by a click on the blue links under it: in the Command window, or in the dialog box filled with the same options.{p_end}

{p 0 4}{cmd:Example 1:}  The impact on the headcount of the same transfer to each sector.{p_end}

sysuse Nigeria_2004I, clear
itargetg income, alpha(0) pline(12000) hsize(hhsize) hgroup(sector) constam(1) cnor(yes)

{txt}      (Example 1: {stata "dasp_examples ex_itargetg_01":Run in Command Window} || {stata "dasp_examples ex_itargetg_db_01":Run in Dialog Box})


{p 0 4}{cmd:Example 2:}  The impact at each line of a transfer proportional to the income.{p_end}

sysuse Nigeria_2004I, clear
itargetg income, hsize(hhsize) hgroup(sector) alpha(0) type(prop) min(0) max(30000)

{txt}      (Example 2: {stata "dasp_examples ex_itargetg_02":Run in Command Window} || {stata "dasp_examples ex_itargetg_db_02":Run in Dialog Box})


{marker authors}{...}
{title:Authors}

{pstd}
Abdelkrim Araar and Jean-Yves Duclos{p_end}

{pstd}
For a problem or a question, write to {browse "mailto:aabd@ecn.ulaval.ca":Abdelkrim Araar}.{p_end}
