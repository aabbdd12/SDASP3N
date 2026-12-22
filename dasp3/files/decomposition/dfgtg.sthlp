{smcl}
{* 22dec2026}{...}
{hline}
{hi:DASP 3.10: Distributive Analysis Stata Package}{right:{bf:PEP}}
help for {hi:dfgtg}{right:Dialog box: {bf:{dialog dfgtg}}}
{hline}

{title:Title}

{p2colset 5 14 16 2}{...}
{p2col:{bf:dfgtg} {hline 2}}The decomposition of the FGT index by groups{p_end}
{p2colreset}{...}


{marker syntax}{...}
{title:Syntax}

{p 8 14 2}
{cmd:dfgtg} {varname}{cmd:,} {opth hg:roup(varname)} {opt pl:ine(#|varname)} [{it:options}]

{p 4 4 2}
{it:varname} is the variable of welfare, for example the expenditure per person.{p_end}

{synoptset 26 tabbed}{...}
{synopthdr}
{synoptline}
{syntab:The persons}
{synopt:{opth hs:ize(varname)}}size of the household; the results then count persons{p_end}
{p2coldent:* {opth hg:roup(varname)}}the variable of the groups{p_end}

{syntab:The index}
{synopt:{opt al:pha(#)}}the parameter of the FGT index; default 0{p_end}
{p2coldent:* {opt pl:ine(#|varname)}}the poverty line: a number, or a variable{p_end}
{synopt:{opt type(nor|not)}}the gap divided by the line, the default, or not{p_end}

{syntab:The table}
{synopt:{opt dec(#)}}the number of decimals; default 3{p_end}
{synopt:{opt dste(0|1)}}the standard errors, the default, or not{p_end}
{synopt:{opt xfil(filename)}}save the table in an Excel file{p_end}
{synopt:{opt xshe(name)}}the sheet of the Excel file{p_end}
{synopt:{opt xtit(text)}}the title of the table in Excel{p_end}
{synopt:{opt xlan(fr)}}the titles in French{p_end}
{synopt:{opt modrep(replace|modify)}}write a new Excel file, the default, or add the sheet to the file{p_end}

{syntab:The graph}
{synopt:{opt dgra(1|2|3|4|5)}}a histogram, squares, a pie, a ring, or rectangles; default: no graph{p_end}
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
{cmd:dfgtg} divides an FGT index between the groups of a population, with the standard errors of the elements of the
decomposition. Use it to know in which group poverty is the highest, and in which group most of the poverty is. The answers can be
different.{p_end}

{pstd}
The contribution of a group is the product of two numbers: its poverty, and its share of the population. A very poor group can
contribute little because it is small. A group with average poverty can contribute most of it because it is large. The
contributions add up to the index: with a share of 80% of poverty, a group gives 80% of the gain of a programme that reduces all
the gaps by the same percentage.{p_end}

{pstd}
Section 9.2 of the {browse "https://aabbdd12.github.io/SDASP3N/manual/DASP_MANUAL_V310.pdf#page=146":DASP 3.10 manual} gives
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
{opt alpha(#)} is the parameter of the FGT index: 0, 1, 2 or another positive number; 0 by default.{p_end}

{phang}
{opt pline(#|varname)} is the poverty line: a number, or a variable if the line is not the same for all. It is required.{p_end}

{phang}
{opt type(nor|not)}: with {cmd:nor}, the default, the gap is divided by the line; with {cmd:not}, it is not, and the result is in
the unit of the income.{p_end}

{dlgtab:The table}

{phang}
{opt dec(#)} is the number of decimals: 3 by default.{p_end}

{phang}
{opt dste(0|1)}: with {cmd:dste(0)}, the standard errors are not displayed.{p_end}

{phang}
{opt xfil(filename)} saves the table in an Excel file, in the sheet {opt xshe(name)}, with the title {opt xtit(text)};
{opt xlan(fr)} writes the titles in French; {opt modrep(modify)} adds the sheet to the file, in the place of a new file.{p_end}

{dlgtab:The graph}

{phang}
{opt dgra(1|2|3|4|5)} draws the decomposition: {cmd:1}, a histogram; {cmd:2}, squares, whose area is the share; {cmd:3}, a pie;
{cmd:4}, a ring; {cmd:5}, one rectangle for each group: its width is the share of the population, its height the index, and its
area the contribution. By default, no graph.{p_end}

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
An FGT index is a mean. The mean of a population is the mean of its groups, each one with its share φ_g of the population:{p_end}

      P(z; α) = Σ_g φ_g P_g(z; α)

{pstd}
The absolute contribution of the group g is φ_g P_g(z; α). Its relative contribution is this number divided by P(z; α): the
relative contributions add up to 1. Only a mean can be divided in this way: the EDE gap and the index of Sen, Shorrocks and Thon
are not means over the persons, and {cmd:dfgtg} uses the FGT index only. For the other indices, {help ipov} with {cmd:hgroup()}
gives the index of each group, without the contributions.{p_end}


{marker remarks}{...}
{title:Remarks}

{pstd}
The sampling design comes from {help svyset}: the weight, the strata and the primary sampling units. Without {cmd:svyset},
each observation has the same weight and the sample is a simple random sample. Each number of the table is a ratio of two
totals, and its standard error takes the design into account; the share of a group in the population is also an estimate, with
its own error.{p_end}

{pstd}
An observation with a missing value in the welfare, in {cmd:hsize()}, in {cmd:hgroup()} or in the line is left out, with a
message that gives the number of observations left out.{p_end}


{marker examples}{...}
{title:Examples}

{p 4 4 2}Each example runs by a click on the blue links under it: in the Command window, or in the dialog box filled with the same options.{p_end}

{p 0 4}{cmd:Example 1:}  The headcount split between the socio-economic groups.{p_end}

sysuse bkf98I, clear
dfgtg exppc, hgroup(gse) hsize(size) alpha(0) pline(pline)

{txt}      (Example 1: {stata "dasp_examples ex_dfgtg_01":Run in Command Window} || {stata "dasp_examples ex_dfgtg_db_01":Run in Dialog Box})


{p 0 4}{cmd:Example 2:}  The poverty gap, at the line of 41,099 francs, with a graph.{p_end}

sysuse bkf94I, clear
dfgtg exppc, hgroup(gse) hsize(size) alpha(1) pline(41099) dgra(5)

{txt}      (Example 2: {stata "dasp_examples ex_dfgtg_02":Run in Command Window} || {stata "dasp_examples ex_dfgtg_db_02":Run in Dialog Box})


{marker results}{...}
{title:Stored results}

{pstd}
{cmd:dfgtg} stores in {cmd:r()}, with the code of the group at the end of the name, for example for the group 6:{p_end}

{synoptset 14 tabbed}{...}
{p2col 5 14 18 2: Scalars}{p_end}
{synopt:{cmd:r(fgt_6)}}the FGT index of the group{p_end}
{synopt:{cmd:r(prop_6)}}its share of the population{p_end}
{synopt:{cmd:r(acont_6)}}its absolute contribution{p_end}
{synopt:{cmd:r(rcont_6)}}its relative contribution{p_end}

{pstd}
{cmd:dfgtg} stores in {cmd:e()} the estimates of its tables, in their order: {cmd:e(b)} and {cmd:e(se)}, the estimates and their standard errors, and {cmd:e(table)}, with the rows b, se, t, pvalue, ll, ul, df and crit, as the {cmd:r(table)} of Stata. The names come from the tables: the row, after the column as an equation when a table has several columns of estimates. After Example 1, the first one is {cmd:FGT_index:Wage_earner_public_sector}: {cmd:display _b[FGT_index:Wage_earner_public_sector]} gives the estimate, {cmd:display _se[FGT_index:Wage_earner_public_sector]} its standard error. Also {cmd:e(df_r)}, {cmd:e(level)}, {cmd:e(conf)}, {cmd:e(cmd)}, {cmd:e(cmdline)} and {cmd:e(title)}. The estimates of the user (a regression, for example) are put aside while {cmd:dfgtg} runs: they come back when it leaves no table of estimates.{p_end}


{marker authors}{...}
{title:Authors}

{pstd}
Abdelkrim Araar and Jean-Yves Duclos{p_end}

{pstd}
For a problem or a question, write to {browse "mailto:aabd@ecn.ulaval.ca":Abdelkrim Araar}.{p_end}
