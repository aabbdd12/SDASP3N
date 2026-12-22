{smcl}
{* 22dec2026}{...}
{hline}
{hi:DASP 3.10: Distributive Analysis Stata Package}{right:{bf:PEP}}
help for {hi:dfgtgr}{right:Dialog box: {bf:{dialog dfgtgr}}}
{hline}

{title:Title}

{p2colset 5 15 17 2}{...}
{p2col:{bf:dfgtgr} {hline 2}}The change of the FGT index: growth and redistribution{p_end}
{p2colreset}{...}


{marker syntax}{...}
{title:Syntax}

{p 8 15 2}
{cmd:dfgtgr} {it:var1} {it:var2}{cmd:,} {opt pl:ine(#)} [{it:options}]

{p 4 4 2}
{it:var1} is the living standard of the first year, {it:var2} that of the second one. Use incomes at the same prices.{p_end}

{synoptset 24 tabbed}{...}
{synopthdr}
{synoptline}
{syntab:The two distributions}
{synopt:{opt file1(name)}}the first distribution: a Stata file or an open frame; default: the data in memory{p_end}
{synopt:{opt file2(name)}}the second distribution, in the same way{p_end}
{synopt:{opt hs:ize1(varname)}}the size of the household, in the first distribution{p_end}
{synopt:{opt hs:ize2(varname)}}the size of the household, in the second distribution{p_end}
{synopt:{opt cond1(exp)}}only the households of the first distribution for which the condition is true{p_end}
{synopt:{opt cond2(exp)}}the same for the second distribution{p_end}

{syntab:The index}
{synopt:{opt al:pha(#)}}the parameter of the FGT index; default 0{p_end}
{p2coldent:* {opt pl:ine(#)}}the poverty line, the same for the two years{p_end}

{syntab:The confidence interval and the table}
{synopt:{opt level(#)}}the confidence level, in %; default 95{p_end}
{synopt:{opt conf(ts|lb|ub)}}two-sided, the default, lower bound only, upper bound only{p_end}
{synopt:{opt dec(#)}}the number of decimals; default 6{p_end}

{syntab:The graph}
{synopt:{opt dgra(1)}}draw the decomposition; default: no graph{p_end}
{synopt:{opt gcol(soft|vivid|gray #)}}the colours, and their intensity from 1 to 100; default {cmd:soft}{p_end}
{synopt:{opt sgra(filename)}}save the graph{p_end}
{synopt:{opt egra(filename)}}export the graph as an image{p_end}
{synoptline}
{p 4 6 2}* This option is required.{p_end}
{p 4 6 2}The sampling weight of each distribution comes from {help svyset}.{p_end}


{marker description}{...}
{title:Description}

{pstd}
Poverty changes between two years for two reasons. The average income changes: this is {it:growth}. The distribution of the
incomes around their average also changes: this is {it:redistribution}. {cmd:dfgtgr} separates the two effects, with the approach
of Datt and Ravallion (1992) and with the Shapley value. It changes one thing at a time:{p_end}

{phang2}
{bf:Growth.} Multiply all the incomes of the first year by the same number, to reach the average of the second year. The
inequality stays the same. How does poverty change?{p_end}

{phang2}
{bf:Redistribution.} Keep the average of the first year, with the distribution of the second one. How does poverty change?{p_end}

{pstd}
A change close to zero can hide two large effects in opposite directions.{p_end}

{pstd}
Section 9.4 of the {browse "https://aabbdd12.github.io/SDASP3N/manual/DASP_MANUAL_V310.pdf#page=156":DASP 3.10 manual} gives
the method and the examples. {help dfgtg2d} divides the change between the groups of the population.{p_end}


{marker options}{...}
{title:Options}

{dlgtab:The two distributions}

{phang}
{opt file1(name)} gives the data of the first distribution: a Stata file, or the name of an open frame (Stata 16 or higher).
By default, the data in memory, as they are, with the changes that are not saved.{p_end}

{phang}
{opt file2(name)} gives the data of the second distribution, in the same way.{p_end}

{phang}
{opt hsize1(varname)} and {opt hsize2(varname)} are the sizes of the households in each distribution: the indices are then
those of the persons.{p_end}

{phang}
{opt cond1(exp)} and {opt cond2(exp)} keep only the households for which the condition is true, for example
{cmd:cond1(zone==3)}. See {help operator}.{p_end}

{dlgtab:The index}

{phang}
{opt alpha(#)} is the parameter of the FGT index: 0 by default, the headcount.{p_end}

{phang}
{opt pline(#)} is the poverty line, the same for the two years. It is required.{p_end}

{dlgtab:The confidence interval and the table}

{phang}
{opt level(#)} is the confidence level, in %: 95 by default.{p_end}

{phang}
{opt conf(ts|lb|ub)} is the type of the confidence interval: {cmd:ts}, two-sided, the default; {cmd:lb}, a lower bound;
{cmd:ub}, an upper bound.{p_end}

{phang}
{opt dec(#)} is the number of decimals: 6 by default.{p_end}

{dlgtab:The graph}

{phang}
{opt dgra(1)} draws the decomposition: growth and redistribution, with the Shapley approach, and their sum, the change of the
index. By default, no graph.{p_end}

{phang}
{opt gcol(soft|vivid|gray #)} gives the colours: {cmd:soft}, the default; {cmd:vivid}; or {cmd:gray}, for printing. A number from
1 to 100 is their intensity: {cmd:gcol(soft 60)}.{p_end}

{phang}
{opt sgra(filename)} saves the graph in the Stata format (*.gph); {opt egra(filename)} exports it (*.png, *.pdf, *.eps...).{p_end}

{phang}
With a graph, the options of {help twoway_options} are accepted, for example {cmd:title()}. To draw other results in the same
way, see {help decgraph}.{p_end}


{marker formula}{...}
{title:How it is calculated}

{pstd}
Let P(μ₁, L₁) be the FGT index of the first year, with its mean μ₁ and its distribution L₁. To obtain P(μ₂, L₁), multiply all the
incomes of the first year by μ₂/μ₁. With the first year as the reference:{p_end}

      P(μ₂, L₂) − P(μ₁, L₁)  =  [ P(μ₂, L₁) − P(μ₁, L₁) ]   growth
                             +  [ P(μ₁, L₂) − P(μ₁, L₁) ]   redistribution
                             +  residue

{pstd}
With the second year as the reference, growth is P(μ₂, L₂) − P(μ₁, L₂), and redistribution P(μ₂, L₂) − P(μ₂, L₁). The Shapley
approach takes the mean of the two, and leaves no residue.{p_end}


{marker remarks}{...}
{title:Remarks}

{pstd}
The sampling design of each distribution comes from {help svyset}, in its own data. Without {cmd:svyset}, each observation has
the same weight and the sample is a simple random sample. Growth depends on the two means, which are estimates: the standard
error takes it into account, with the design of each survey. For the headcount, it needs the density of the incomes at the
line.{p_end}

{pstd}
An observation with a missing value in a variable of the command is left out, with a message that gives the number of
observations left out.{p_end}


{marker results}{...}
{title:Stored results}

{pstd}
{cmd:dfgtgr} stores in {cmd:e()} the estimates of its tables, in their order: {cmd:e(b)} and {cmd:e(se)}, the estimates and their standard errors, and {cmd:e(table)}, with the rows b, se, t, pvalue, ll, ul, df and crit, as the {cmd:r(table)} of Stata. The names come from the tables: the row, after the column as an equation when a table has several columns of estimates. After Example 1, the first one is {cmd:Distribution_1}: {cmd:display _b[Distribution_1]} gives the estimate, {cmd:display _se[Distribution_1]} its standard error. Also {cmd:e(df_r)}, {cmd:e(level)}, {cmd:e(conf)}, {cmd:e(cmd)}, {cmd:e(cmdline)} and {cmd:e(title)}. The estimates of the user (a regression, for example) are put aside while {cmd:dfgtgr} runs: they come back when it leaves no table of estimates.{p_end}


{marker examples}{...}
{title:Examples}

{p 4 4 2}Each example runs by a click on the blue links under it: in the Command window, or in the dialog box filled with the same options.{p_end}

{p 0 4}{cmd:Example 1:}  The change of the poverty gap between 1994 and 1998: the growth and the redistribution.{p_end}

sysuse bkf94I, clear
save   data94, replace
sysuse bkf98I, clear
save   data98, replace
dfgtgr exppc exppc, pline(80000) file1(data94) hsize1(size) file2(data98) hsize2(size) alpha(1)

{txt}      (Example 1: {stata "dasp_examples ex_dfgtgr_01":Run in Command Window} || {stata "dasp_examples ex_dfgtgr_db_01":Run in Dialog Box})


{p 0 4}{cmd:Example 2:}  The change of the headcount, at the line of 41,099 francs, with a graph.{p_end}

sysuse bkf94I, clear
save   data94, replace
sysuse bkf98I, clear
save   data98, replace
dfgtgr exppc exppcz, pline(41099) file1(data94) hsize1(size) file2(data98) hsize2(size) dgra(1)

{txt}      (Example 2: {stata "dasp_examples ex_dfgtgr_02":Run in Command Window} || {stata "dasp_examples ex_dfgtgr_db_02":Run in Dialog Box})


{marker references}{...}
{title:References}

{phang}
Datt, G. and Ravallion, M. (1992). "Growth and Redistribution Components of Changes in Poverty Measures: a Decomposition with
Applications to Brazil and India in the 1980s". {it:Journal of Development Economics}, 38(2), 275-295.{p_end}


{marker authors}{...}
{title:Authors}

{pstd}
Abdelkrim Araar and Jean-Yves Duclos{p_end}

{pstd}
For a problem or a question, write to {browse "mailto:aabd@ecn.ulaval.ca":Abdelkrim Araar}.{p_end}
