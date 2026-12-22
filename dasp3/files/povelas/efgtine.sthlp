{smcl}
{* 22dec2026}{...}
{hline}
{hi:DASP 3.10: Distributive Analysis Stata Package}{right:{bf:PEP}}
help for {hi:efgtine}{right:Dialog box: {bf:{dialog efgtine}}}
{hline}

{title:Title}

{p2colset 5 16 18 2}{...}
{p2col:{bf:efgtine} {hline 2}}The effect of inequality on poverty: three approaches{p_end}
{p2colreset}{...}


{marker syntax}{...}
{title:Syntax}

{p 8 16 2}
{cmd:efgtine} {varlist}{cmd:,} {opt pl:ine(#)} [{it:options}]

{p 4 4 2}
{it:varlist} is the variable of welfare, for example the income or the expenditure per person. With {cmd:hgroup()}, give one
variable only.{p_end}

{synoptset 24 tabbed}{...}
{synopthdr}
{synoptline}
{syntab:The persons}
{synopt:{opth hs:ize(varname)}}size of the household; the results then count persons{p_end}
{synopt:{opth hg:roup(varname)}}the groups: one row for each group, then the population{p_end}

{syntab:The estimate}
{synopt:{opt al:pha(#)}}the parameter of the FGT index; default 0{p_end}
{p2coldent:* {opt pl:ine(#)}}the poverty line{p_end}
{synopt:{opt appr(name)}}{cmd:analytic}, the default, {cmd:simulated}, {cmd:numeric}, or {cmd:all}{p_end}
{synopt:{opt est(elas|smelas)}}the elasticity, the default, or the semi-elasticity{p_end}
{synopt:{opt perc(#)}}the change of the Gini index, in %, with {cmd:est(smelas)}; default 1{p_end}
{synopt:{opt dec(#)}}the number of decimals; default 6{p_end}

{syntab:The curves}
{synopt:{opt min(#)} {opt max(#)}}a range of changes of the Gini index, in %: the results are curves{p_end}
{synopt:{opt lres(0|1)}}list the points of the curves{p_end}
{synopt:{opt sres(filename)}}save the points of the curves in a Stata file{p_end}
{synopt:{opt dgra(0|1)}}draw the graph, the default, or not{p_end}
{synopt:{opt sgra(filename)}}save the graph{p_end}
{synopt:{opt egra(filename)}}export the graph as an image{p_end}
{synopt:{it:twoway_options}}any option of {help twoway_options}{p_end}
{synoptline}
{p 4 6 2}* This option is required.{p_end}
{p 4 6 2}The sampling weight comes from {help svyset}.{p_end}


{marker description}{...}
{title:Description}

{pstd}
{cmd:efgtine} is to {help efgtineq} what {help efgtgro} is to {help efgtgr}: several ways to estimate the same thing, the effect
on poverty of an increase of inequality, for a small or a large change. As in {help efgtineq}, every income moves away from the
average, in proportion to its distance: the average stays the same, and the Gini index increases by the percentage
given.{p_end}

{p2colset 8 22 24 2}{...}
{p2col:{bf:Approach}}{bf:What it does, and what it is good for}{p_end}
{p2col:{cmd:analytic}}the formula of {help efgtineq}, multiplied by the change: for a small change{p_end}
{p2col:{cmd:simulated}}changes all the incomes of the file, and estimates poverty again: for a large change{p_end}
{p2col:{cmd:numeric}}the same, with a smooth distribution in place of the incomes of the file (a kernel density){p_end}
{p2colreset}{...}

{pstd}
For a small change, {help efgtineq} gives the same estimate for the population, with its standard error. For a large change,
use {cmd:appr(simulated)} and {cmd:est(smelas)}. With a large spread, the incomes of the poorest become negative: they miss
more than the line. Keep the changes small enough.{p_end}

{pstd}
Section 5.4 of the {browse "https://aabbdd12.github.io/SDASP3N/manual/DASP_MANUAL_V310.pdf#page=88":DASP 3.10 manual} gives
the method and the examples.{p_end}


{marker options}{...}
{title:Options}

{dlgtab:The persons}

{phang}
{opth hsize(varname)} is the size of the household. For example, if the welfare is the income per person, each household then
counts as many times as it has members.{p_end}

{phang}
{opth hgroup(varname)} is a numeric variable of groups, for example 1 for the rural households and 2 for the urban ones. With
{cmd:est(elas)}, the row of a group is the elasticity of the total poverty when the Gini index of this group increases by 1%:
the change of the total poverty, in %, is the share of the group in the population times its estimate. This is not the first
table of {help efgtineq}, where the Gini index of the country increases by 1%, because of the group. With {cmd:est(smelas)},
the row of a group is the change of the poverty index of this group.{p_end}

{dlgtab:The estimate}

{phang}
{opt alpha(#)} is the parameter of the FGT index: 0 by default, the headcount.{p_end}

{phang}
{opt pline(#)} is the poverty line. It is required.{p_end}

{phang}
{opt appr(name)} is the approach: {cmd:analytic}, the default, {cmd:simulated} or {cmd:numeric}, described above; {cmd:all}
gives the three of them. With curves, {cmd:appr(all)} draws the curves of one variable for the whole population.{p_end}

{phang}
{opt est(elas|smelas)} is the estimate: {cmd:elas}, the default, the elasticity, the change of poverty in % for a change of 1% of the Gini index;
{cmd:smelas}, the semi-elasticity, the change of the poverty index for a change of {cmd:perc()}.{p_end}

{phang}
{opt perc(#)} is the change of the Gini index, in %, with {cmd:est(smelas)}: 1 by default.{p_end}

{phang}
{opt dec(#)} is the number of decimals: 6 by default.{p_end}

{dlgtab:The curves}

{phang}
{opt min(#)} and {opt max(#)} give a range of changes of the Gini index, in %: the results are then curves, drawn at 101
changes from {cmd:min()} to {cmd:max()}. Without {cmd:min()}, the curves start at 0%.{p_end}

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


{marker remarks}{...}
{title:Remarks}

{pstd}
The sampling design comes from {help svyset}: the weight, the strata and the primary sampling units. Without {cmd:svyset},
each observation has the same weight and the sample is a simple random sample.{p_end}

{pstd}
An observation with a missing value in the welfare, in {cmd:hsize()} or in {cmd:hgroup()} is left out, with a message that
gives the number of observations left out.{p_end}

{marker examples}{...}
{title:Examples}

{p 4 4 2}Each example runs by a click on the blue links under it: in the Command window, or in the dialog box filled with the same options.{p_end}

{p 0 4}{cmd:Example 1:}  The elasticity of the poverty gap to inequality: all the approaches.{p_end}

sysuse Nigeria_2004I, clear
efgtine income, hsize(hhsize) alpha(1) pline(10000) appr(all) est(elas)

{txt}      (Example 1: {stata "dasp_examples ex_efgtine_01":Run in Command Window} || {stata "dasp_examples ex_efgtine_db_01":Run in Dialog Box})


{marker results}{...}
{title:Stored results}

{pstd}
{cmd:efgtine} stores in {cmd:r()}:{p_end}

{synoptset 12 tabbed}{...}
{p2col 5 12 16 2: Matrices}{p_end}
{synopt:{cmd:r(est)}}the estimates, one row for each variable or group, one column for each approach{p_end}

{pstd}
{cmd:efgtine} stores in {cmd:e()} the estimates of its tables, in their order: {cmd:e(b)} and {cmd:e(se)}, the estimates and their standard errors, and {cmd:e(table)}, with the rows b, se, t, pvalue, ll, ul, df and crit, as the {cmd:r(table)} of Stata. The names come from the tables: the row, after the column as an equation when a table has several columns of estimates. After Example 1, the first one is {cmd:Estimate_Analytical:income}: {cmd:display _b[Estimate_Analytical:income]} gives the estimate, {cmd:display _se[Estimate_Analytical:income]} its standard error. Also {cmd:e(df_r)}, {cmd:e(level)}, {cmd:e(conf)}, {cmd:e(cmd)}, {cmd:e(cmdline)} and {cmd:e(title)}. The estimates of the user (a regression, for example) are put aside while {cmd:efgtine} runs: they come back when it leaves no table of estimates.{p_end}


{marker references}{...}
{title:References}

{phang}
Araar, A. (2012).
{browse "https://papers.ssrn.com/sol3/papers.cfm?abstract_id=2042163&download=yes":Expected Poverty Changes with Economic Growth and Redistribution}.
CIRPEE Working Paper 12-22.{p_end}

{phang}
Bourguignon, F. (2002). "The Growth Elasticity of Poverty Reduction: Explaining Heterogeneity across Countries and Time
Periods". Technical report.{p_end}

{phang}
Kakwani, N. (1993). "Poverty and Economic Growth with Application to Côte d'Ivoire". {it:Review of Income and Wealth}, 39(2),
121-139.{p_end}


{marker authors}{...}
{title:Authors}

{pstd}
Abdelkrim Araar and Jean-Yves Duclos{p_end}

{pstd}
For a problem or a question, write to {browse "mailto:aabd@ecn.ulaval.ca":Abdelkrim Araar}.{p_end}
