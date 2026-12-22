{smcl}
{* 22dec2026}{...}
{hline}
{hi:DASP 3.10: Distributive Analysis Stata Package}{right:{bf:PEP}}
help for {hi:efgtgr}{right:Dialog box: {bf:{dialog efgtgr}}}
{hline}

{title:Title}

{p2colset 5 15 17 2}{...}
{p2col:{bf:efgtgr} {hline 2}}The elasticity of poverty with respect to growth{p_end}
{p2colreset}{...}


{marker syntax}{...}
{title:Syntax}

{p 8 15 2}
{cmd:efgtgr} {varlist}{cmd:,} {opt pl:ine(#)} [{it:options}]

{p 4 4 2}
{it:varlist} is the variable of welfare, for example the income or the expenditure per person. With {cmd:hgroup()}, give one
variable only.{p_end}

{synoptset 24 tabbed}{...}
{synopthdr}
{synoptline}
{syntab:The persons}
{synopt:{opth hs:ize(varname)}}size of the household; the results then count persons{p_end}
{synopt:{opth hg:roup(varname)}}the groups: one row for each group, then the population{p_end}

{syntab:The index}
{synopt:{opt al:pha(#)}}the parameter of the FGT index: 0, or a number from 1; default 0{p_end}
{p2coldent:* {opt pl:ine(#)}}the poverty line{p_end}
{synopt:{opt growth(group|pop)}}with {cmd:hgroup()}, what grows by 1%; default {cmd:growth(group)}{p_end}

{syntab:The table}
{synopt:{opt level(#)}}the confidence level, in %; default 95{p_end}
{synopt:{opt conf(ts|lb|ub)}}the type of interval: two-sided, the default, lower bound or upper bound{p_end}
{synopt:{opt dec(#)}}the number of decimals; default 6{p_end}
{synoptline}
{p 4 6 2}* This option is required.{p_end}
{p 4 6 2}The sampling weight comes from {help svyset}.{p_end}


{marker description}{...}
{title:Description}

{pstd}
{cmd:efgtgr} estimates the elasticity of the FGT index with respect to the average income: the change of poverty, in %, when
all the incomes grow by 1%. All the incomes grow by the same percentage, so the inequality does not change. With
{cmd:hgroup()}, the growth can also take place in one group only: each group has its row, and the last row is the
population.{p_end}

{pstd}
Section 5.1 of the {browse "https://aabbdd12.github.io/SDASP3N/manual/DASP_MANUAL_V310.pdf#page=77":DASP 3.10 manual} gives
the method and the examples. {help efgtgro} estimates the effect of a large growth, and {help efgtineq} the elasticity with
respect to inequality.{p_end}


{marker options}{...}
{title:Options}

{dlgtab:The persons}

{phang}
{opth hsize(varname)} is the size of the household. For example, if the welfare is the income per person, each household then
counts as many times as it has members.{p_end}

{phang}
{opth hgroup(varname)} is a numeric variable of groups, for example 1 for the rural households and 2 for the urban ones. The
row of a group is the elasticity of the total poverty when the incomes grow in this group only: see {cmd:growth()}. Give one
welfare variable only.{p_end}

{dlgtab:The index}

{phang}
{opt alpha(#)} is the parameter of the FGT index: 0 by default, the headcount, or a number from 1.{p_end}

{phang}
{opt pline(#)} is the poverty line. It is required.{p_end}

{phang}
{opt growth(group|pop)} says, with {cmd:hgroup()}, what grows by 1% in the row of a group.{p_end}
{phang2}{cmd:group}, the default: the incomes of the group grow by 1%. The change of the total poverty, in %, is the share of
the group in the population times the estimate.{p_end}
{phang2}{cmd:pop}: the average income of the population grows by 1%, and all this growth comes from the group. The estimate is
then the change of the total poverty, in %: the first estimate times the average income of the population divided by the
average income of the group. Use it to compare the groups: 1% of growth is more money in a rich group.{p_end}

{dlgtab:The table}

{phang}
{opt level(#)} is the confidence level, in %: 95 by default.{p_end}

{phang}
{opt conf(ts|lb|ub)} is the type of the confidence interval: {cmd:ts}, two-sided, the default; {cmd:lb}, a lower bound;
{cmd:ub}, an upper bound.{p_end}

{phang}
{opt dec(#)} is the number of decimals: 6 by default.{p_end}


{marker formula}{...}
{title:How it is calculated}

{pstd}
Let f(z) be the density of the incomes at the line z, F(z) the headcount, and P(z; α) the FGT index. With {cmd:hgroup()}, Pₖ
and fₖ are those of the group k. The elasticity is:{p_end}

                    The population                   The row of a group

                       z f(z)                           z fₖ(z)
      α = 0         − ────────                       − ─────────
                        F(z)                             F(z)

                      P(z; α−1) − P(z; α)              Pₖ(z; α−1) − Pₖ(z; α)
      α ≥ 1       − α ───────────────────          − α ─────────────────────
                           P(z; α)                          P(z; α)

{pstd}
For example, with a headcount of 0.5847 and a poverty gap of 0.3742, the elasticity of the gap is −(0.5847 − 0.3742)/0.3742 =
−0.562.{p_end}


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

{p 0 4}{cmd:Example 1:}  The elasticity of the poverty gap to growth, by sector.{p_end}

sysuse Nigeria_2004I, clear
efgtgr income, hgroup(sector) hsize(hhsize) alpha(1) pline(10000)

{txt}      (Example 1: {stata "dasp_examples ex_efgtgr_01":Run in Command Window} || {stata "dasp_examples ex_efgtgr_db_01":Run in Dialog Box})


{marker results}{...}
{title:Stored results}

{pstd}
{cmd:efgtgr} stores in {cmd:e()}:{p_end}

{synoptset 12 tabbed}{...}
{p2col 5 12 16 2: Matrices}{p_end}
{synopt:{cmd:e(est)}}the estimates, one row for each variable or group{p_end}
{synopt:{cmd:e(std)}}their standard errors{p_end}

{pstd}
{cmd:efgtgr} stores in {cmd:e()} the estimates of its tables, in their order: {cmd:e(b)} and {cmd:e(se)}, the estimates and their standard errors, and {cmd:e(table)}, with the rows b, se, t, pvalue, ll, ul, df and crit, as the {cmd:r(table)} of Stata. The names come from the tables: the row, after the column as an equation when a table has several columns of estimates. After Example 1, the first one is {cmd:Sector_1}: {cmd:display _b[Sector_1]} gives the estimate, {cmd:display _se[Sector_1]} its standard error. Also {cmd:e(df_r)}, {cmd:e(level)}, {cmd:e(conf)}, {cmd:e(cmd)}, {cmd:e(cmdline)} and {cmd:e(title)}. The estimates of the user (a regression, for example) are put aside while {cmd:efgtgr} runs: they come back when it leaves no table of estimates.{p_end}


{marker references}{...}
{title:References}

{phang}
Araar, A. and Duclos, J.-Y. (2007).
{browse "https://ideas.repec.org/p/lvl/lacicr/0735.html":Poverty and Inequality Components: a Micro Framework}. CIRPEE Working
Paper 07-35.{p_end}

{phang}
Duclos, J.-Y. and Araar, A. (2006). {it:Poverty and Equity: Measurement, Policy, and Estimation with DAD}. Berlin and Ottawa:
Springer and IDRC, chapter 12.{p_end}

{phang}
Kakwani, N. (1993). "Poverty and Economic Growth with Application to Côte d'Ivoire". {it:Review of Income and Wealth}, 39(2),
121-139.{p_end}


{marker authors}{...}
{title:Authors}

{pstd}
Abdelkrim Araar and Jean-Yves Duclos{p_end}

{pstd}
For a problem or a question, write to {browse "mailto:aabd@ecn.ulaval.ca":Abdelkrim Araar}.{p_end}
