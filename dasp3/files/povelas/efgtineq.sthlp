{smcl}
{* 22dec2026}{...}
{hline}
{hi:DASP 3.10: Distributive Analysis Stata Package}{right:{bf:PEP}}
help for {hi:efgtineq}{right:Dialog box: {bf:{dialog efgtineq}}}
{hline}

{title:Title}

{p2colset 5 17 19 2}{...}
{p2col:{bf:efgtineq} {hline 2}}The elasticity of poverty with respect to inequality{p_end}
{p2colreset}{...}


{marker syntax}{...}
{title:Syntax}

{p 8 17 2}
{cmd:efgtineq} {varlist}{cmd:,} {opt pl:ine(#)} [{it:options}]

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
{synopt:{opt ineq(pop|group)}}with {cmd:hgroup()}, what increases by 1%; default {cmd:ineq(pop)}{p_end}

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
The average income does not change, but the incomes become more unequal. {cmd:efgtineq} estimates the elasticity of the FGT
index with respect to the Gini index: the change of poverty, in %, when the Gini index increases by 1%.{p_end}

{pstd}
Inequality can increase in many ways. The command uses the simplest one: every income moves away from the average, in
proportion to its distance. With a spread of 1%, the income yᵢ becomes yᵢ + 0.01 (yᵢ − μ), where μ is the average income.
Below the average, the incomes fall; above it, they rise. The average stays the same, and the Gini index increases by exactly
1%. With {cmd:hgroup()}, the spread can also take place in one group only: each group has its row, and the last row is the
population.{p_end}

{pstd}
Section 5.3 of the {browse "https://aabbdd12.github.io/SDASP3N/manual/DASP_MANUAL_V310.pdf#page=85":DASP 3.10 manual} gives
the method and the examples. {help efgtine} estimates the effect of a large change, and {help efgtgr} the elasticity with
respect to growth.{p_end}


{marker options}{...}
{title:Options}

{dlgtab:The persons}

{phang}
{opth hsize(varname)} is the size of the household. For example, if the welfare is the income per person, each household then
counts as many times as it has members.{p_end}

{phang}
{opth hgroup(varname)} is a numeric variable of groups, for example 1 for the rural households and 2 for the urban ones. The
row of a group is the elasticity of the total poverty when the incomes spread in this group only: see {cmd:ineq()}. Give one
welfare variable only.{p_end}

{dlgtab:The index}

{phang}
{opt alpha(#)} is the parameter of the FGT index: 0 by default, the headcount, or a number from 1.{p_end}

{phang}
{opt pline(#)} is the poverty line. It is required.{p_end}

{phang}
{opt ineq(pop|group)} says, with {cmd:hgroup()}, what increases by 1% in the row of a group.{p_end}
{phang2}{cmd:pop}, the default: the Gini index of the population increases by 1%, and all this increase comes from the group.
The estimate is the change of the total poverty, in %.{p_end}
{phang2}{cmd:group}: the Gini index of the group increases by 1%. The change of the total poverty, in %, is the share of the
group in the population times the estimate. This is the row of a group of {help efgtine}.{p_end}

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
Let f(z) be the density of the incomes at the line z, F(z) the headcount, P(z; α) the FGT index, μ the average income and I
the Gini index. For a group g, P_g, f_g and μ_g are those of the group, and φ_g is its share in the population. The elasticity
of the population is:{p_end}

                  f(z) (μ − z)
      α = 0       ────────────
                      F(z)

                  P(z; α) + ((μ − z) / z) P(z; α−1)
      α ≥ 1     α ─────────────────────────────────
                               P(z; α)

{pstd}
The effect of a spread of 1% in the group g, in %, is the same formula with P_g, f_g and μ_g in the numerator, multiplied by
φ_g; the denominator stays the one of the population. When the spread is in the group g only, I increases by μ_g C_g / (μ I)
percent, where C_g is the concentration coefficient of the incomes when every person of the other groups receives the average
income μ_g. With {cmd:ineq(pop)}, the row of a group is the effect of the spread divided by μ_g C_g / (μ I).{p_end}

{pstd}
For example, for the poverty gap of Nigeria, with (μ − z)/z = 0.5, a poverty gap of 0.3742 and a headcount of 0.5847, the
elasticity is (0.3742 + 0.5 × 0.5847)/0.3742 = 1.78.{p_end}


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

{p 0 4}{cmd:Example 1:}  The elasticity of the poverty gap to inequality, by sector.{p_end}

sysuse Nigeria_2004I, clear
efgtineq income, hgroup(sector) hsize(hhsize) alpha(1) pline(10000)

{txt}      (Example 1: {stata "dasp_examples ex_efgtineq_01":Run in Command Window} || {stata "dasp_examples ex_efgtineq_db_01":Run in Dialog Box})


{marker results}{...}
{title:Stored results}

{pstd}
{cmd:efgtineq} stores in {cmd:e()}:{p_end}

{synoptset 12 tabbed}{...}
{p2col 5 12 16 2: Matrices}{p_end}
{synopt:{cmd:e(est)}}the estimates, one row for each variable or group{p_end}
{synopt:{cmd:e(std)}}their standard errors{p_end}

{pstd}
{cmd:efgtineq} stores in {cmd:e()} the estimates of its tables, in their order: {cmd:e(b)} and {cmd:e(se)}, the estimates and their standard errors, and {cmd:e(table)}, with the rows b, se, t, pvalue, ll, ul, df and crit, as the {cmd:r(table)} of Stata. The names come from the tables: the row, after the column as an equation when a table has several columns of estimates. After Example 1, the first one is {cmd:Sector_1}: {cmd:display _b[Sector_1]} gives the estimate, {cmd:display _se[Sector_1]} its standard error. Also {cmd:e(df_r)}, {cmd:e(level)}, {cmd:e(conf)}, {cmd:e(cmd)}, {cmd:e(cmdline)} and {cmd:e(title)}. The estimates of the user (a regression, for example) are put aside while {cmd:efgtineq} runs: they come back when it leaves no table of estimates.{p_end}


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
