{smcl}
{* 22dec2026}{...}
{hline}
{hi:DASP 3.10: Distributive Analysis Stata Package}{right:{bf:PEP}}
help for {hi:itargetg2d}{right:Dialog box: {bf:{dialog itargetg2d}}}
{hline}

{title:Title}

{p2colset 5 19 21 2}{...}
{p2col:{bf:itargetg2d} {hline 2}}Poverty in two dimensions and the targeting of population groups{p_end}
{p2colreset}{...}


{marker syntax}{...}
{title:Syntax}

{p 8 19 2}
{cmd:itargetg2d} {it:var1} {it:var2}{cmd:,} {opth hg:roup(varname)} {opt pline1(#)} {opt pline2(#)} [{it:options}]

{p 4 4 2}
{it:var1} is the first dimension of welfare, the one that receives the transfer, for example the expenditure per person;
{it:var2} is the second dimension, for example the height for age of a child.{p_end}

{synoptset 24 tabbed}{...}
{synopthdr}
{synoptline}
{syntab:The persons}
{synopt:{opth hs:ize(varname)}}size of the household; the results then count persons{p_end}
{p2coldent:* {opth hg:roup(varname)}}the groups to compare{p_end}

{syntab:The index}
{synopt:{opt al:pha(#)}}the parameter of the index, the same for the two dimensions; default 0{p_end}
{p2coldent:* {opt pline1(#)}}the poverty line of the first dimension{p_end}
{p2coldent:* {opt pline2(#)}}the poverty line of the second dimension{p_end}

{syntab:The transfer, in the first dimension}
{synopt:{opt type(lump|prop)}}the same amount for each person, the default, or a percentage{p_end}
{synopt:{opt constam(#)}}the amount, with {cmd:type(lump)}; default 1{p_end}
{synopt:{opt prop(#)}}the percentage, with {cmd:type(prop)}; default 1{p_end}
{synopt:{opt so(#)}}the spill-over on the second dimension, in %; default 0{p_end}
{synopt:{opt cnor(yes|no)}}the same budget for each group; default {cmd:cnor(no)}{p_end}

{syntab:The results}
{synopt:{opt slevel(#)}}the level of the tests between the groups, in %; default 5{p_end}
{synopt:{opt dec(#)}}the number of decimals; default 9{p_end}
{synopt:{opt dste(0|1)}}the standard errors under the estimates, the default, or not{p_end}
{synoptline}
{p 4 6 2}* These options are required.{p_end}
{p 4 6 2}The sampling weight comes from {help svyset}.{p_end}


{marker description}{...}
{title:Description}

{pstd}
A child can be poor in two ways: the household has a low expenditure, and the child is too short for the age, after years of
poor food and health. {cmd:itargetg2d} gives a small transfer to a group, in the {it:first} dimension, and estimates how much
the poverty in the {it:two} dimensions falls, in the group and in the whole population.{p_end}

{pstd}
Here, a person is poor when both dimensions are below their lines. A transfer takes a person out of this poverty only if the
person is close to the line of the first dimension {it:and} deprived in the second one. So it is not enough to know how many
persons are close to the line: we must also know how many of them are deprived in the second dimension.{p_end}

{pstd}
The first table gives, for each group, its share of the population, its poverty and the impact of the transfer on the poverty
of the group and of the population. The command then ranks the groups in four tables: the impact on the first dimension
alone, on the two dimensions as if they were independent, on the two dimensions as they are, and the total effect, with the
spill-over. In these tables, a sign such as {cmd:0<-:1} says that the impact of the group 0 is significantly larger than the one
of the group 1, at the level of {cmd:slevel()}.{p_end}

{pstd}
Section 4.3 of the {browse "https://aabbdd12.github.io/SDASP3N/manual/DASP_MANUAL_V310.pdf#page=63":DASP 3.10 manual} gives
the method and the examples. {help itargetg} does the same with one dimension.{p_end}


{marker options}{...}
{title:Options}

{dlgtab:The persons}

{phang}
{opth hsize(varname)} is the size of the household. The results then count persons, not households.{p_end}

{phang}
{opth hgroup(varname)} is a numeric variable of groups, for example the rural and the urban areas. It is required.{p_end}

{dlgtab:The index}

{phang}
{opt alpha(#)} is the parameter of the index: 0 by default, the share of the persons poor in the two dimensions. It is the same
for the two dimensions (see {help itargetg2d##formula:the formula}).{p_end}

{phang}
{opt pline1(#)} and {opt pline2(#)} are the poverty lines of the first and of the second dimension. They are required.{p_end}

{dlgtab:The transfer, in the first dimension}

{phang}
{opt type(lump|prop)} is the scheme of the transfer: {cmd:lump}, the default, gives the same amount to each person of the
group; {cmd:prop} increases the first dimension of each person of the group by a percentage.{p_end}

{phang}
{opt constam(#)} is the amount of {cmd:type(lump)}: 1 by default. With {cmd:cnor(yes)}, it is the budget per head of the
whole population, for the two types of transfer.{p_end}

{phang}
{opt prop(#)} is the percentage of {cmd:type(prop)}: 1 by default.{p_end}

{phang}
{opt so(#)} is the spill-over, in %: what one more unit of the first dimension adds to the second one. With {cmd:so(10)}, one
more unit of the first dimension adds 0.10 unit to the second one. With {cmd:type(prop)}, it is what an increase of 1% of the
first dimension adds to the second one: with {cmd:so(10)}, 0.10%. By default, 0. The spill-over is not an estimate of the
command: it is a hypothesis of the user. Try several values, and 0 as well, to see if the conclusion changes.{p_end}

{phang}
{opt cnor(yes|no)}: with {cmd:cnor(yes)}, each group receives the same budget: the impact is divided by the cost of the
transfer, per head of the population. By default, {cmd:cnor(no)}.{p_end}

{dlgtab:The results}

{phang}
{opt slevel(#)} is the level of the tests between the groups, in %: 5 by default.{p_end}

{phang}
{opt dec(#)} is the number of decimals: 9 by default.{p_end}

{phang}
{opt dste(0|1)}: with {cmd:dste(1)}, the default, the standard errors are shown between parentheses under the estimates;
{cmd:dste(0)} does not show them.{p_end}


{marker formula}{...}
{title:The index}

{pstd}
The person i has the values xᵢ₁ and xᵢ₂ in the two dimensions, of lines z₁ and z₂, and the weight sᵢ: the sampling weight,
times the size of the household with {cmd:hsize()}. The index is the one of Duclos, Sahn and Younger (2006), where (u)₊ is u
when u is positive, and 0 otherwise. With alpha = 0, the product is 1 for a person poor in the two dimensions, and 0 for the
others: the index is a headcount.{p_end}

              Σᵢ sᵢ ((z₁ − xᵢ₁)₊ / z₁)ᵅ ((z₂ − xᵢ₂)₊ / z₂)ᵅ
      P(z) = ─────────────────────────────────────────────
                               Σᵢ sᵢ


{marker remarks}{...}
{title:Remarks}

{pstd}
The sampling design comes from {help svyset}: the weight, the strata and the primary sampling units. Without {cmd:svyset},
each observation has the same weight and the sample is a simple random sample.{p_end}

{pstd}
An observation with a missing value in one dimension, in {cmd:hsize()} or in {cmd:hgroup()} is left out, with a message that
gives the number of observations left out.{p_end}


{marker results}{...}
{title:Stored results}

{pstd}
{cmd:itargetg2d} stores in {cmd:e()} the estimates of its tables, in their order: {cmd:e(b)} and {cmd:e(se)}, the estimates and their standard errors, and {cmd:e(table)}, with the rows b, se, t, pvalue, ll, ul, df and crit, as the {cmd:r(table)} of Stata. The names come from the tables: the row, after the column as an equation when a table has several columns of estimates. After Example 1, the first one is {cmd:Population_Share:Rural}: {cmd:display _b[Population_Share:Rural]} gives the estimate, {cmd:display _se[Population_Share:Rural]} its standard error. Also {cmd:e(df_r)}, {cmd:e(level)}, {cmd:e(conf)}, {cmd:e(cmd)}, {cmd:e(cmdline)} and {cmd:e(title)}. The estimates of the user (a regression, for example) are put aside while {cmd:itargetg2d} runs: they come back when it leaves no table of estimates.{p_end}


{marker examples}{...}
{title:Examples}

{p 4 4 2}Each example runs by a click on the blue links under it: in the Command window, or in the dialog box filled with the same options.{p_end}

{p 0 4}{cmd:Example 1:}  Targeting with two dimensions: the expenditure and the height of the children.{p_end}

sysuse targeting, clear
itargetg2d tot98eq haz, alpha(0) pline1(1790) pline2(8) hgroup(urban92) constam(1) slevel(5) so(10)

{txt}      (Example 1: {stata "dasp_examples ex_itargetg2d_01":Run in Command Window} || {stata "dasp_examples ex_itargetg2d_db_01":Run in Dialog Box})


{marker references}{...}
{title:References}

{phang}
Duclos, J.-Y., Sahn, D. and Younger, S. (2006). "Robust Multidimensional Poverty Comparisons". {it:Economic Journal},
116(514), 943-968.{p_end}


{marker authors}{...}
{title:Authors}

{pstd}
Abdelkrim Araar and Jean-Yves Duclos{p_end}

{pstd}
For a problem or a question, write to {browse "mailto:aabd@ecn.ulaval.ca":Abdelkrim Araar}.{p_end}
