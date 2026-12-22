{smcl}
{* December 2026}{...}
{hline}
{hi:DASP 3.10 : Distributive Analysis Stata Package}{right:{bf:PEP}}
help for {hi:cprog }{right:Dialog box:  {bf:{dialog cprog}}}
{hline}

{title:Progressivity curves of taxes or of transfers}

{p 8 12}{cmd:cprog}  {it:varlist}{cmd:,} {cmd:RANK(}{it:varname}{cmd:)} [ {cmd:TYPE(}{it:string}{cmd:)} {cmd:APPR(}{it:string}{cmd:)} {cmd:HSize(}{it:varname}{cmd:)} {cmd:HGroup(}{it:varname}{cmd:)}
{cmd:PARTition(}{it:string}{cmd:)} {cmd:DCI(}{it:string}{cmd:)} {cmd:LEVEL(}{it:real}{cmd:)} {cmd:CONF(}{it:string}{cmd:)} {cmd:POP(}{it:string}{cmd:)} {cmd:XVAL(}{it:numlist}{cmd:)} {cmd:ETHIC(}{it:string}{cmd:)}
{cmd:MIN(}{it:real}{cmd:)} {cmd:MAX(}{it:real}{cmd:)} {cmd:GCOL(}{it:string}{cmd:)} {cmd:LRES(}{it:int}{cmd:)} {cmd:DEC(}{it:int}{cmd:)} {cmd:SRES(}{it:string}{cmd:)} {cmd:DGRA(}{it:int}{cmd:)}
{cmd:SGRA(}{it:string}{cmd:)} {cmd:EGRA(}{it:string}{cmd:)} ] {p_end}

{syntab :Y-Axis, X-Axis, Title, Caption, Legend, Overall}
{synopt :{it:{help twoway_options}}}any of the options documented in 
{bind:{bf:[G]} {it:twoway_options}}{p_end}
{synoptline}

{title:Version} 15.0 and higher.

{title:Description}

{p}{cmd:cprog} draws the progressivity curves of taxes or of transfers. {it:varlist} is the list of the taxes, or of the transfers. Where the curve is above 0, the component is progressive at this
percentile; above 0 for all the percentiles, it is progressive whatever the weights given to the households. {p_end}

{p}X is the gross income, L(p) its Lorenz curve and C(p) the concentration curves, with the ranks of X. {p_end}

{p}Approach tr, tax redistribution: {p_end}

{p 4 8}{inp:tax T:        L_X(p) - C_T(p)}{p_end}
{p 4 8}{inp:transfer B:   C_B(p) - L_X(p)}{p_end}

{p}Approach ir, income redistribution: {p_end}

{p 4 8}{inp:tax T:        C_X-T(p) - L_X(p)}{p_end}
{p 4 8}{inp:transfer B:   C_X+B(p) - L_X(p)}{p_end}

{p}Twice the area under a curve is the index of {help iprog}: Kakwani with tr, Reynolds-Smolensky with ir. {p_end}


{title:Options}

{p 0 4} {cmdab:rank}    The gross income (X), which ranks the households. This option is required. {p_end}

{p 0 4} {cmdab:type}    By default, "t": the components are taxes. Select "b" for transfers (benefits). {p_end}

{p 0 4} {cmdab:appr}    By default, "tr": tax redistribution, the shares of the component are compared with the shares of the gross income. Select "ir" for income redistribution: the shares of the
income after the tax or the transfer are compared with the shares of the gross income, so that the size of the component counts too. {p_end}

{p 0 4} {cmdab:hsize}    Household size. For example, to compute inequality at the individual level, one will want to weight household-level observations by household size (in addition to sampling
weights, best set in survey design). {p_end}

{p 0 4} {cmdab:hgroup}    A variable of groups: one curve for each group. {p_end}

{p 0 4} {cmdab:pop}    With hgroup(), select "yes" to add the curve of the population, in black, with or without the confidence intervals. {p_end}

