{smcl}
{* 22dec2026}{...}
{hline}
{hi:DASP 3.10: Distributive Analysis Stata Package}{right:{bf:PEP}}
help for {hi:dmdafs}{right:Dialog box: {bf:{dialog dmdafs}}}
{hline}

{title:Title}

{p2colset 5 15 17 2}{...}
{p2col:{bf:dmdafs} {hline 2}}The decomposition of the index of Alkire and Foster by dimensions{p_end}
{p2colreset}{...}


{marker syntax}{...}
{title:Syntax}

{p 8 15 2}
{cmd:dmdafs} {varlist}{cmd:,}  {opt pl1(#)} {opt pl2(#)} ... [{it:options}]

{p 4 4 2}
{it:varlist} is a list of variables, one for each dimension of welfare: 10 at most.{p_end}

{synoptset 26 tabbed}{...}
{synopthdr}
{synoptline}
{syntab:The persons}
{synopt:{opth hs:ize(varname)}}size of the household; the results then count persons{p_end}

{syntab:The dimensions}
{p2coldent:* {opt pl1(#)} ... {opt pl10(#)}}the poverty line of each dimension, in the order of the variables{p_end}
{synopt:{opt w1(#)} ... {opt w10(#)}}the weight of each dimension; default 1{p_end}
{synopt:{opt dcut(#)}}the cut-off: the sum of the weights of the deprivations from which a person is poor; default 0.5{p_end}

{syntab:The results}
{synopt:{opt dec(#)}}the number of decimals; default 3{p_end}
{synopt:{opt dgra(1|4)}}draw the shares: 1 for bars, 4 for rings; default: no graph{p_end}
{synopt:{opt gcol(soft|vivid|gray #)}}the colours, and their intensity from 1 to 100; default {cmd:soft}{p_end}
{synopt:{opt sgra(filename)}}save the graph{p_end}
{synopt:{opt egra(filename)}}export the graph as an image{p_end}
{synopt:{opt xfil(filename)}}save the four tables in an Excel file, one sheet for each index{p_end}
{synopt:{opt xtit1(text)} ... {opt xtit4(text)}}the titles of the four sheets{p_end}
{synopt:{opt modrep(replace|modify)}}write a new Excel file, the default, or add the sheets to the file{p_end}
{synopt:{opt xlan(fr)}}the titles in French{p_end}
{synoptline}
{p 4 6 2}* These options are required.{p_end}
{p 4 6 2}The sampling weight comes from {help svyset}.{p_end}


{marker description}{...}
{title:Description}

{pstd}
Half of the population of a country has at least two deprivations out of three. Which one counts the most: housing, education or
health? {cmd:dmdafs} divides the index of Alkire and Foster (2011) among the dimensions, with the Shapley value.{p_end}

{pstd}
Remove one dimension, and look at who is still poor. With two deprivations needed, a person deprived in housing and in health is
poor. Give this person a good house: one deprivation is left, and the person is not poor any more. The two deprivations were both
necessary, so they share the credit. The Shapley value does this for everybody. {help imdpov} and {cmd:dmdafs} give different
shares, because they answer different questions. With the highest cut-off, all the dimensions have the same share.{p_end}

{pstd}
The command gives four indices of Alkire and Foster (2011) at once, because the answer can change from one to the other:{p_end}

{phang2}{bf:H0} is the share of the poor;{p_end}
{phang2}{bf:M0} also counts the number of their deprivations;{p_end}
{phang2}{bf:M1} and {bf:M2} also count the depth of each deprivation.{p_end}

{pstd}
Section 9.7 of the {browse "https://aabbdd12.github.io/SDASP3N/manual/DASP_MANUAL_V310.pdf#page=170":DASP 3.10 manual} gives
the method and the examples. The four indices are defined with {help imdpov}, index 8.{p_end}


{marker options}{...}
{title:Options}

{dlgtab:The persons}

{phang}
{opth hsize(varname)} is the size of the household. The results then count persons, not households.{p_end}

{dlgtab:The dimensions}

{phang}
{opt pl1(#)} to {opt pl10(#)} are the poverty lines of the dimensions, in the order of the variables. They are required.{p_end}

{phang}
{opt w1(#)} to {opt w10(#)} are the weights of the dimensions: 1 by default.{p_end}

{phang}
{opt dcut(#)} is the cut-off: a person is poor when the sum of the weights of the dimensions where the person is deprived reaches
it: 0.5 by default. Write the cut-off, and try another one.{p_end}

{dlgtab:The results}

{phang}
{opt dec(#)} is the number of decimals: 3 by default.{p_end}

{phang}
{opt dgra(1|4)} draws the shares: {cmd:1}, bars; {cmd:4}, rings. By default, no graph. With a graph, the options of
{help twoway_options} are accepted, for example {cmd:title()}.{p_end}

{phang}
{opt gcol(soft|vivid|gray #)} gives the colours: {cmd:soft}, the default; {cmd:vivid}; or {cmd:gray}, for printing. A number from
1 to 100 is their intensity: {cmd:gcol(soft 60)}.{p_end}

{phang}
{opt sgra(filename)} saves the graph in the Stata format (*.gph); {opt egra(filename)} exports it (*.png, *.pdf, *.eps...).{p_end}

{phang}
{opt xfil(filename)} saves the four tables in an Excel file, one sheet for each index, with the titles {opt xtit1(text)} to
{opt xtit4(text)}; {opt xlan(fr)} writes the titles in French; {opt modrep(modify)} adds the sheets to the file, in the place of a new file.{p_end}


{marker formula}{...}
{title:How it is calculated}

{pstd}
Let P(S) be the index when only the dimensions of the list S can give a deprivation: in the other dimensions, every person is
put at the poverty line. The weights and the cut-off do not change. The contribution of a dimension j is the mean of
P(S with j) − P(S) over all the orders, with the formula of {help dfgts}. Without any dimension, the index is 0: the
contributions add up to the index.{p_end}


{marker remarks}{...}
{title:Remarks}

{pstd}
The sampling design comes from {help svyset}: the weight, the strata and the primary sampling units. Without {cmd:svyset},
each observation has the same weight and the sample is a simple random sample. The command does not give standard errors.{p_end}

{pstd}
An observation with a missing value in a dimension, in {cmd:hsize()} is left out, with a message that gives the number of
observations left out.{p_end}


{marker results}{...}
{title:Stored results}

{pstd}
{cmd:dmdafs} stores in {cmd:e()} the estimates of its tables, in their order: {cmd:e(b)} and {cmd:e(se)}, the estimates and their standard errors, and {cmd:e(table)}, with the rows b, se, t, pvalue, ll, ul, df and crit, as the {cmd:r(table)} of Stata. The names come from the tables: the row, after the column as an equation when a table has several columns of estimates. After Example 1, the first one is {cmd:Absolute_Contribution:tot98eq}: {cmd:display _b[Absolute_Contribution:tot98eq]} gives the estimate, {cmd:display _se[Absolute_Contribution:tot98eq]} its standard error. Also {cmd:e(df_r)}, {cmd:e(level)}, {cmd:e(conf)}, {cmd:e(cmd)}, {cmd:e(cmdline)} and {cmd:e(title)}. The estimates of the user (a regression, for example) are put aside while {cmd:dmdafs} runs: they come back when it leaves no table of estimates.{p_end}


{marker examples}{...}
{title:Examples}

{p 4 4 2}Each example runs by a click on the blue links under it: in the Command window, or in the dialog box filled with the same options.{p_end}

{p 0 4}{cmd:Example 1:}  The index of Alkire and Foster with two dimensions, split between the dimensions.{p_end}

sysuse targeting, clear
dmdafs tot98eq haz, dcut(0.5) pl1(1790) pl2(8)

{txt}      (Example 1: {stata "dasp_examples ex_dmdafs_01":Run in Command Window} || {stata "dasp_examples ex_dmdafs_db_01":Run in Dialog Box})


{p 0 4}{cmd:Example 2:}  Three dimensions in Cameroon, with a graph.{p_end}

sysuse imdi_data, clear
dmdafs nsc_hab nsc_etu nsc_san, hsize(size) dcut(2) pl1(1) pl2(1) pl3(1) dgra(1)

{txt}      (Example 2: {stata "dasp_examples ex_dmdafs_02":Run in Command Window} || {stata "dasp_examples ex_dmdafs_db_02":Run in Dialog Box})


{marker references}{...}
{title:References}

{phang}
Alkire, S. and Foster, J. (2011). "Counting and Multidimensional Poverty Measurement". {it:Journal of Public Economics},
95(7-8), 476-487.{p_end}

{phang}
Shorrocks, A. (2013). "Decomposition Procedures for Distributional Analysis: a Unified Framework Based on the Shapley Value".
{it:Journal of Economic Inequality}, 11(1), 99-126.{p_end}


{marker authors}{...}
{title:Authors}

{pstd}
Abdelkrim Araar{p_end}

{pstd}
For a problem or a question, write to {browse "mailto:aabd@ecn.ulaval.ca":Abdelkrim Araar}.{p_end}
