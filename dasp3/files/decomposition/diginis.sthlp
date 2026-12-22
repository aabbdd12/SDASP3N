{smcl}
{* 22dec2026}{...}
{hline}
{hi:DASP 3.10: Distributive Analysis Stata Package}{right:{bf:PEP}}
help for {hi:diginis}{right:Dialog box: {bf:{dialog diginis}}}
{hline}

{title:Title}

{p2colset 5 13 15 2}{...}
{p2col:{bf:diginis} {hline 2}}The decomposition of the Gini index by sources of income{p_end}
{p2colreset}{...}


{marker syntax}{...}
{title:Syntax}

{p 8 13 2}
{cmd:diginis} {varlist} [{cmd:,} {it:options}]

{p 4 4 2}
{it:varlist} is the list of the sources of income, per person, in the same unit: their sum is the total income.{p_end}

{synoptset 26 tabbed}{...}
{synopthdr}
{synoptline}
{syntab:The persons}
{synopt:{opth hs:ize(varname)}}size of the household; the results then count persons{p_end}

{syntab:The method}
{synopt:{opt appr(rao|lay|ara|sha)}}Rao, the default, Lerman and Yitzhaki, Araar, or Shapley{p_end}
{synopt:{opt sappr(mean|zero)}}with {cmd:appr(sha)}, what replaces a source that is taken away; default {cmd:mean}{p_end}
{synopt:{opt type(nor|abs)}}the Gini index, the default, or the absolute Gini index{p_end}
{synopt:{opt ethic(balanced)}}the same rank for the persons with the same total income{p_end}

