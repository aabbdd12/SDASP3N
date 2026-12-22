{smcl}
{* 22dec2026}{...}
{hline}
{hi:DASP 3.10: Distributive Analysis Stata Package}{right:{bf:PEP}}
help for {hi:cprog}{right:Dialog box: {bf:{dialog cprog}}}
{hline}

{title:Title}

{p2colset 5 11 13 2}{...}
{p2col:{bf:cprog} {hline 2}}Progressivity curves of taxes or transfers{p_end}
{p2colreset}{...}


{marker syntax}{...}
{title:Syntax}

{p 8 11 2}
{cmd:cprog} {varlist}{cmd:,} {opth rank(varname)} [{it:options}]

{p 4 4 2}
{it:varlist} is the list of the components: taxes or transfers, per person, in the same unit as the gross income.{p_end}

{synoptset 26 tabbed}{...}
{synopthdr}
{synoptline}
{syntab:The households}
{p2coldent:* {opth rank(varname)}}the gross income, which ranks the households{p_end}
{synopt:{opth hs:ize(varname)}}size of the household; the results then count persons{p_end}
{synopt:{opth hg:roup(varname)}}one curve for each group, with one component{p_end}
{synopt:{opt pop(yes)}}with {cmd:hgroup()}: the curve of the population too{p_end}
{synopt:{opt ethic(balanced)}}the same rank for equal values of the gross income{p_end}

