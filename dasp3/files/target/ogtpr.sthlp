{smcl}
{* 22dec2026}{...}
{hline}
{hi:DASP 3.10: Distributive Analysis Stata Package}{right:{bf:PEP}}
help for {hi:ogtpr}{right:Dialog box: {bf:{dialog ogtpr}}}
{hline}

{title:Title}

{p2colset 5 14 16 2}{...}
{p2col:{bf:ogtpr} {hline 2}}The optimal targeting of population groups for poverty reduction{p_end}
{p2colreset}{...}


{marker syntax}{...}
{title:Syntax}

{p 8 14 2}
{cmd:ogtpr} {varname}{cmd:,} {opth hg:roup(varname)} {opt pl:ine(#)} {opt trans(#)} [{it:options}]

{p 4 4 2}
{it:varname} is the variable of welfare, for example the expenditure per person.{p_end}

{synoptset 28 tabbed}{...}
{synopthdr}
{synoptline}
{syntab:The persons}
{synopt:{opth hs:ize(varname)}}size of the household; the results then count persons{p_end}
{p2coldent:* {opth hg:roup(varname)}}the groups that can receive a transfer{p_end}

{syntab:The index}
{synopt:{opt al:pha(#)}}the parameter of the FGT index; default 0{p_end}
{p2coldent:* {opt pl:ine(#)}}the poverty line{p_end}

{syntab:The budget}
{p2coldent:* {opt trans(#)}}the budget, per head of the whole population{p_end}
{synopt:{opt parti:tion(adaptive|fixed)}}the amounts to compare: the real distances to the line, the default, or a grid{p_end}
{synopt:{opt part(#)}}the number of parts of the grid; it asks for the grid; default 400{p_end}

{syntab:The results}
{synopt:{opt ered(0|1)}}estimate the change in poverty and the quality of the indicator{p_end}
{synopt:{opt dec(#)}}the number of decimals of the first table; default 3{p_end}
{synoptline}
{p 4 6 2}* These options are required.{p_end}
{p 4 6 2}The sampling weight comes from {help svyset}.{p_end}


{marker description}{...}
{title:Description}

{pstd}
A government has a fixed budget. It can recognise the groups, but not the poor inside each group: all the members of a group
receive the same amount. {cmd:ogtpr} looks for the amounts that reduce poverty the most. The first table gives the amount that
each member of a group receives (G.P.C., per member of the group) and its cost per head of the country.{p_end}

{pstd}
There are two ways to share the budget:{p_end}

{phang2}
{bf:Each group receives its own amount.} This is what {cmd:ogtpr} calculates. The occupation or the area of a person is easy to
observe.{p_end}

{phang2}
{bf:Each poor person receives exactly what is needed.} This is the {it:perfect targeting}. It needs the income of everybody,
which nobody knows. It is the limit, used to judge the first way.{p_end}

{pstd}
With {cmd:ered(1)}, the command compares the two: the fall of poverty with the transfers to the groups, the fall with the
perfect targeting of the same budget, and their ratio, {it:the quality of the indicator}. Use it to choose between two ways to
make the groups.{p_end}

{pstd}
Section 4.2 of the {browse "https://aabbdd12.github.io/SDASP3N/manual/DASP_MANUAL_V310.pdf#page=56":DASP 3.10 manual} gives
the method and the examples. {help itargetg} gives the impact of a small transfer to each group.{p_end}


{marker options}{...}
{title:Options}

{dlgtab:The persons}

{phang}
{opth hsize(varname)} is the size of the household. The results then count persons, not households.{p_end}

{phang}
{opth hgroup(varname)} gives the groups that can receive a transfer, for example the areas or the occupations. All the members
of a group receive the same amount. It is required.{p_end}

{dlgtab:The index}

{phang}
{opt alpha(#)} is the parameter of the FGT index: 0 by default, the headcount. The best group depends on the index.{p_end}

{phang}
{opt pline(#)} is the poverty line. It is required.{p_end}

{dlgtab:The budget}

{phang}
{opt trans(#)} is the budget, per head of the whole population. It is required.{p_end}

{phang}
{opt partition(adaptive|fixed)} says how the size of each transfer is searched.{p_end}
{phang2}{cmd:adaptive}, the default, without a grid. For alpha = 0, poverty falls only when a transfer reaches the poverty gap of
a household: the transfers compared are these gaps, among those that the rest of the budget can pay; the small part of the
budget that can take nobody out of poverty is left unused. For alpha of 1 or more, the transfers equalise the marginal fall of
poverty per unit of cost between the groups helped, which is the optimum.{p_end}
{phang2}{cmd:fixed}, on a uniform grid of {cmd:part()} points between 0 and the largest useful transfer.{p_end}

{phang}
{opt part(#)} is the number of points of the grid of {cmd:partition(fixed)}: 400 if it is not given. With {cmd:part()} and
without {cmd:partition()}, the grid is used.{p_end}

{dlgtab:The results}

{phang}
{opt ered(1)} estimates the change in poverty, with the transfers to the groups and with the perfect targeting, and the quality
of the group indicator: the first change divided by the second, in %.{p_end}

{phang}
{opt dec(#)} is the number of decimals of the first table: 3 by default.{p_end}


{marker method}{...}
{title:How it is calculated}

{pstd}
Let φ_g be the share of the group g in the population, τ_g the amount that each member of the group receives, P_g the FGT index
of the group, and τ the budget per head. The command looks for the amounts τ_g, all positive or zero, that make the FGT index of
the population as low as possible, with the budget as a constraint:{p_end}

      minimize   Σ_g φ_g P_g(z; α | τ_g)     with   Σ_g φ_g τ_g = τ

{pstd}
{bf:For the headcount}, the search goes step by step. At each step, the command compares all the groups and all the amounts
that the rest of the budget can pay. It keeps the transfer that takes the most persons out of poverty {it:for each unit of money},
and begins again until the budget is used. The lines {it:Sequence} of the results show these steps. The result is
close to the best possible one.{p_end}

{pstd}
{bf:For alpha equal to 1 or more}, the last unit of money must have the same effect in each group that receives money. If it
had more effect in one group, the budget should move to this group.{p_end}

{pstd}
{bf:Perfect targeting.} For the headcount, the budget first goes to the poor persons who are the closest to the line, each one
receiving exactly the missing amount. For the poverty gap, each unit given to a poor person has the same effect, so the gap
falls by τ/z.{p_end}


{marker remarks}{...}
{title:Remarks}

{pstd}
The sampling design comes from {help svyset}: the weight, the strata and the primary sampling units. Without {cmd:svyset},
each observation has the same weight and the sample is a simple random sample.{p_end}

{pstd}
An observation with a missing value in the welfare, in {cmd:hsize()}, in {cmd:hgroup()} or in the sampling weight is left out,
with a message that gives the number of observations left out.{p_end}

{pstd}
The small amounts of the results come from a few households of the sample that are very close to the line: trust the large
amounts, not the small ones.{p_end}

{pstd}
{bf:New variables.} The command adds to the data the variable {it:varname}{cmd:_tr}: the welfare after the transfers to the
groups. It can be used with the other commands of DASP. With {cmd:ered(1)}, the variable {cmd:ptrans} is the amount that each
person would receive with the perfect targeting.{p_end}


{marker results}{...}
{title:Stored results}

{pstd}
{cmd:ogtpr} stores in {cmd:e()} the estimates of its tables, in their order: {cmd:e(b)} and {cmd:e(se)}, the estimates and their standard errors, and {cmd:e(table)}, with the rows b, se, t, pvalue, ll, ul, df and crit, as the {cmd:r(table)} of Stata. The names come from the tables: the row, after the column as an equation when a table has several columns of estimates. After Example 1, the first one is {cmd:FGT_index:Wage_earner_public_sector}: {cmd:display _b[FGT_index:Wage_earner_public_sector]} gives the estimate, {cmd:display _se[FGT_index:Wage_earner_public_sector]} its standard error. Also {cmd:e(df_r)}, {cmd:e(level)}, {cmd:e(conf)}, {cmd:e(cmd)}, {cmd:e(cmdline)} and {cmd:e(title)}. The estimates of the user (a regression, for example) are put aside while {cmd:ogtpr} runs: they come back when it leaves no table of estimates.{p_end}


{marker examples}{...}
{title:Examples}

{p 4 4 2}Each example runs by a click on the blue links under it: in the Command window, or in the dialog box filled with the same options.{p_end}

{p 0 4}{cmd:Example 1:}  The optimal allocation of a budget between the socio-economic groups.{p_end}

sysuse bkf98I, clear
ogtpr exppc, hgroup(gse) hsize(size) alpha(0) pline(80000) trans(4000) ered(1)

{txt}      (Example 1: {stata "dasp_examples ex_ogtpr_01":Run in Command Window} || {stata "dasp_examples ex_ogtpr_db_01":Run in Dialog Box})


{p 0 4}{cmd:Example 2:}  The same, in steps of 1,000 francs.{p_end}

sysuse bkf98I, clear
ogtpr exppc, hgroup(gse) hsize(size) alpha(0) pline(80000) trans(4000) part(1000) ered(1)

{txt}      (Example 2: {stata "dasp_examples ex_ogtpr_02":Run in Command Window} || {stata "dasp_examples ex_ogtpr_db_02":Run in Dialog Box})


{marker references}{...}
{title:References}

{phang}
Araar, A. (2026). {it:Optimal Group Targeting for Poverty Reduction: Bridging Theory and Algorithm}. Zenodo.
{browse "https://doi.org/10.5281/zenodo.21216710":doi.org/10.5281/zenodo.21216710}{p_end}

{phang}
Araar, A. and Tiberti, L. (2020).
{browse "https://aabbdd12.github.io/SDASP3N/dasp3/refs/Optimal_Targeting_and_Poverty_Reduction_april2020.pdf":Optimal Population Group Targeting and Poverty Reduction}.
Mimeo.{p_end}


{marker authors}{...}
{title:Authors}

{pstd}
Abdelkrim Araar{p_end}

{pstd}
For a problem or a question, write to {browse "mailto:aabd@ecn.ulaval.ca":Abdelkrim Araar}.{p_end}
