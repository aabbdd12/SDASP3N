{smcl}
{* 22dec2026}{...}
{hline}
{hi:DASP 3.10: Distributive Analysis Stata Package}{right:{bf:PEP}}
help for {hi:itargetc}{right:Dialog box: {bf:{dialog itargetc}}}
{hline}

{title:Title}

{p2colset 5 17 19 2}{...}
{p2col:{bf:itargetc} {hline 2}}Poverty and the targeting of the components of income{p_end}
{p2colreset}{...}


{marker syntax}{...}
{title:Syntax}

{p 8 17 2}
{cmd:itargetc} {varlist}{cmd:,} {opth clist(varlist)} [{it:options}]

{p 4 4 2}
{it:varlist} is the variable of welfare, for example the total income per person.{p_end}

{synoptset 24 tabbed}{...}
{synopthdr}
{synoptline}
{syntab:The persons}
{synopt:{opth hs:ize(varname)}}size of the household; the results then count persons{p_end}

{syntab:The components}
{p2coldent:* {opth clist(varlist)}}the sources of income, per person, in the unit of the welfare{p_end}

{syntab:The index}
{synopt:{opt al:pha(#)}}the parameter of the FGT index; default 0{p_end}
{synopt:{opt pline(#)}}one poverty line: the results are in a table{p_end}
{synopt:{opt min(#)} {opt max(#)}}a range of poverty lines: the results are curves; default 0 to the 95th percentile{p_end}

{syntab:The change}
{synopt:{opt type(lump|prop)}}the same amount for each person who has the component, the default, or a percentage of it{p_end}
{synopt:{opt constam(#)}}the amount, with {cmd:type(lump)}; default 1{p_end}
{synopt:{opt prop(#)}}the percentage, with {cmd:type(prop)}; default 100{p_end}
{synopt:{opt cnor(yes|no)}}the same budget for each component; default {cmd:cnor(no)}{p_end}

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
{p 4 6 2}* This option is required, with {cmd:pline()} or {cmd:max()}.{p_end}
{p 4 6 2}The sampling weight comes from {help svyset}.{p_end}


{marker description}{...}
{title:Description}

{pstd}
A household earns its income from several sources: a wage, the harvest, a small business, the money sent by relatives. Which
source should grow, to reduce poverty the most? {cmd:itargetc} increases one source at a time, and estimates how much poverty
falls. With one poverty line, the results are in a table: for each source, the share of the persons who have it, the FGT index,
the impact on the poverty of the persons who have it, and the impact on the poverty of the population, with their standard
errors. With a range of lines, {cmd:min()} and {cmd:max()}, the impacts are curves along the poverty line.{p_end}

{pstd}
A source of income reduces poverty when the poor receive it; its size is another question.{p_end}

{phang2}
{bf:Growth of 1%}, {cmd:type(prop) prop(1)}. A large source gives more money, so it often has the largest effect. But this
growth also costs more.{p_end}

{phang2}
{bf:The same budget}, {cmd:cnor(yes)}. Each source receives the same amount of money. Now only one thing counts: the part of
this money that goes to the poor.{p_end}

{pstd}
Section 4.4 of the {browse "https://aabbdd12.github.io/SDASP3N/manual/DASP_MANUAL_V310.pdf#page=71":DASP 3.10 manual} gives
the method and the examples. {help itargetg} targets population groups.{p_end}


{marker options}{...}
{title:Options}

{dlgtab:The persons}

{phang}
{opth hsize(varname)} is the size of the household. The results then count persons, not households.{p_end}

{dlgtab:The components}

{phang}
{opth clist(varlist)} gives the components of the welfare, for example the sources of income. They are per person, in the
same unit as the welfare variable, and their sum is the welfare. It is required.{p_end}

{dlgtab:The index}

{phang}
{opt alpha(#)} is the parameter of the FGT index: 0 by default, the headcount.{p_end}

{phang}
{opt pline(#)} is the poverty line. The results are then in a table.{p_end}

{phang}
{opt min(#)} and {opt max(#)} give a range of poverty lines: the results are then curves, drawn at 101 lines from {cmd:min()} to
{cmd:max()}. Without {cmd:pline()} and {cmd:max()}, the range goes from 0 to the 95th percentile of the welfare of the persons, a
round number (271,290 gives 300,000). With {cmd:max()} and without {cmd:min()}, it starts at the lowest welfare.{p_end}

{dlgtab:The change}

{phang}
{opt type(lump|prop)} is the scheme of the change: {cmd:lump}, the default, gives the same amount to each person who has the
component, like a group of {help itargetg}, but here the groups overlap: a person can have several sources; {cmd:prop}
increases the component of each person by a percentage.{p_end}

{phang}
{opt constam(#)} is the amount that each person with the component receives, with {cmd:type(lump)}: 1 by default. With
{cmd:cnor(yes)}, it is the budget per head of the whole population, for the two types of change.{p_end}

{phang}
{opt prop(#)} is the increase of the component, in %, with {cmd:type(prop)}: 100 by default.{p_end}

{phang}
{opt cnor(yes|no)}: with {cmd:cnor(yes)}, each component receives the same budget: the impact is divided by the cost of the
change, per head of the population. With {cmd:type(prop)}, the money is shared between the persons in proportion to the income
that they already have from this source. By default, {cmd:cnor(no)}.{p_end}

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


{marker formula}{...}
{title:How it is calculated}

{pstd}
The income of the person i is the sum of its components, yᵢ = Σⱼ yᵢⱼ. Let μⱼ be the mean of the component j, φⱼ the share of
the persons who have it, rᵢ = (z − yᵢ)₊ / z the relative gap, and E[.] the weighted mean in the population. With alpha of 1 or
more, the impact on the poverty of the country is:{p_end}

      {bf:type(prop)}:   − (α / z) × E[ rᵢ^(α−1) yᵢⱼ ]

      {bf:type(lump)}:   − (α / z) × φⱼ × Pⱼ(z; α−1)

{pstd}
where Pⱼ is the FGT index of the persons who have the component. With alpha = 0, the impact is − f(z) × the mean of yᵢⱼ of the
persons at the line, with {cmd:type(prop)}, and − φⱼ fⱼ(z) with {cmd:type(lump)}, where f is a density at the line. With
{cmd:cnor(yes)}, the impact is divided by μⱼ ({cmd:type(prop)}) or by φⱼ ({cmd:type(lump)}). It is then multiplied by
{cmd:prop()}/100 ({cmd:type(prop)}; {cmd:constam()} with {cmd:cnor(yes)}) or by {cmd:constam()} ({cmd:type(lump)}).{p_end}

{pstd}
For the poverty gap, the rule is simple: with the same budget and {cmd:type(prop)}, the impact is the share of the source that
goes to the poor, times the budget, divided by the line.{p_end}


{marker remarks}{...}
{title:Remarks}

{pstd}
The sampling design comes from {help svyset}: the weight, the strata and the primary sampling units. Without {cmd:svyset},
each observation has the same weight and the sample is a simple random sample.{p_end}

{pstd}
An observation with a missing value in the welfare, in {cmd:hsize()} or in a component is left out, with a message that gives
the number of observations left out.{p_end}


{marker results}{...}
{title:Stored results}

{pstd}
{cmd:itargetc} stores in {cmd:e()} the estimates of its tables, in their order: {cmd:e(b)} and {cmd:e(se)}, the estimates and their standard errors, and {cmd:e(table)}, with the rows b, se, t, pvalue, ll, ul, df and crit, as the {cmd:r(table)} of Stata. The names come from the tables: the row, after the column as an equation when a table has several columns of estimates. After Example 1, the first one is {cmd:Population_Share:source1}: {cmd:display _b[Population_Share:source1]} gives the estimate, {cmd:display _se[Population_Share:source1]} its standard error. Also {cmd:e(df_r)}, {cmd:e(level)}, {cmd:e(conf)}, {cmd:e(cmd)}, {cmd:e(cmdline)} and {cmd:e(title)}. The estimates of the user (a regression, for example) are put aside while {cmd:itargetc} runs: they come back when it leaves no table of estimates.{p_end}


{marker examples}{...}
{title:Examples}

{p 4 4 2}Each example runs by a click on the blue links under it: in the Command window, or in the dialog box filled with the same options.{p_end}

{p 0 4}{cmd:Example 1:}  The impact on the headcount of a transfer proportional to each source.{p_end}

sysuse Nigeria_2004I, clear
itargetc income, alpha(0) pline(12000) hsize(hhsize) clist(source1 source2 source3) cnor(yes)

{txt}      (Example 1: {stata "dasp_examples ex_itargetc_01":Run in Command Window} || {stata "dasp_examples ex_itargetc_db_01":Run in Dialog Box})


{p 0 4}{cmd:Example 2:}  The impact at each line, from 0 to 30,000 naira, with confidence intervals.{p_end}

sysuse Nigeria_2004I, clear
itargetc income, alpha(0) hsize(hhsize) clist(source1 source2 source3) min(0) max(30000) cnor(yes) dci(yes) level(95)

{txt}      (Example 2: {stata "dasp_examples ex_itargetc_02":Run in Command Window} || {stata "dasp_examples ex_itargetc_db_02":Run in Dialog Box})


{marker authors}{...}
{title:Authors}

{pstd}
Abdelkrim Araar and Jean-Yves Duclos{p_end}

{pstd}
For a problem or a question, write to {browse "mailto:aabd@ecn.ulaval.ca":Abdelkrim Araar}.{p_end}
