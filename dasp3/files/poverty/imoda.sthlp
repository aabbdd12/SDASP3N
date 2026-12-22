{smcl}
{* 22dec2026}{...}
{hline}
{hi:DASP 3.10: Distributive Analysis Stata Package}{right:{bf:PEP}}
help for {hi:imoda}{right:Dialog box: {bf:{dialog imoda}}}
{hline}

{title:Title}

{p2colset 5 14 16 2}{...}
{p2col:{bf:imoda} {hline 2}}Multiple Overlapping Deprivation Analysis (MODA), with three dimensions{p_end}
{p2colreset}{...}


{marker syntax}{...}
{title:Syntax}

{p 8 14 2}
{cmd:imoda} {it:var1} {it:var2} {it:var3}{cmd:,} {opt pl1(#)} {opt pl2(#)} {opt pl3(#)} [{it:options}]

{p 4 4 2}
{it:var1}, {it:var2} and {it:var3} are the variables of the three dimensions.{p_end}

{synoptset 22 tabbed}{...}
{synopthdr}
{synoptline}
{syntab:The persons}
{synopt:{opth hs:ize(varname)}}size of the household; the results then count persons{p_end}
{synopt:{opth hg:roup(varname)}}one variable of groups{p_end}

{syntab:The dimensions}
{p2coldent:* {opt pl1(#)}}the line of the first dimension{p_end}
{p2coldent:* {opt pl2(#)}}the line of the second dimension{p_end}
{p2coldent:* {opt pl3(#)}}the line of the third dimension{p_end}
{synopt:{opt sn1(name)}}a short name for the first dimension; default: the name of the variable{p_end}
{synopt:{opt sn2(name)}}a short name for the second dimension{p_end}
{synopt:{opt sn3(name)}}a short name for the third dimension{p_end}

{syntab:The results}
{synopt:{opt detail(1)}}a second table: one deprivation without the other{p_end}
{synopt:{opt dste(1)}}the standard errors{p_end}
{synopt:{opt level(#)}}the confidence level, in %; default {cmd:level(95)}{p_end}
{synopt:{opt conf(ts|lb|ub)}}two-sided, the default, lower bound only, or upper bound only{p_end}
{synopt:{opt dec(#)}}the decimals; default 2{p_end}
{synoptline}
{p 4 6 2}* These options are required.{p_end}
{p 4 6 2}The sampling weight comes from {help svyset}.{p_end}


{marker description}{...}
{title:Description}

{pstd}
In Cameroon, 55% of the population is deprived in housing, 48% in education and 46% in health. Are they the same persons? One
index cannot tell. {cmd:imoda} takes three dimensions, and shows the deprivations one by one, two by two, then the three
together: the Multiple Overlapping Deprivation Analysis, or MODA.{p_end}

{pstd}
A person is deprived in a dimension when its value is below the line of this dimension. For each dimension, each pair of
dimensions and the three, {cmd:imoda} gives: the {it:union}, the share of the persons with at least one of these deprivations;
the {it:intersection}, the share of those with all of them; and the index M0 of Alkire and Foster for the cut-offs 1, 2 and 3:
the poor have at least that number of deprivations, and each one counts for its share of deprivations. With a cut-off of 1,
M0 is the mean of the headcounts of the dimensions; with the highest cut-off, it is the intersection.{p_end}

{pstd}
Section 3.4 of the {browse "https://aabbdd12.github.io/SDASP3N/manual/DASP_MANUAL_V310.pdf#page=44":DASP 3.10 manual} gives the
method and the examples.{p_end}


{marker options}{...}
{title:Options}

{dlgtab:The persons}

{phang}
{opth hsize(varname)} is the size of the household: the results are then those of the persons, not of the households.{p_end}

{phang}
{opth hgroup(varname)} gives the results of each group, and of the population.{p_end}

{dlgtab:The dimensions}

{phang}
{opt pl1(#)}, {opt pl2(#)} and {opt pl3(#)} are the poverty lines of the three dimensions, in the order of the variables. They
are required.{p_end}

{phang}
{opt sn1(name)}, {opt sn2(name)} and {opt sn3(name)} are short names for the three dimensions, used in the tables, for example
{cmd:sn1(Housing)}. By default, the names of the variables.{p_end}

{dlgtab:The results}

{phang}
{opt detail(1)} adds a second table, for each pair of dimensions: the persons deprived in one dimension but not in the other,
for example in housing but not in education.{p_end}

{phang}
{opt dste(1)} computes the standard errors and shows them between parentheses under the estimates. By default, they are not
computed.{p_end}

{phang}
{opt level(#)} is the confidence level, in percent: 95 by default.{p_end}

{phang}
{opt conf(ts|lb|ub)} is the kind of interval: two-sided, the default, with a lower bound only, or with an upper bound
only.{p_end}

{phang}
{opt dec(#)} is the number of decimals of the results: 2 by default.{p_end}


{marker remarks}{...}
{title:Remarks}

{pstd}
The sampling design comes from {help svyset}: the weight, the strata and the primary sampling units. Without {cmd:svyset},
each observation has the same weight and the sample is a simple random sample.{p_end}

{pstd}
An observation with a missing value in one of the three dimensions, or in {cmd:hsize()}, is left out of all the results, with a
message that gives the number of observations left out.{p_end}


{marker results}{...}
{title:Stored results}

{pstd}
{cmd:imoda} stores in {cmd:e()} the estimates of its tables, in their order: {cmd:e(b)} and {cmd:e(se)}, the estimates and their standard errors, and {cmd:e(table)}, with the rows b, se, t, pvalue, ll, ul, df and crit, as the {cmd:r(table)} of Stata. The names come from the tables: the row, after the column as an equation when a table has several columns of estimates. After Example 1, the first one is {cmd:Headcount_H_Union:Dim1}: {cmd:display _b[Headcount_H_Union:Dim1]} gives the estimate, {cmd:display _se[Headcount_H_Union:Dim1]} its standard error. Also {cmd:e(df_r)}, {cmd:e(level)}, {cmd:e(conf)}, {cmd:e(cmd)}, {cmd:e(cmdline)} and {cmd:e(title)}. The estimates of the user (a regression, for example) are put aside while {cmd:imoda} runs: they come back when it leaves no table of estimates.{p_end}


{marker examples}{...}
{title:Examples}

{p 4 4 2}Each example runs by a click on the blue links under it: in the Command window, or in the dialog box filled with the same options.{p_end}

{p 0 4}{cmd:Example 1:}  The overlapping deprivations in housing, education and health.{p_end}

sysuse imdi_data, clear
imoda nsc_hab nsc_etu nsc_san, hsize(size) pl1(1) pl2(1) pl3(1) sn1(Housing) sn2(Education) sn3(Health)

{txt}      (Example 1: {stata "dasp_examples ex_imoda_01":Run in Command Window} || {stata "dasp_examples ex_imoda_db_01":Run in Dialog Box})


{marker references}{...}
{title:References}

{phang}
Alkire, S. and Foster, J. (2011). "Counting and Multidimensional Poverty Measurement". {it:Journal of Public Economics},
95(7-8), 476-487.{p_end}


{marker authors}{...}
{title:Authors}

{pstd}
Abdelkrim Araar and Jean-Yves Duclos{p_end}

{pstd}
For a problem or a question, write to {browse "mailto:aabd@ecn.ulaval.ca":Abdelkrim Araar}.{p_end}