{syntab:The curves}
{synopt:{opt type(t|b)}}taxes, or transfers; default {cmd:t}{p_end}
{synopt:{opt appr(tr|ir)}}tax redistribution, or income redistribution; default {cmd:tr}{p_end}
{synopt:{opt min(#)} {opt max(#)}}the percentiles, between 0 and 1; default 0 and 1{p_end}
{synopt:{opt partition(#|all)}}the number of intervals, or every point of the data; default 100{p_end}
{synopt:{opt dci(yes)}}the curves with their confidence intervals{p_end}
{synopt:{opt level(#)}}the level of confidence; default 95{p_end}
{synopt:{opt conf(ts|lb|ub)}}a two-sided interval, or one bound; default {cmd:ts}{p_end}
{synopt:{opt xval(numlist)}}the curves at these values of p, in a table; no graph{p_end}
{synopt:{opt lres(1)}}list the points of the curves{p_end}
{synopt:{opt dec(#)}}the decimals of this list{p_end}
{synopt:{opt sres(filename)}}save the points in a file{p_end}
{synopt:{opt dgra(0)}}without the graph{p_end}
{synopt:{opt sgra(filename)}}save the graph{p_end}
{synopt:{opt egra(filename)}}export the graph as an image{p_end}
{synoptline}
{p 4 6 2}* This option is required.{p_end}
{p 4 6 2}The sampling weight comes from {help svyset}.{p_end}


{marker description}{...}
{title:Description}

{pstd}
An index is a mean over the whole population. A tax can be progressive on average, and still take too much from the poorest. The
progressivity curve of {cmd:cprog} shows the result at each rank p of the population: the distance between the Lorenz curve of
the gross income and the concentration curve of the tax, or of the transfer. Above 0, the component is progressive up to this
rank.{p_end}

{pstd}
Section 11.2 of the {browse "https://aabbdd12.github.io/SDASP3N/manual/DASP_MANUAL_V310.pdf#page=247":DASP 3.10 manual} gives the method and the examples.{p_end}

{marker options}{...}
{title:Options}

{dlgtab:The households}

{phang}
{opth rank(varname)} is the gross income, which ranks the households. It is required.{p_end}

{phang}
{opth hsize(varname)} is the size of the household. The results then count persons, not households.{p_end}

{phang}
{opth hgroup(varname)} gives one curve for each group, with one component only; {opt pop(yes)} adds the curve of the
population.{p_end}

{phang}
{opt ethic(balanced)}: the households with the same gross income receive the same rank. By default, they keep the
order of the data.{p_end}

{dlgtab:The curves}

{phang}
{opt type(t|b)}: the components are taxes, {cmd:t}, the default, or transfers, {cmd:b}.{p_end}

{phang}
{opt appr(tr|ir)}: {cmd:tr}, the default, compares the shares (tax redistribution); {cmd:ir} compares the incomes
after the component (income redistribution), so that a larger component has a higher curve.{p_end}

{phang}
{opt min(#)} and {opt max(#)} give the range of the percentiles p: 0 and 1 by default. {opt partition(#)} is the number of
intervals, 100 by default, so 101 points; {cmd:partition(all)} goes through every observation (with confidence intervals, a
number).{p_end}

{phang}
{opt dci(yes)} draws the curves with their confidence intervals.{p_end}

{phang}
{opt level(#)} is the level of confidence, 95 by default, and {opt conf(ts|lb|ub)} the interval: two-sided, the default,
or one bound only.{p_end}

{phang}
{opt xval(numlist)} gives the curves at these values of p, for example {cmd:xval(0.3 0.5)}, in a table with their standard
errors, t, P>|t| and the confidence interval, and no graph: one table for each value.{p_end}

{phang}
{opt lres(1)} lists the points of the curves, with {opt dec(#)} decimals; {opt sres(filename)} saves them in a Stata file.
{opt dgra(0)} gives the points without the graph.{p_end}

{phang}
{opt sgra(filename)} saves the graph in the Stata format (*.gph); {opt egra(filename)} exports it (*.png, *.pdf, *.emf...).
The options of {help twoway_options} are accepted, for example {cmd:title()}, and the colours of the lines in the order of the
legend, {cmd:lcolor()}, {cmd:lpattern()} and {cmd:lwidth()}.{p_end}


{marker formula}{...}
{title:How it is calculated}

{pstd}
Let L(p) be the Lorenz curve of the gross income X. The other curves are concentration curves C(p; ·), with the ranks of X. For
a tax T and a transfer B, the curves are:{p_end}

      appr(tr):   L(p) − C(p; T)          C(p; B) − L(p)
      appr(ir):   C(p; X−T) − L(p)        C(p; X+B) − L(p)

{pstd}
The area between the curve and 0 is half of the index of {help iprog}: the index of Kakwani with {cmd:tr}, the index of Reynolds and
Smolensky with {cmd:ir}. For one tax, the curve {cmd:ir} is the curve {cmd:tr} multiplied by a constant, μ(T)/[μ(X) − μ(T)]: the two
agree on the sign. The standard error at each point comes from the difference itself: the two curves use the same
households.{p_end}

{marker remarks}{...}
{title:Remarks}

{pstd}
The sampling design comes from {help svyset}: the weight, the strata and the primary sampling units. Without {cmd:svyset},
each observation has the same weight and the sample is a simple random sample.{p_end}

{pstd}
An observation with a missing value in a component, in {cmd:rank()}, in {cmd:hsize()} or in {cmd:hgroup()} is left out, with a message that gives the number of observations
left out.{p_end}


{marker results}{...}
{title:Stored results}

{p 0 4} r(points), r(min), r(max): the number of points of the curves, the lowest and the highest percentile. {p_end}

{p 0 4} With xval(): r(est), r(se), r(lb), r(ub), matrices with one row for each curve and one column for each value: the estimates, their standard errors and the bounds of their confidence intervals; r(xval), the values. {p_end}

{pstd}
With {cmd:xval()} and the standard errors, {cmd:cprog} also stores the estimates of its table in {cmd:e()}, as the indices do: {cmd:e(b)}, {cmd:e(se)} and {cmd:e(table)} (the rows b, se, t, pvalue,
ll, ul, df and crit), one column for each curve and each value; with several values, each value is an equation, named by the value (p = 0.5 gives p_0_5:). Also {cmd:e(xval)}, the values, and
{cmd:e(df_r)}, {cmd:e(level)}, {cmd:e(conf)}, {cmd:e(cmd)}, {cmd:e(title)}. Without {cmd:xval()}, {cmd:cprog} leaves {cmd:e()} as it was: the estimates of a regression, for example, stay.{p_end}

{marker examples}{...}
{title:Examples}

{p 4 4 2}Each example runs by a click on the blue links under it: in the Command window, or in the dialog box filled with the same options.{p_end}

{p 0 4}{cmd:Example 1:}  The progressivity curve of the tax.{p_end}

sysuse can6, clear
cprog T, rank(X)

{txt}      (Example 1: {stata "dasp_examples ex_cprog_01":Run in Command Window} || {stata "dasp_examples ex_cprog_db_01":Run in Dialog Box})


{p 0 4}{cmd:Example 2:}  The same, with a confidence interval.{p_end}

sysuse can6, clear
cprog T, rank(X) dci(yes)

{txt}      (Example 2: {stata "dasp_examples ex_cprog_02":Run in Command Window} || {stata "dasp_examples ex_cprog_db_02":Run in Dialog Box})


{p 0 4}{cmd:Example 3:}  The progressivity curves of the three transfers.{p_end}

sysuse can6, clear
cprog B1 B2 B3, rank(X) type(b)

{txt}      (Example 3: {stata "dasp_examples ex_cprog_03":Run in Command Window} || {stata "dasp_examples ex_cprog_db_03":Run in Dialog Box})


{p 0 4}{cmd:Example 4:}  The same, with the curves of the approach of the income, at all the points.{p_end}

sysuse can6, clear
cprog B1 B2 B3, rank(X) type(b) appr(ir) partition(all)

{txt}      (Example 4: {stata "dasp_examples ex_cprog_04":Run in Command Window} || {stata "dasp_examples ex_cprog_db_04":Run in Dialog Box})


{p 0 4}{cmd:Example 5:}  The points of the curve in a table, without a graph.{p_end}

sysuse can6, clear
cprog T, rank(X) dgra(0) lres(1) partition(10)

{txt}      (Example 5: {stata "dasp_examples ex_cprog_05":Run in Command Window} || {stata "dasp_examples ex_cprog_db_05":Run in Dialog Box})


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
