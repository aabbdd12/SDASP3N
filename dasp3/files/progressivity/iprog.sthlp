{smcl}
{* 22dec2026}{...}
{hline}
{hi:DASP 3.10: Distributive Analysis Stata Package}{right:{bf:PEP}}
help for {hi:iprog}{right:Dialog box: {bf:{dialog iprog}}}
{hline}

{title:Title}

{p2colset 5 11 13 2}{...}
{p2col:{bf:iprog} {hline 2}}Indices of progressivity: Kakwani, Reynolds and Smolensky{p_end}
{p2colreset}{...}


{marker syntax}{...}
{title:Syntax}

{p 8 11 2}
{cmd:iprog} {varlist}{cmd:,} {opth ginc(varname)} [{it:options}]

{p 4 4 2}
{it:varlist} is the list of the components: taxes or transfers, per person, in the same unit as the gross income.{p_end}

{synoptset 26 tabbed}{...}
{synopthdr}
{synoptline}
{syntab:The households}
{p2coldent:* {opth ginc(varname)}}the gross income, which ranks the households{p_end}
{synopt:{opth hs:ize(varname)}}size of the household; the results then count persons{p_end}
{synopt:{opth hg:roup(varname)}}one row for each group, and the population, with one component{p_end}
{synopt:{opt ethic(balanced)}}the same rank for equal values of the gross income{p_end}

{syntab:The index}
{synopt:{opt type(t|b)}}taxes, or transfers (benefits); default {cmd:t}{p_end}
{synopt:{opt index(ka|rs)}}Kakwani, or Reynolds and Smolensky; default {cmd:ka}{p_end}

