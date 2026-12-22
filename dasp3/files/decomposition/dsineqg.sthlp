{smcl}
{* 22dec2026}{...}
{hline}
{hi:DASP 3.10: Distributive Analysis Stata Package}{right:{bf:PEP}}
help for {hi:dsineqg}{right:Dialog box: {bf:{dialog dsineqg}}}
{hline}

{title:Title}

{p2colset 5 13 15 2}{...}
{p2col:{bf:dsineqg} {hline 2}}The decomposition of inequality indices by groups, with the Shapley approach{p_end}
{p2colreset}{...}


{marker syntax}{...}
{title:Syntax}

{p 8 13 2}
{cmd:dsineqg} {varname}{cmd:,} {opth hg:roup(varname)} [{it:options}]

{p 4 4 2}
{it:varname} is the variable of welfare, for example the expenditure per person.{p_end}

{synoptset 26 tabbed}{...}
{synopthdr}
{synoptline}
{syntab:The persons}
{synopt:{opth hs:ize(varname)}}size of the household; the results then count persons{p_end}
{p2coldent:* {opth hg:roup(varname)}}the variable of the groups{p_end}

{syntab:The index}
{synopt:{opt index(gini|atk|cvar|ge)}}the Gini index, the default, Atkinson, the coefficient of variation, or entropy{p_end}
{synopt:{opt eps:ilon(#)}}the parameter of the index of Atkinson; default 0.5{p_end}
{synopt:{opt theta(#)}}the parameter of the entropy index; default 0.5{p_end}

{syntab:The results}
{synopt:{opt dec(#)}}the number of decimals; default 6{p_end}
{synopt:{opt dgra(1|2|3|4)}}a histogram, squares, a pie or a ring; default: no graph{p_end}
{synopt:{opt gval(legend|graph)}}where the shares are written{p_end}
{synopt:{opt gcol(soft|vivid|gray #)}}the colours, and their intensity from 1 to 100; default {cmd:soft}{p_end}
{synopt:{opt sgra(filename)}}save the graph{p_end}
{synopt:{opt egra(filename)}}export the graph as an image{p_end}
{synoptline}
{p 4 6 2}* These options are required.{p_end}
{p 4 6 2}The sampling weight comes from {help svyset}.{p_end}


{marker description}{...}
{title:Description}

{pstd}
The entropy index has two parts, and the Gini index three. The other indices have no formula of this kind. {cmd:dsineqg} uses
another way, the Shapley approach. It works with the Gini index, the index of Atkinson, the coefficient of variation and the
entropy index. The parts are always two, and they add up to the index, without a remainder.{p_end}

{pstd}
Inequality has two sources: the gaps between the groups, and the gaps within them. Remove one, and look at how much the index
falls. Then remove the other one. The answer depends on which one goes first. So do it in the two orders, and take the mean. The
command then divides the part within the groups between them, with the Shapley approach again.{p_end}

{pstd}
Section 9.10 of the {browse "https://aabbdd12.github.io/SDASP3N/manual/DASP_MANUAL_V310.pdf#page=183":DASP 3.10 manual} gives
the method and the examples.{p_end}

{marker options}{...}
{title:Options}

{dlgtab:The persons}

{phang}
{opth hsize(varname)} is the size of the household. The results then count persons, not households.{p_end}

{phang}
{opth hgroup(varname)} is the variable of the groups, for example 1 for the rural households and 2 for the urban ones. It is
required.{p_end}

{dlgtab:The index}

{phang}
{opt index(gini|atk|cvar|ge)} is the index: {cmd:gini}, the default, the Gini index; {cmd:atk}, the index of Atkinson;
{cmd:cvar}, the coefficient of variation; {cmd:ge}, the generalised entropy index.{p_end}

{phang}
{opt epsilon(#)} is the parameter of the index of Atkinson: 0.5 by default.{p_end}

{phang}
{opt theta(#)} is the parameter of the entropy index: 0.5 by default.{p_end}

{dlgtab:The results}

{phang}
{opt dec(#)} is the number of decimals: 6 by default.{p_end}

{phang}
{opt dgra(1|2|3|4)} draws the decomposition: {cmd:1}, a histogram; {cmd:2}, squares, whose area is the share; {cmd:3}, a pie; {cmd:4}, a ring. By default, no graph.{p_end}

{phang}
{opt gval(legend|graph)} says where the shares are written: in the legend, or on the graph. A part that is too small for its
number keeps it in the legend. By default, on the graph with the squares, and in the legend with the others.{p_end}

{phang}
{opt gcol(soft|vivid|gray #)} gives the colours: {cmd:soft}, the default; {cmd:vivid}; or {cmd:gray}, for printing. A number from
1 to 100 is their intensity: {cmd:gcol(soft 60)}; alone, it is for the vivid colours.{p_end}

{phang}
{opt sgra(filename)} saves the graph in the Stata format (*.gph); {opt egra(filename)} exports it (*.png, *.pdf, *.eps...).{p_end}

{phang}
With a graph, the options of {help twoway_options} are accepted, for example {cmd:title()}. To draw other results in the same
way, see {help decgraph}.{p_end}


{marker formula}{...}
{title:How it is calculated}

{pstd}
Let I(y) be the index of the incomes as they are. When each person has the mean of her group, the index is I(μₖ). When the
incomes of each group k are multiplied by μ/μₖ, all the groups have the same mean, and the index is I(y μ/μₖ). The part between
the groups is:{p_end}

                 I(y) − I(y μ/μₖ) + I(μₖ)
      Between = ──────────────────────────
                            2

{pstd}
and the part within them is the rest, I(y) minus this number. To divide the part within the groups, the groups lose their gaps
one after the other, in each order; one more group doubles the time of the calculation.{p_end}

{marker remarks}{...}
{title:Remarks}

{pstd}
The sampling design comes from {help svyset}: the weight, the strata and the primary sampling units. Without {cmd:svyset},
each observation has the same weight and the sample is a simple random sample. {cmd:dsineqg} gives the estimates only, without standard errors. For the precision of the part between the groups, use
{help dentropyg}.{p_end}

{pstd}
An observation with a missing value in the welfare, in {cmd:hsize()} or in {cmd:hgroup()} is left out, with a message that gives the number of observations
left out.{p_end}


{marker examples}{...}
{title:Examples}

{p 4 4 2}Each example runs by a click on the blue links under it: in the Command window, or in the dialog box filled with the same options.{p_end}

{p 0 4}{cmd:Example 1:}  The index of Atkinson (epsilon = 0.5) split between the socio-economic groups.{p_end}

sysuse bkf98I, clear
dsineqg exppcz, hgroup(gse) index(atk) epsilon(0.5) hsize(size)

{txt}      (Example 1: {stata "dasp_examples ex_dsineqg_01":Run in Command Window} || {stata "dasp_examples ex_dsineqg_db_01":Run in Dialog Box})


{p 0 4}{cmd:Example 2:}  The Gini index, with a graph.{p_end}

sysuse bkf94I, clear
dsineqg exppc, hgroup(gse) hsize(size) index(gini) dgra(1)

{txt}      (Example 2: {stata "dasp_examples ex_dsineqg_02":Run in Command Window} || {stata "dasp_examples ex_dsineqg_db_02":Run in Dialog Box})


{marker results}{...}
{title:Stored results}

{pstd}
{cmd:dsineqg} stores in {cmd:e()}:{p_end}

{synoptset 14 tabbed}{...}
{p2col 5 14 18 2: Scalars}{p_end}
{synopt:{cmd:e(total)}}the index{p_end}
{synopt:{cmd:e(between)}}the part between the groups{p_end}
{synopt:{cmd:e(within)}}the part within the groups{p_end}
{p2col 5 14 18 2: Matrices}{p_end}
{synopt:{cmd:e(groups)}}the contribution of each group, absolute and relative{p_end}

{pstd}
{cmd:dsineqg} stores in {cmd:e()} the estimates of its tables, in their order: {cmd:e(b)} and {cmd:e(se)}, the estimates and their standard errors, and {cmd:e(table)}, with the rows b, se, t, pvalue, ll, ul, df and crit, as the {cmd:r(table)} of Stata. The names come from the tables: the row, after the column as an equation when a table has several columns of estimates. After Example 1, the first one is {cmd:Absolute_Contribution:Inter_Group}: {cmd:display _b[Absolute_Contribution:Inter_Group]} gives the estimate, {cmd:display _se[Absolute_Contribution:Inter_Group]} its standard error. Also {cmd:e(df_r)}, {cmd:e(level)}, {cmd:e(conf)}, {cmd:e(cmd)}, {cmd:e(cmdline)} and {cmd:e(title)}. The estimates of the user (a regression, for example) are put aside while {cmd:dsineqg} runs: they come back when it leaves no table of estimates.{p_end}


{marker references}{...}
{title:References}

{phang}
Araar, A. and Duclos, J.-Y. (2008). "An Algorithm for Computing the Shapley Value". Mimeo, PEP and CIRPEE, Université Laval.{p_end}

{phang}
Shorrocks, A. (2013). "Decomposition Procedures for Distributional Analysis: a Unified Framework Based on the Shapley Value".
{it:Journal of Economic Inequality}, 11(1), 99-126.{p_end}


{marker authors}{...}
{title:Authors}

{pstd}
Abdelkrim Araar and Jean-Yves Duclos{p_end}

{pstd}
For a problem or a question, write to {browse "mailto:aabd@ecn.ulaval.ca":Abdelkrim Araar}.{p_end}