{p 0 4} {cmdab:ethic}    The households with the same value of the ranking variable. By default, they keep the order of the data. With ethic(balanced), they receive the same rank: the share of the
population with a lower value, plus half of the share of the population with this value. They share their ethical weights: the result does not depend on the order of the data. {p_end}

{p 0 4} {cmdab:dci}    Select "yes" to draw the curves with their confidence intervals. {p_end}

{p 0 4} {cmdab:level}    The confidence level, in percent: 95 by default. {p_end}

{p 0 4} {cmdab:conf}    The type of the confidence interval: "ts" (two-sided, the default), "lb" (lower bound) or "ub" (upper bound). {p_end}

{p 0 4} {cmdab:xval}    The curves at given values of p, between 0 and 1, for example xval(0.3 0.5): one table for each value, with the estimate, its standard error, t, P>|t| and the confidence interval of level() and conf(). No graph is drawn. With hgroup() and pop(yes), the last row of each table is the population. lres(), sres(), sgra() and egra() are for the curves: not with xval(). In the dialog box: Estimates, Values at given points (a table). {p_end}

{p 0 4} {cmdab:min}    The lowest percentile of the curve, between 0 and 1. By default, 0. {p_end}

{p 0 4} {cmdab:max}    The highest percentile of the curve, between 0 and 1. By default, 1. {p_end}

{p 0 4} {cmdab:partition}    The points where the curves are computed. By default, partition(100): 100 intervals of the same width, so 101 points between min() and max(). In the dialog box, a range
given in the tab X axis goes to the minimum and the maximum of the tab Main. Another number gives another precision. partition(all): every point of the data, so the exact curve; it is for the curves
without confidence intervals. {p_end}

{p 0 4} {cmdab:gcol}    The colours of the curves: vivid (the default), soft or gray, and an intensity from 1 to 100, for example gcol(gray). The options of Stata lcolor(), lpattern() and lwidth()
change the lines one by one, in the order of the legend. {p_end}

{p 0 4} {cmdab:lres}    If option "1" is selected, the points of the curves are shown in a table. Use partition() for a short table, for example partition(10). {p_end}

{p 0 4} {cmdab:dec}    The number of decimals in the table of lres(1): 4 by default. {p_end}

{p 0 4} {cmdab:sres}    To save the points of the curves in a Stata file, give the name of this file. The variables have labels: the percentiles, then one variable for each curve. {p_end}

{p 0 4} {cmdab:dgra}    If option "0" is selected, the graph is not displayed. {p_end}

{p 0 4} {cmdab:sgra}    To save the graph in the format of Stata (*.gph), give the name of the file. {p_end}

{p 0 4} {cmdab:egra}    To export the graph in another format, give the name of the file with its extension, for example fig.png, fig.pdf or fig.emf. {p_end}


{title:Stored results}

{p 0 4} r(points), r(min), r(max): the number of points of the curves, the lowest and the highest percentile. {p_end}

{p 0 4} With xval(): r(est), r(se), r(lb), r(ub), matrices with one row for each curve and one column for each value: the estimates, their standard errors and the bounds of their confidence intervals; r(xval), the values. {p_end}

{pstd}
With {cmd:xval()} and the standard errors, {cmd:cprog} also stores the estimates of its table in {cmd:e()}, as the indices do: {cmd:e(b)}, {cmd:e(se)} and {cmd:e(table)} (the rows b, se, t, pvalue, ll, ul, df and crit), one column for each curve and each value; with several values, each value is an equation, named by the value (p = 0.5 gives p_0_5:). Also {cmd:e(xval)}, the values, and {cmd:e(df_r)}, {cmd:e(level)}, {cmd:e(conf)}, {cmd:e(cmd)}, {cmd:e(title)}. Without {cmd:xval()}, {cmd:cprog} leaves {cmd:e()} as it was: the estimates of a regression, for example, stay.{p_end}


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

{title:Authors}
Abdelkrim Araar
Jean-Yves Duclos


{title:Contact}
If you note any problems, please contact {bf:Abdelkrim Araar:} {browse "mailto:aabd@ecn.ulaval.ca"}
