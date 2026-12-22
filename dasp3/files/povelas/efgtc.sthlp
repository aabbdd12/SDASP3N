{smcl}
{* 22dec2026}{...}
{hline}
{hi:DASP 3.10: Distributive Analysis Stata Package}{right:{bf:PEP}}
help for {hi:efgtc}{right:Dialog box: {bf:{dialog efgtc}}}
{hline}

{title:Title}

{p2colset 5 14 16 2}{...}
{p2col:{bf:efgtc} {hline 2}}The elasticity of poverty with respect to the inequality of the sources of income{p_end}
{p2colreset}{...}


{marker syntax}{...}
{title:Syntax}

{p 8 14 2}
{cmd:efgtc} {varlist}{cmd:,} {opth tot(varname)} {opt pl:ine(#)} [{it:options}]

{p 4 4 2}
{it:varlist} is the list of the components of the income, for example the wages, the harvest, the money sent by relatives. They
are per person, in the same unit as the total, and they should add up to it.{p_end}

{synoptset 24 tabbed}{...}
{synopthdr}
{synoptline}
{syntab:The incomes}
{p2coldent:* {opth tot(varname)}}the total income{p_end}
{synopt:{opth hs:ize(varname)}}size of the household; the results then count persons{p_end}

{syntab:The index and the change}
{synopt:{opt al:pha(#)}}the parameter of the FGT index; default 0{p_end}
{p2coldent:* {opt pl:ine(#)}}the poverty line{p_end}
{synopt:{opt appr(ntr|trn)}}not truncated, the default, or truncated: the persons who have the component only{p_end}
{synopt:{opt prc(#)}}the spread, in %; default 1{p_end}
{synopt:{opt ethic(balanced)}}the same rank for the persons with the same total income{p_end}
{synopt:{opt dec(#)}}the number of decimals; default 6{p_end}
{synoptline}
{p 4 6 2}* These options are required.{p_end}
{p 4 6 2}The sampling weight comes from {help svyset}.{p_end}


{marker description}{...}
{title:Description}

{pstd}
The wages become more unequal. Or the harvests, or the money sent by relatives. Which one increases poverty the most?
{cmd:efgtc} answers for each source of income. A source becomes more unequal when its amounts move away from their average. But
many persons do not have this source. There are two approaches:{p_end}

{phang2}
{bf:Not truncated}, {cmd:appr(ntr)}: everybody moves, also the persons with 0. They are below the average, so they lose some
income.{p_end}

{phang2}
{bf:Truncated}, {cmd:appr(trn)}: only the persons who have this source move, around the average of these persons. The others
keep their income. Choose {cmd:trn} for a change that touches the active persons only, as a change in the wages.{p_end}

{pstd}
The table has one row for each component, then the rows {it:Within} and {it:Between}. Its columns are the share of the component
in the income, the impact on inequality, the impact on poverty, and the elasticity: the impact on poverty divided by the impact
on inequality, so that the sources are compared for the same increase of the Gini index.{p_end}

{pstd}
Section 5.6 of the {browse "https://aabbdd12.github.io/SDASP3N/manual/DASP_MANUAL_V310.pdf#page=93":DASP 3.10 manual} gives
the method and the examples. {help efgtg} separates the inequality within and between population groups.{p_end}


{marker options}{...}
{title:Options}

{dlgtab:The incomes}

{phang}
{opth tot(varname)} is the total income. It is required. The components should add up to this total: if they do not, a note
gives the share of the income that they cover. The rows of the components are then right, but not {it:Within} and
{it:Between}: add a component {it:other}, the total minus the others.{p_end}

{phang}
{opth hsize(varname)} is the size of the household. For example, if the income is per person, each household then counts as
many times as it has members.{p_end}

{dlgtab:The index and the change}

{phang}
{opt alpha(#)} is the parameter of the FGT index: 0 by default, the headcount.{p_end}

{phang}
{opt pline(#)} is the poverty line. It is required.{p_end}

{phang}
{opt appr(ntr|trn)} is the approach: {cmd:ntr}, the default, not truncated; {cmd:trn}, truncated. See above.{p_end}

{phang}
{opt prc(#)} is the spread, in %: 1 by default. The elasticities do not change with it.{p_end}

{phang}
{opt ethic(balanced)}: the persons with the same total income, which ranks them, receive the same rank: the share of the
population with a lower income, plus half of the share of the population with this income. They share their ethical weights,
and the result does not depend on the order of the data. By default, they keep the order of the data.{p_end}

{phang}
{opt dec(#)} is the number of decimals: 6 by default.{p_end}


{marker formula}{...}
{title:How it is calculated}

{pstd}
Let yᵢ be the total income of the household i, yᵢⱼ its income from the component j, μⱼ the average of the component in the
population, φⱼ the share of the persons who have it, μ the average total income and J the number of components. The average of
the component for the persons who have it is μⱼ/φⱼ. With a spread of 1%:{p_end}

      {bf:Not truncated}
        In component j:   yᵢ becomes yᵢ + 0.01 (yᵢⱼ − μⱼ)
        Between:          each yᵢⱼ is multiplied by 1 + 0.01 (1 − (μ/J) / μⱼ)

      {bf:Truncated}
        In component j:   yᵢ becomes yᵢ + 0.01 (yᵢⱼ − μⱼ/φⱼ) if yᵢⱼ > 0, and stays yᵢ if not
        Between:          each yᵢⱼ is multiplied by 1 + 0.01 (1 − (μ / Σⱼ φⱼ) / (μⱼ/φⱼ))

{pstd}
The command gives the effect of these changes on poverty and on the Gini index, with the formulas of Araar and Duclos (2007).
For example, without truncation, the effect of the component j on the headcount is 0.01 f(z), where f(z) is the density at the
line, multiplied by μⱼ minus the mean of yᵢⱼ for the persons at the line. For the headcount, the sign says who is close to the
line: negative if these persons receive more than the average from this source.{p_end}


{marker remarks}{...}
{title:Remarks}

{pstd}
The sampling design comes from {help svyset}: the weight, the strata and the primary sampling units. Without {cmd:svyset},
each observation has the same weight and the sample is a simple random sample.{p_end}

{pstd}
An observation with a missing value in a component, in the total or in {cmd:hsize()} is left out, with a message that gives the
number of observations left out.{p_end}


{marker examples}{...}
{title:Examples}

{p 4 4 2}Each example runs by a click on the blue links under it: in the Command window, or in the dialog box filled with the same options.{p_end}

{p 0 4}{cmd:Example 1:}  The elasticity of the headcount to each source of income.{p_end}

sysuse Nigeria_2004I, clear
efgtc source1-source6, tot(income) hsize(hhsize) alpha(0) pline(10000) prc(1)

{txt}      (Example 1: {stata "dasp_examples ex_efgtc_01":Run in Command Window} || {stata "dasp_examples ex_efgtc_db_01":Run in Dialog Box})


{marker results}{...}
{title:Stored results}

{pstd}
{cmd:efgtc} stores in {cmd:r()}:{p_end}

{synoptset 12 tabbed}{...}
{p2col 5 12 16 2: Matrices}{p_end}
{synopt:{cmd:r(est)}}one row for each component, then Within and Between; the columns are the income share, the impact on
inequality, the impact on poverty and the elasticity{p_end}

{pstd}
{cmd:efgtc} stores in {cmd:e()} the estimates of its tables, in their order: {cmd:e(b)} and {cmd:e(se)}, the estimates and their standard errors, and {cmd:e(table)}, with the rows b, se, t, pvalue, ll, ul, df and crit, as the {cmd:r(table)} of Stata. The names come from the tables: the row, after the column as an equation when a table has several columns of estimates. After Example 1, the first one is {cmd:FGT}: {cmd:display _b[FGT]} gives the estimate, {cmd:display _se[FGT]} its standard error. Also {cmd:e(df_r)}, {cmd:e(level)}, {cmd:e(conf)}, {cmd:e(cmd)}, {cmd:e(cmdline)} and {cmd:e(title)}. The estimates of the user (a regression, for example) are put aside while {cmd:efgtc} runs: they come back when it leaves no table of estimates.{p_end}


{marker references}{...}
{title:References}

{phang}
Araar, A. and Duclos, J.-Y. (2007).
{browse "https://ideas.repec.org/p/lvl/lacicr/0735.html":Poverty and Inequality Components: a Micro Framework}. CIRPEE Working
Paper 07-35. Published in 2010 in the {it:Journal of African Economies}, 19(3), 357-398.{p_end}


{marker authors}{...}
{title:Authors}

{pstd}
Abdelkrim Araar and Jean-Yves Duclos{p_end}

{pstd}
For a problem or a question, write to {browse "mailto:aabd@ecn.ulaval.ca":Abdelkrim Araar}.{p_end}
