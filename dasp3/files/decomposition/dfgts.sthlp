{smcl}
{* 22dec2026}{...}
{hline}
{hi:DASP 3.10: Distributive Analysis Stata Package}{right:{bf:PEP}}
help for {hi:dfgts}{right:Dialog box: {bf:{dialog dfgts}}}
{hline}

{title:Title}

{p2colset 5 14 16 2}{...}
{p2col:{bf:dfgts} {hline 2}}The decomposition of the FGT index by sources of income{p_end}
{p2colreset}{...}


{marker syntax}{...}
{title:Syntax}

{p 8 14 2}
{cmd:dfgts} {varlist}{cmd:,} {opt pl:ine(#|varname)} [{it:options}]

{p 4 4 2}
{it:varlist} is the list of the sources of income, per person, in the same unit: their sum is the living standard. Do not forget
a source.{p_end}

{synoptset 26 tabbed}{...}
{synopthdr}
{synoptline}
{syntab:The persons}
{synopt:{opth hs:ize(varname)}}size of the household; the results then count persons{p_end}

{syntab:The index}
{synopt:{opt al:pha(#)}}the parameter of the FGT index; default 0{p_end}
{p2coldent:* {opt pl:ine(#|varname)}}the poverty line: a number, or a variable{p_end}

{syntab:The table}
{synopt:{opt dec(#)}}the number of decimals; default 6{p_end}
{synopt:{opt dste(0|1)}}the standard errors, the default, or not{p_end}
{synopt:{opt xfil(filename)}}save the table in an Excel file{p_end}
{synopt:{opt xshe(name)}}the sheet of the Excel file{p_end}
{synopt:{opt xtit(text)}}the title of the table in Excel{p_end}
{synopt:{opt xlan(fr)}}the titles in French{p_end}
{synopt:{opt modrep(replace|modify)}}write a new Excel file, the default, or add the sheet to the file{p_end}

{syntab:The graph}
{synopt:{opt dgra(1|2|3|4|5)}}a histogram, squares, a pie, a ring, or a waterfall; default: no graph{p_end}
{synopt:{opt gval(legend|graph)}}where the shares are written{p_end}
{synopt:{opt gcol(soft|vivid|gray #)}}the colours, and their intensity from 1 to 100; default {cmd:soft}{p_end}
{synopt:{opt sgra(filename)}}save the graph{p_end}
{synopt:{opt egra(filename)}}export the graph as an image{p_end}
{synoptline}
{p 4 6 2}* This option is required.{p_end}
{p 4 6 2}The sampling weight comes from {help svyset}.{p_end}


{marker description}{...}
{title:Description}

{pstd}
{cmd:dfgts} says how much each source of income reduces poverty: the wages, the harvest, the transfers from the family, with the
standard errors of the elements of the decomposition. It starts from a simple question: what would poverty be without any
income? Without any source of income, everybody is poor: the FGT index is 1. With all the sources, it is P, the index that
{help ipov} gives. So the sources together reduce poverty by 1 − P, and the command divides this fall between them.{p_end}

{pstd}
The share of a source depends on the order in which the sources are added. The command takes the mean of its effect over all the
orders: the Shapley value. The absolute contributions add up to P − 1; the relative ones add up to 1. A source counts more than
its share of the incomes when it goes to the poor.{p_end}

{pstd}
Section 9.3 of the {browse "https://aabbdd12.github.io/SDASP3N/manual/DASP_MANUAL_V310.pdf#page=150":DASP 3.10 manual} gives
the method and the examples.{p_end}


{marker options}{...}
{title:Options}

{dlgtab:The persons}

{phang}
{opth hsize(varname)} is the size of the household. The results then count persons, not households.{p_end}

{dlgtab:The index}

{phang}
{opt alpha(#)} is the parameter of the FGT index: 0, 1, 2 or another positive number; 0 by default.{p_end}

{phang}
{opt pline(#|varname)} is the poverty line: a number, or a variable if the line is not the same for all. It is required.{p_end}

{dlgtab:The table}

{phang}
{opt dec(#)} is the number of decimals: 6 by default.{p_end}

{phang}
{opt dste(0|1)}: with {cmd:dste(0)}, the standard errors are not displayed, and the contributions are given by level.{p_end}

{phang}
{opt xfil(filename)} saves the table in an Excel file, in the sheet {opt xshe(name)}, with the title {opt xtit(text)};
{opt xlan(fr)} writes the titles in French; {opt modrep(modify)} adds the sheet to the file, in the place of a new file.{p_end}

{dlgtab:The graph}

{phang}
{opt dgra(1|2|3|4|5)} draws the decomposition: {cmd:1}, a histogram; {cmd:2}, squares, whose area is the share; {cmd:3}, a pie;
{cmd:4}, a ring; {cmd:5}, a waterfall: one bar for each source, from 100% (no income) to the index. By default, no graph.{p_end}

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
Let yᵢⱼ be the income of the person i from the source j, and J the number of sources. For a group S of sources, P(S) is the FGT
index when the persons have only these sources. The contribution of the source j is the mean of its effect over all the orders:
for each group S of sources without j, with s sources,{p_end}

      weight = s! (J − s − 1)! / J!        effect = P(S with j) − P(S)

{pstd}
and the contribution is the sum of the weights times the effects. With six sources, the command calculates the index for the
2^6 = 64 groups; one more source doubles the time.{p_end}

{pstd}
The table adds and takes away incomes as if nothing else changed. In life, a person who loses a wage looks for another income,
or receives help. Read a contribution as a description of where the incomes of the poor come from, not as a forecast.{p_end}


{marker remarks}{...}
{title:Remarks}

{pstd}
The sampling design comes from {help svyset}: the weight, the strata and the primary sampling units. Without {cmd:svyset},
each observation has the same weight and the sample is a simple random sample. The contribution of a source is the mean of
what it gives to each person: its standard error is the one of this mean, with the design.{p_end}

{pstd}
An observation with a missing value in a source, in {cmd:hsize()} or in the line is left out, with a message that gives the
number of observations left out.{p_end}


{marker results}{...}
{title:Stored results}

{pstd}
{cmd:dfgts} stores in {cmd:e()} the estimates of its tables, in their order: {cmd:e(b)} and {cmd:e(se)}, the estimates and their standard errors, and {cmd:e(table)}, with the rows b, se, t, pvalue, ll, ul, df and crit, as the {cmd:r(table)} of Stata. The names come from the tables: the row, after the column as an equation when a table has several columns of estimates. After Example 1, the first one is {cmd:Income_Share:source1}: {cmd:display _b[Income_Share:source1]} gives the estimate, {cmd:display _se[Income_Share:source1]} its standard error. Also {cmd:e(df_r)}, {cmd:e(level)}, {cmd:e(conf)}, {cmd:e(cmd)}, {cmd:e(cmdline)} and {cmd:e(title)}. The estimates of the user (a regression, for example) are put aside while {cmd:dfgts} runs: they come back when it leaves no table of estimates.{p_end}


{marker examples}{...}
{title:Examples}

{p 4 4 2}Each example runs by a click on the blue links under it: in the Command window, or in the dialog box filled with the same options.{p_end}

{p 0 4}{cmd:Example 1:}  The headcount split between the six sources of income (Shapley).{p_end}

sysuse Nigeria_2004I, clear
dfgts source1-source6, hsize(hhsize) alpha(0) pline(10000)

{txt}      (Example 1: {stata "dasp_examples ex_dfgts_01":Run in Command Window} || {stata "dasp_examples ex_dfgts_db_01":Run in Dialog Box})


{p 0 4}{cmd:Example 2:}  The same at a higher line, with a graph.{p_end}

sysuse Nigeria_2004I, clear
dfgts source1-source6, hsize(hhsize) alpha(0) pline(15000) dgra(5)

{txt}      (Example 2: {stata "dasp_examples ex_dfgts_02":Run in Command Window} || {stata "dasp_examples ex_dfgts_db_02":Run in Dialog Box})


{marker references}{...}
{title:References}

{phang}
Shorrocks, A. (2013). "Decomposition Procedures for Distributional Analysis: a Unified Framework Based on the Shapley Value".
{it:Journal of Economic Inequality}, 11(1), 99-126.{p_end}


{marker authors}{...}
{title:Authors}

{pstd}
Abdelkrim Araar and Jean-Yves Duclos{p_end}

{pstd}
For a problem or a question, write to {browse "mailto:aabd@ecn.ulaval.ca":Abdelkrim Araar}.{p_end}