{syntab:The table}
{synopt:{opt dec(#)}}the number of decimals; default 6{p_end}
{synopt:{opt dste(0|1)}}the standard errors, the default, or not{p_end}
{synopt:{opt xfil(filename)}}save the table in an Excel file{p_end}
{synopt:{opt xshe(name)}}the sheet of the Excel file{p_end}
{synopt:{opt xtit(text)}}the title of the table in Excel{p_end}
{synopt:{opt xlan(fr)}}the titles in French{p_end}
{synopt:{opt modrep(replace|modify)}}write a new Excel file, the default, or add the sheet to the file{p_end}

{syntab:The graph}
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
Which source of income makes a country unequal: the wages, the businesses, the harvest? {cmd:diginis} divides the Gini index
between the sources. Two things count. The first one is the size of the source: its share in the total income. The second one is
who receives it: a source that goes to the rich increases inequality, and a source that goes to all the persons in the same way
adds nothing to the gaps. The contribution of a source is the product of the two.{p_end}

{pstd}
The second number is the {bf:concentration index} of the source: the persons are ranked by their total income, and not by the
source. It is near 1 when only the rich receive the source, 0 when all the persons receive the same amount, and negative when
the poor receive more. A source with a contribution smaller than its share of the incomes reduces inequality when it grows.{p_end}

{pstd}
Section 9.11 of the {browse "https://aabbdd12.github.io/SDASP3N/manual/DASP_MANUAL_V310.pdf#page=187":DASP 3.10 manual} gives
the method and the examples. {help dsineqs} divides four indices with the Shapley approach: the numbers are not the same as
those of {cmd:diginis}; write which one you use.{p_end}

{marker options}{...}
{title:Options}

{dlgtab:The persons}

{phang}
{opth hsize(varname)} is the size of the household. The results then count persons, not households.{p_end}

{dlgtab:The method}

{phang}
{opt appr(rao|lay|ara|sha)} is the approach: {cmd:rao}, the default, Rao (1969); {cmd:lay}, Lerman and Yitzhaki (1985);
{cmd:ara}, Araar (2006); {cmd:sha}, the Shapley value. A transfer of the same amount to all has a contribution of 0 with the
approach of Rao: use {cmd:appr(ara)} to see its effect.{p_end}

{phang}
{opt sappr(mean|zero)}: with {cmd:appr(sha)}, a source that is taken away is replaced by its mean, the default, or by zero.{p_end}

{phang}
{opt type(nor|abs)}: {cmd:nor}, the default, the Gini index; {cmd:abs}, the absolute Gini index.{p_end}

{phang}
{opt ethic(balanced)}: the persons with the same total income, which ranks them, receive the same rank: the share of the
population with a lower income, plus half of the share with this income. They share their ethical weights, and the result does
not depend on the order of the data. By default, they keep the order of the data.{p_end}

{dlgtab:The table}

{phang}
{opt dec(#)} is the number of decimals: 6 by default.{p_end}

{phang}
{opt dste(0|1)}: with {cmd:dste(0)}, the standard errors are not displayed.{p_end}

{phang}
{opt xfil(filename)} saves the table in an Excel file, in the sheet {opt xshe(name)}, with the title {opt xtit(text)};
{opt xlan(fr)} writes the titles in French; {opt modrep(modify)} adds the sheet to the file, in the place of a new file.{p_end}

{dlgtab:The graph}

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
Let sⱼ be the share of the source j in the total income, Iⱼ its Gini index, and Cⱼ its concentration index when the persons are
ranked by their total income. Rao (1969) shows that the first equality holds, and Lerman and Yitzhaki (1985) the second one:{p_end}

      I = Σⱼ sⱼ Cⱼ          Cⱼ = Rⱼ Iⱼ

{pstd}
Here Rⱼ is the Gini correlation between the source and the total income: 1 when the two give the same ranks to the persons, and 0
when there is no link. When the source j rises by 1%, the index changes by sⱼ Cⱼ / I − sⱼ percent. With {cmd:appr(sha)}, the
contribution is the mean of what the source adds in all the orders, as in {help dsineqs}.{p_end}

{marker remarks}{...}
{title:Remarks}

{pstd}
The sampling design comes from {help svyset}: the weight, the strata and the primary sampling units. Without {cmd:svyset},
each observation has the same weight and the sample is a simple random sample. The approach of Rao gives the standard errors of all the numbers.{p_end}

{pstd}
An observation with a missing value in a source or in {cmd:hsize()} is left out, with a message that gives the number of observations
left out.{p_end}


{marker results}{...}
{title:Stored results}

{pstd}
{cmd:diginis} stores in {cmd:e()} the estimates of its tables, in their order: {cmd:e(b)} and {cmd:e(se)}, the estimates and their standard errors, and {cmd:e(table)}, with the rows b, se, t, pvalue, ll, ul, df and crit, as the {cmd:r(table)} of Stata. The names come from the tables: the row, after the column as an equation when a table has several columns of estimates. After Example 1, the first one is {cmd:Income_Share:source1}: {cmd:display _b[Income_Share:source1]} gives the estimate, {cmd:display _se[Income_Share:source1]} its standard error. Also {cmd:e(df_r)}, {cmd:e(level)}, {cmd:e(conf)}, {cmd:e(cmd)}, {cmd:e(cmdline)} and {cmd:e(title)}. The estimates of the user (a regression, for example) are put aside while {cmd:diginis} runs: they come back when it leaves no table of estimates.{p_end}


{marker examples}{...}
{title:Examples}

{p 4 4 2}Each example runs by a click on the blue links under it: in the Command window, or in the dialog box filled with the same options.{p_end}

{p 0 4}{cmd:Example 1:}  The Gini index split between three sources of income.{p_end}

sysuse Nigeria_2004I, clear
diginis source1 source2 source3, hsize(hhsize)

{txt}      (Example 1: {stata "dasp_examples ex_diginis_01":Run in Command Window} || {stata "dasp_examples ex_diginis_db_01":Run in Dialog Box})


{p 0 4}{cmd:Example 2:}  The same by the Shapley approach.{p_end}

sysuse Nigeria_2004I, clear
diginis source1 source2 source3, hsize(hhsize) appr(sha)

{txt}      (Example 2: {stata "dasp_examples ex_diginis_02":Run in Command Window} || {stata "dasp_examples ex_diginis_db_02":Run in Dialog Box})


{p 0 4}{cmd:Example 3:}  The six sources, with a graph.{p_end}

sysuse Nigeria_2004I, clear
diginis source1-source6, hsize(hhsize) dgra(1)

{txt}      (Example 3: {stata "dasp_examples ex_diginis_03":Run in Command Window} || {stata "dasp_examples ex_diginis_db_03":Run in Dialog Box})


{marker references}{...}
{title:References}

{phang}
Araar, A. (2006). "On the Decomposition of the Gini Coefficient: an Exact Approach, with an Illustration Using Cameroonian
Data". Cahier de recherche 06-02, CIRPEE, Université Laval.{p_end}

{phang}
Lerman, R. I. and Yitzhaki, S. (1985). "Income Inequality Effects by Income Source: A New Approach and Applications to the
United States". {it:Review of Economics and Statistics}, 67, 151-156.{p_end}

{phang}
Rao, V. M. (1969). "Two Decompositions of Concentration Ratio". {it:Journal of the Royal Statistical Society}, Series A, 132,
418-425.{p_end}


{marker authors}{...}
{title:Authors}

{pstd}
Abdelkrim Araar and Jean-Yves Duclos{p_end}

{pstd}
For a problem or a question, write to {browse "mailto:aabd@ecn.ulaval.ca":Abdelkrim Araar}.{p_end}
