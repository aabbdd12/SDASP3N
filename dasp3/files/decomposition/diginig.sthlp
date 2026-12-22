{smcl}
{* 22dec2026}{...}
{hline}
{hi:DASP 3.10: Distributive Analysis Stata Package}{right:{bf:PEP}}
help for {hi:diginig}{right:Dialog box: {bf:{dialog diginig}}}
{hline}

{title:Title}

{p2colset 5 13 15 2}{...}
{p2col:{bf:diginig} {hline 2}}The decomposition of the Gini index by groups{p_end}
{p2colreset}{...}


{marker syntax}{...}
{title:Syntax}

{p 8 13 2}
{cmd:diginig} {varname}{cmd:,} {opth hg:roup(varname)} [{it:options}]

{p 4 4 2}
{it:varname} is the variable of welfare, for example the expenditure per person.{p_end}

{synoptset 26 tabbed}{...}
{synopthdr}
{synoptline}
{syntab:The persons}
{synopt:{opth hs:ize(varname)}}size of the household; the results then count persons{p_end}
{p2coldent:* {opth hg:roup(varname)}}the variable of the groups{p_end}

{syntab:The index}
{synopt:{opt type(nor|abs)}}the Gini index, the default, or the absolute Gini index{p_end}

{syntab:The table}
{synopt:{opt dec(#)}}the number of decimals; default 4{p_end}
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
{p 4 6 2}* These options are required.{p_end}
{p 4 6 2}The sampling weight comes from {help svyset}.{p_end}


{marker description}{...}
{title:Description}

{pstd}
The Gini index is the best known index of inequality. Can we divide it between groups, as with the entropy index? Yes, but a third
part appears. {cmd:diginig} gives the three parts: within the groups, between them, and the overlap.{p_end}

{pstd}
The Gini index ranks all the persons, from the poorest to the richest. Suppose that all the persons of one group are poorer than
all the persons of the other group. Then two parts are enough. But often the groups mix: some villagers are richer than some
townspeople. This mix is the third part, the {bf:overlap}. With many groups, the part within them is small, even when each group
is very unequal.{p_end}

{pstd}
Section 9.9 of the {browse "https://aabbdd12.github.io/SDASP3N/manual/DASP_MANUAL_V310.pdf#page=179":DASP 3.10 manual} gives
the method and the examples. {help dsineqg} divides the Gini index into two parts, with the Shapley approach: the numbers are not
the same; write which one you use.{p_end}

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
{opt type(nor|abs)}: {cmd:nor}, the default, the Gini index; {cmd:abs}, the absolute Gini index, in the unit of the
income.{p_end}

{dlgtab:The table}

{phang}
{opt dec(#)} is the number of decimals: 4 by default.{p_end}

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
Let φ_g be the share of the group g in the population, s_g its share of the total income, and I_g its Gini index. Then (Araar
2006):{p_end}

      I  =  Σ_g φ_g s_g I_g   +   Ī        +   O
            within                between      overlap

{pstd}
Here Ī is the Gini index when each person has the mean income of her group. The overlap O is what remains: it is zero when the
incomes of the groups do not mix. The weights φ_g s_g do not add up to 1.{p_end}

{marker remarks}{...}
{title:Remarks}

{pstd}
The sampling design comes from {help svyset}: the weight, the strata and the primary sampling units. Without {cmd:svyset},
each observation has the same weight and the sample is a simple random sample. The lines of the groups have standard errors; the three parts Within, Between and Overlap are given without.{p_end}

{pstd}
An observation with a missing value in the welfare, in {cmd:hsize()} or in {cmd:hgroup()} is left out, with a message that gives the number of observations
left out.{p_end}


{marker examples}{...}
{title:Examples}

{p 4 4 2}Each example runs by a click on the blue links under it: in the Command window, or in the dialog box filled with the same options.{p_end}

{p 0 4}{cmd:Example 1:}  The Gini index split between the socio-economic groups.{p_end}

sysuse bkf98I, clear
diginig exppc, hgroup(gse) hsize(size) dec(4)

{txt}      (Example 1: {stata "dasp_examples ex_diginig_01":Run in Command Window} || {stata "dasp_examples ex_diginig_db_01":Run in Dialog Box})


{p 0 4}{cmd:Example 2:}  The same between the towns and the villages, with a graph.{p_end}

sysuse bkf94I, clear
diginig exppc, hgroup(zone) hsize(size) dgra(4)

{txt}      (Example 2: {stata "dasp_examples ex_diginig_02":Run in Command Window} || {stata "dasp_examples ex_diginig_db_02":Run in Dialog Box})


{marker results}{...}
{title:Stored results}

{pstd}
{cmd:diginig} stores in {cmd:r()}:{p_end}

{synoptset 14 tabbed}{...}
{p2col 5 14 18 2: Scalars}{p_end}
{synopt:{cmd:r(total)}}the index{p_end}
{synopt:{cmd:r(within)}}the part within the groups{p_end}
{synopt:{cmd:r(between)}}the part between the groups{p_end}
{synopt:{cmd:r(overlap)}}the overlap{p_end}

{pstd}
{cmd:diginig} stores in {cmd:e()} the estimates of its tables, in their order: {cmd:e(b)} and {cmd:e(se)}, the estimates and their standard errors, and {cmd:e(table)}, with the rows b, se, t, pvalue, ll, ul, df and crit, as the {cmd:r(table)} of Stata. The names come from the tables: the row, after the column as an equation when a table has several columns of estimates. After Example 1, the first one is {cmd:Gini_index:Wage_earner_public_sector}: {cmd:display _b[Gini_index:Wage_earner_public_sector]} gives the estimate, {cmd:display _se[Gini_index:Wage_earner_public_sector]} its standard error. Also {cmd:e(df_r)}, {cmd:e(level)}, {cmd:e(conf)}, {cmd:e(cmd)}, {cmd:e(cmdline)} and {cmd:e(title)}. The estimates of the user (a regression, for example) are put aside while {cmd:diginig} runs: they come back when it leaves no table of estimates.{p_end}


{marker references}{...}
{title:References}

{phang}
Araar, A. (2006). "On the Decomposition of the Gini Coefficient: an Exact Approach, with an Illustration Using Cameroonian
Data". Cahier de recherche 06-02, CIRPEE, Université Laval.{p_end}


{marker authors}{...}
{title:Authors}

{pstd}
Abdelkrim Araar and Jean-Yves Duclos{p_end}

{pstd}
For a problem or a question, write to {browse "mailto:aabd@ecn.ulaval.ca":Abdelkrim Araar}.{p_end}
