{smcl}
{* 22dec2026}{...}
{hline}
{hi:DASP 3.10: Distributive Analysis Stata Package}{right:{bf:PEP}}
help for {hi:dsineqs}{right:Dialog box: {bf:{dialog dsineqs}}}
{hline}

{title:Title}

{p2colset 5 13 15 2}{...}
{p2col:{bf:dsineqs} {hline 2}}The decomposition of inequality indices by sources of income, with the Shapley approach{p_end}
{p2colreset}{...}


{marker syntax}{...}
{title:Syntax}

{p 8 13 2}
{cmd:dsineqs} {varlist} [{cmd:,} {it:options}]

{p 4 4 2}
{it:varlist} is the list of the sources of income, per person, in the same unit: their sum is the total income.{p_end}

{synoptset 26 tabbed}{...}
{synopthdr}
{synoptline}
{syntab:The persons}
{synopt:{opth hs:ize(varname)}}size of the household; the results then count persons{p_end}

{syntab:The index}
{synopt:{opt index(gini|atk|cvar|ge)}}the Gini index, the default, Atkinson, the coefficient of variation, or entropy{p_end}
{synopt:{opt eps:ilon(#)}}the parameter of the index of Atkinson; default 0.5{p_end}
{synopt:{opt theta(#)}}the parameter of the entropy index; default 0.5{p_end}
{synopt:{opt method(mean|zero)}}what replaces a source that is taken away; default {cmd:mean}{p_end}
{synopt:{opt scale(normal|log)}}the sources add up to the income, the default, or to its logarithm{p_end}

{syntab:The results}
{synopt:{opt dec(#)}}the number of decimals; default 6{p_end}
{synopt:{opt dgra(1|2|3|4)}}a histogram, squares, a pie or a ring; default: no graph{p_end}
{synopt:{opt gval(legend|graph)}}where the shares are written{p_end}
{synopt:{opt gcol(soft|vivid|gray #)}}the colours, and their intensity from 1 to 100; default {cmd:soft}{p_end}
{synopt:{opt sgra(filename)}}save the graph{p_end}
{synopt:{opt egra(filename)}}export the graph as an image{p_end}
{synoptline}
{p 4 6 2}The sampling weight comes from {help svyset}.{p_end}


{marker description}{...}
{title:Description}

{pstd}
The formula of Rao is for the Gini index only. {cmd:dsineqs} divides four indices between the sources, with one method for all of
them: the Shapley approach. How much inequality comes from the wages? Give to each person the mean of the wages, in the place of
her own wage, and look at how much the index falls. The fall depends on what was done before to the other sources. So do it in
all the orders, and take the mean. The parts add up to the index.{p_end}

{pstd}
Section 9.12 of the {browse "https://aabbdd12.github.io/SDASP3N/manual/DASP_MANUAL_V310.pdf#page=193":DASP 3.10 manual} gives
the method and the examples. {help diginis} gives the standard errors of a contribution to the Gini index.{p_end}

{marker options}{...}
{title:Options}

{dlgtab:The persons}

{phang}
{opth hsize(varname)} is the size of the household. The results then count persons, not households.{p_end}

{dlgtab:The index}

{phang}
{opt index(gini|atk|cvar|ge)} is the index: {cmd:gini}, the default, the Gini index; {cmd:atk}, the index of Atkinson;
{cmd:cvar}, the coefficient of variation; {cmd:ge}, the generalised entropy index.{p_end}

{phang}
{opt epsilon(#)} is the parameter of the index of Atkinson: 0.5 by default.{p_end}

{phang}
{opt theta(#)} is the parameter of the entropy index: 0.5 by default.{p_end}

{phang}
{opt method(mean|zero)}: a source that is taken away is replaced by its mean, the default, or by zero. Keep the rule of the
mean: the rule of zero answers another question.{p_end}

{phang}
{opt scale(log)}: the sources add up to the logarithm of the income, as the terms of a regression of the logarithm of the income ({help rbdineq} uses it); the income is then the exponential of their sum. By default, {cmd:scale(normal)}: the sources add up to the income.{p_end}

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
For a group S of sources, let I(S) be the index when the persons have their own income from these sources, and the mean of the
others. The contribution of the source j is the mean of its effect over all the orders: for each group S of sources without j,
with s sources,{p_end}

      weight = s! (J − s − 1)! / J!        effect = I(S with j) − I(S)

{pstd}
and the contribution is the sum of the weights times the effects, where J is the number of sources. When all the sources are
equal for all, the index is 0: so the contributions add up to the index I. With J sources, the command calculates 2^J indices:
one more source doubles the time.{p_end}

{marker remarks}{...}
{title:Remarks}

{pstd}
The sampling design comes from {help svyset}: the weight, the strata and the primary sampling units. Without {cmd:svyset},
each observation has the same weight and the sample is a simple random sample. {cmd:dsineqs} gives the estimates only, without standard errors.{p_end}

{pstd}
An observation with a missing value in a source or in {cmd:hsize()} is left out, with a message that gives the number of observations
left out.{p_end}


{marker examples}{...}
{title:Examples}

{p 4 4 2}Each example runs by a click on the blue links under it: in the Command window, or in the dialog box filled with the same options.{p_end}

{p 0 4}{cmd:Example 1:}  The Gini index split between two sources of income.{p_end}

sysuse Nigeria_2004I, clear
dsineqs source1 source2, hsize(hhsize)

{txt}      (Example 1: {stata "dasp_examples ex_dsineqs_01":Run in Command Window} || {stata "dasp_examples ex_dsineqs_db_01":Run in Dialog Box})


{p 0 4}{cmd:Example 2:}  The six sources, with a graph.{p_end}

sysuse Nigeria_2004I, clear
dsineqs source1-source6, hsize(hhsize) index(gini) dgra(4)

{txt}      (Example 2: {stata "dasp_examples ex_dsineqs_02":Run in Command Window} || {stata "dasp_examples ex_dsineqs_db_02":Run in Dialog Box})


{marker results}{...}
{title:Stored results}

{pstd}
{cmd:dsineqs} stores in {cmd:e()}:{p_end}

{synoptset 14 tabbed}{...}
{p2col 5 14 18 2: Scalars}{p_end}
{synopt:{cmd:e(total)}}the index{p_end}
{p2col 5 14 18 2: Matrices}{p_end}
{synopt:{cmd:e(sources)}}for each source, its share of the incomes and its contribution, absolute and relative{p_end}

{pstd}
{cmd:dsineqs} stores in {cmd:e()} the estimates of its tables, in their order: {cmd:e(b)} and {cmd:e(se)}, the estimates and their standard errors, and {cmd:e(table)}, with the rows b, se, t, pvalue, ll, ul, df and crit, as the {cmd:r(table)} of Stata. The names come from the tables: the row, after the column as an equation when a table has several columns of estimates. After Example 1, the first one is {cmd:Income_Share:source1}: {cmd:display _b[Income_Share:source1]} gives the estimate, {cmd:display _se[Income_Share:source1]} its standard error. Also {cmd:e(df_r)}, {cmd:e(level)}, {cmd:e(conf)}, {cmd:e(cmd)}, {cmd:e(cmdline)} and {cmd:e(title)}. The estimates of the user (a regression, for example) are put aside while {cmd:dsineqs} runs: they come back when it leaves no table of estimates.{p_end}


{marker references}{...}
{title:References}

{phang}
Araar, A. and Duclos, J.-Y. (2008). "An Algorithm for Computing the Shapley Value". Mimeo, PEP and CIRPEE, Université Laval.{p_end}


{marker authors}{...}
{title:Authors}

{pstd}
Abdelkrim Araar and Jean-Yves Duclos{p_end}

{pstd}
For a problem or a question, write to {browse "mailto:aabd@ecn.ulaval.ca":Abdelkrim Araar}.{p_end}
