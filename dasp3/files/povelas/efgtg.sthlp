{smcl}
{* 22dec2026}{...}
{hline}
{hi:DASP 3.10: Distributive Analysis Stata Package}{right:{bf:PEP}}
help for {hi:efgtg}{right:Dialog box: {bf:{dialog efgtg}}}
{hline}

{title:Title}

{p2colset 5 14 16 2}{...}
{p2col:{bf:efgtg} {hline 2}}The elasticity of poverty with respect to the inequality within and between groups{p_end}
{p2colreset}{...}


{marker syntax}{...}
{title:Syntax}

{p 8 14 2}
{cmd:efgtg} {varname}{cmd:,} {opth hg:roup(varname)} {opt pl:ine(#)} [{it:options}]

{p 4 4 2}
{it:varname} is the variable of welfare, for example the income or the expenditure per person.{p_end}

{synoptset 24 tabbed}{...}
{synopthdr}
{synoptline}
{syntab:The persons}
{synopt:{opth hs:ize(varname)}}size of the household; the results then count persons{p_end}
{p2coldent:* {opth hg:roup(varname)}}the groups{p_end}

{syntab:The index and the change}
{synopt:{opt al:pha(#)}}the parameter of the FGT index; default 0{p_end}
{p2coldent:* {opt pl:ine(#)}}the poverty line{p_end}
{synopt:{opt rho(#)}}the parameter of the S-Gini index; default 2, the Gini index{p_end}
{synopt:{opt prc(#)}}the spread, in %; default 1{p_end}
{synopt:{opt ethic(balanced)}}the same rank for the persons with the same income{p_end}
{synopt:{opt dec(#)}}the number of decimals; default 6{p_end}
{synoptline}
{p 4 6 2}* These options are required.{p_end}
{p 4 6 2}The sampling weight comes from {help svyset}.{p_end}


{marker description}{...}
{title:Description}

{pstd}
In a country, the incomes are unequal inside each region, and the average incomes of the regions are also unequal. Which
inequality counts more for poverty? {cmd:efgtg} separates the two. There are two ways to increase inequality:{p_end}

{phang2}
{bf:Within a group}: the incomes of its members move away from the average {it:of the group}. The averages of the groups do not
change.{p_end}

{phang2}
{bf:Between the groups}: each group moves away from the average {it:of the country}. All its members gain or lose the same
percentage, so the inequality inside the group does not change.{p_end}

{pstd}
The table has one row for each group, then the rows {it:Within}, {it:Between} and {it:Population}. Its columns are the share of
the group in the population, the impact on inequality, the impact on poverty, and the elasticity: the impact on poverty divided
by the impact on inequality, so that two sources of inequality are compared for the same increase of the S-Gini index.{p_end}

{pstd}
Section 5.5 of the {browse "https://aabbdd12.github.io/SDASP3N/manual/DASP_MANUAL_V310.pdf#page=90":DASP 3.10 manual} gives
the method and the examples. {help efgtineq} gives the elasticity with respect to the Gini index of the whole population.{p_end}


{marker options}{...}
{title:Options}

{dlgtab:The persons}

{phang}
{opth hsize(varname)} is the size of the household. For example, if the welfare is the income per person, each household then
counts as many times as it has members.{p_end}

{phang}
{opth hgroup(varname)} is a numeric variable of groups, for example the regions or the levels of education. It is
required.{p_end}

{dlgtab:The index and the change}

{phang}
{opt alpha(#)} is the parameter of the FGT index: 0 by default, the headcount.{p_end}

{phang}
{opt pline(#)} is the poverty line. It is required.{p_end}

{phang}
{opt rho(#)} is the parameter of the S-Gini index: 2 by default, the Gini index. A larger number gives more weight to the
poorest.{p_end}

{phang}
{opt prc(#)} is the spread, in %: 1 by default. The elasticities do not change with it.{p_end}

{phang}
{opt ethic(balanced)}: the persons with the same income, which ranks them, receive the same rank: the share of the population
with a lower income, plus half of the share of the population with this income. They share their ethical weights, and the
result does not depend on the order of the data. By default, they keep the order of the data.{p_end}

{phang}
{opt dec(#)} is the number of decimals: 6 by default.{p_end}


{marker formula}{...}
{title:How it is calculated}

{pstd}
The row of a group k is the one of {help efgtineq}. The row {it:Within} is the spread in all the groups at the same time. For
{it:Between}, the income of a member of the group k becomes yᵢ (1 + 0.01 (1 − μ/μₖ)), where μ is the average income of the
country and μₖ the one of the group: it falls if the average of the group is below the one of the country. With φₖ the share
of the group, fₖ(z) its density at the line z and Pₖ its FGT index, the effect on poverty is 0.01 multiplied by:{p_end}

                      μ − μₖ
      α = 0     Σₖ φₖ ────── z fₖ(z)
                        μₖ

                        μ − μₖ
      α ≥ 1     α Σₖ φₖ ────── [ Pₖ(z; α−1) − Pₖ(z; α) ]
                          μₖ

{pstd}
For the headcount, the elasticity of a group can differ a little from the one of {help efgtineq}: the two commands do not use
the same bandwidth for the density of a group. It depends on a number of observations: the one of the file here, and the one of
the group in {help efgtineq}.{p_end}


{marker remarks}{...}
{title:Remarks}

{pstd}
The sampling design comes from {help svyset}: the weight, the strata and the primary sampling units. Without {cmd:svyset},
each observation has the same weight and the sample is a simple random sample.{p_end}

{pstd}
An observation with a missing value in the welfare, in {cmd:hsize()} or in {cmd:hgroup()} is left out, with a message that
gives the number of observations left out.{p_end}

{pstd}
The result depends on the line and on the index. Try at least two of each.{p_end}


{marker examples}{...}
{title:Examples}

{p 4 4 2}Each example runs by a click on the blue links under it: in the Command window, or in the dialog box filled with the same options.{p_end}

{p 0 4}{cmd:Example 1:}  The elasticity of the poverty gap to the growth of the education groups.{p_end}

sysuse Nigeria_2004I, clear
efgtg income, pline(10000) alpha(1) hgroup(education)

{txt}      (Example 1: {stata "dasp_examples ex_efgtg_01":Run in Command Window} || {stata "dasp_examples ex_efgtg_db_01":Run in Dialog Box})


{marker results}{...}
{title:Stored results}

{pstd}
{cmd:efgtg} stores in {cmd:r()}:{p_end}

{synoptset 12 tabbed}{...}
{p2col 5 12 16 2: Matrices}{p_end}
{synopt:{cmd:r(est)}}one row for each group, then Within, Between and Population; the columns are the population share, the
impact on inequality, the impact on poverty and the elasticity{p_end}

{pstd}
{cmd:efgtg} stores in {cmd:e()} the estimates of its tables, in their order: {cmd:e(b)} and {cmd:e(se)}, the estimates and their standard errors, and {cmd:e(table)}, with the rows b, se, t, pvalue, ll, ul, df and crit, as the {cmd:r(table)} of Stata. The names come from the tables: the row, after the column as an equation when a table has several columns of estimates. After Example 1, the first one is {cmd:FGT}: {cmd:display _b[FGT]} gives the estimate, {cmd:display _se[FGT]} its standard error. Also {cmd:e(df_r)}, {cmd:e(level)}, {cmd:e(conf)}, {cmd:e(cmd)}, {cmd:e(cmdline)} and {cmd:e(title)}. The estimates of the user (a regression, for example) are put aside while {cmd:efgtg} runs: they come back when it leaves no table of estimates.{p_end}


{marker references}{...}
{title:References}

{phang}
Araar, A. and Duclos, J.-Y. (2007).
{browse "https://ideas.repec.org/p/lvl/lacicr/0735.html":Poverty and Inequality Components: a Micro Framework}. CIRPEE Working
Paper 07-35.{p_end}

{phang}
Kakwani, N. (1993). "Poverty and Economic Growth with Application to Côte d'Ivoire". {it:Review of Income and Wealth}, 39(2),
121-139.{p_end}


{marker authors}{...}
{title:Authors}

{pstd}
Abdelkrim Araar and Jean-Yves Duclos{p_end}

{pstd}
For a problem or a question, write to {browse "mailto:aabd@ecn.ulaval.ca":Abdelkrim Araar}.{p_end}