{syntab:The results}
{synopt:{opt level(#)}}the level of confidence; default 95{p_end}
{synopt:{opt conf(ts|lb|ub)}}a two-sided interval, or one bound; default {cmd:ts}{p_end}
{synopt:{opt dec(#)}}the number of decimals; default 6{p_end}
{synoptline}
{p 4 6 2}* This option is required.{p_end}
{p 4 6 2}The sampling weight comes from {help svyset}.{p_end}


{marker description}{...}
{title:Description}

{pstd}
Is a tax progressive, or a transfer? Two indices answer. The index of Kakwani compares the shares: the share of the tax and the
share of the income. The index of Reynolds and Smolensky gives the effect on inequality: by how much the Gini index falls because
of the tax, or of the transfer. {cmd:iprog} gives them with their standard errors, for each component.{p_end}

{pstd}
A small tax can be very progressive, and change inequality very little. A large tax that is less progressive can change much more.
The index of Kakwani looks at the {it:shape} only; the index of Reynolds and Smolensky counts the shape {it:and} the size. A positive
index means a progressive tax, or a progressive transfer.{p_end}

{pstd}
Section 11.1 of the {browse "https://aabbdd12.github.io/SDASP3N/manual/DASP_MANUAL_V310.pdf#page=243":DASP 3.10 manual} gives the method and the examples.{p_end}

{marker options}{...}
{title:Options}

{dlgtab:The households}

{phang}
{opth ginc(varname)} is the gross income, which ranks the households. It is required.{p_end}

{phang}
{opth hsize(varname)} is the size of the household. The results then count persons, not households.{p_end}

{phang}
{opth hgroup(varname)} gives one row for each group, and the population, with one component only. The former name
{opt gobs()} still works.{p_end}

{phang}
{opt ethic(balanced)}: the households with the same gross income receive the same rank. By default, they keep the
order of the data.{p_end}

{dlgtab:The index}

{phang}
{opt type(t|b)}: the components are taxes, {cmd:t}, the default, or transfers (benefits), {cmd:b}.{p_end}

{phang}
{opt index(ka|rs)}: {cmd:ka}, the index of Kakwani, the default; {cmd:rs}, the index of Reynolds and Smolensky.{p_end}

{dlgtab:The results}

{phang}
{opt level(#)} is the level of confidence, 95 by default, and {opt conf(ts|lb|ub)} the interval: two-sided, the default,
or one bound only.{p_end}

{phang}
{opt dec(#)} is the number of decimals: 6 by default.{p_end}


{marker formula}{...}
{title:How it is calculated}

{pstd}
Let I(X) be the Gini index of the gross income X, and C(T) and C(B) the concentration indices of the tax T and of the transfer B,
with the ranks of the gross income (see {help ineq}). The index of Kakwani is{p_end}

      K(T) = C(T) − I(X)          K(B) = I(X) − C(B)

{pstd}
The index of Reynolds and Smolensky compares the gross income with the income after the tax, or after the transfer; the
households keep the ranks of the gross income:{p_end}

      RS(T) = I(X) − C(X−T)       RS(B) = I(X) − C(X+B)

{pstd}
The two are linked by the size of the component, that is, by the means μ:{p_end}

                      μ(T)                          μ(B)
      RS(T) = K(T) ───────────       RS(B) = K(B) ───────────
                   μ(X) − μ(T)                   μ(X) + μ(B)

{marker remarks}{...}
{title:Remarks}

{pstd}
The sampling design comes from {help svyset}: the weight, the strata and the primary sampling units. Without {cmd:svyset},
each observation has the same weight and the sample is a simple random sample.{p_end}

{pstd}
An observation with a missing value in a component, in {cmd:ginc()}, in {cmd:hsize()} or in {cmd:hgroup()} is left out, with a message that gives the number of observations
left out.{p_end}


{marker results}{...}
{title:Stored results}

{pstd}
{cmd:iprog} stores in {cmd:e()} the estimates of its tables, in their order: {cmd:e(b)} and {cmd:e(se)}, the estimates and their standard errors, and {cmd:e(table)}, with the rows b, se, t, pvalue,
ll, ul, df and crit, as the {cmd:r(table)} of Stata. The names come from the tables: the row, after the column as an equation when a table has several columns of estimates. After Example 1, the first
one is {cmd:T}: {cmd:display _b[T]} gives the estimate, {cmd:display _se[T]} its standard error. Also {cmd:e(df_r)}, {cmd:e(level)}, {cmd:e(conf)}, {cmd:e(cmd)}, {cmd:e(cmdline)} and {cmd:e(title)}.
The estimates of the user (a regression, for example) are put aside while {cmd:iprog} runs: they come back when it leaves no table of estimates.{p_end}

{marker examples}{...}
{title:Examples}

{p 4 4 2}Each example runs by a click on the blue links under it: in the Command window, or in the dialog box filled with the same options.{p_end}

{p 0 4}{cmd:Example 1:}  The progressivity indices of the tax.{p_end}

sysuse can6, clear
iprog T, ginc(X)

{txt}      (Example 1: {stata "dasp_examples ex_iprog_01":Run in Command Window} || {stata "dasp_examples ex_iprog_db_01":Run in Dialog Box})


{p 0 4}{cmd:Example 2:}  The progressivity indices of the three transfers.{p_end}

sysuse can6, clear
iprog B1 B2 B3, ginc(X) type(b)

{txt}      (Example 2: {stata "dasp_examples ex_iprog_02":Run in Command Window} || {stata "dasp_examples ex_iprog_db_02":Run in Dialog Box})


{p 0 4}{cmd:Example 3:}  The same, by the index of Reynolds and Smolensky.{p_end}

sysuse can6, clear
iprog B1 B2 B3, ginc(X) type(b) index(rs)

{txt}      (Example 3: {stata "dasp_examples ex_iprog_03":Run in Command Window} || {stata "dasp_examples ex_iprog_db_03":Run in Dialog Box})


{marker references}{...}
{title:References}

{phang}
Kakwani, N. C. (1977). "Measurement of Tax Progressivity: An International Comparison". {it:Economic Journal}, 87, 71-80.{p_end}

{phang}
Reynolds, M. and E. Smolensky (1977). {it:Public Expenditures, Taxes, and the Distribution of Income: The United States, 1950, 1961, 1970}. New York: Academic Press.{p_end}


{marker authors}{...}
{title:Authors}

{pstd}
Abdelkrim Araar and Jean-Yves Duclos{p_end}

{pstd}
For a problem or a question, write to {browse "mailto:aabd@ecn.ulaval.ca":Abdelkrim Araar}.{p_end}
