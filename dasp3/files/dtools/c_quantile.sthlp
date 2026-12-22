{smcl}
{* December 2026}{...}
{hline}
{hi:DASP 3.10 : Distributive Analysis Stata Package}{right:{bf:PEP}}
help for {hi:c_quantile }{right:Dialog box:  {bf:{dialog c_quantile}}}
{hline}

{title:Quantile curves}

{p 8 12}{cmd:c_quantile}  {it:varlist}{cmd:,} [ {cmd:HSize(}{it:varname}{cmd:)} {cmd:HGroup(}{it:varname}{cmd:)} {cmd:MIN(}{it:real}{cmd:)} {cmd:MAX(}{it:real}{cmd:)}
{cmd:PARTition(}{it:string}{cmd:)} {cmd:TYPE(}{it:string}{cmd:)} {cmd:DCI(}{it:string}{cmd:)} {cmd:LEVEL(}{it:real}{cmd:)} {cmd:CONF(}{it:string}{cmd:)} {cmd:DIF(}{it:string}{cmd:)}
{cmd:GCOL(}{it:string}{cmd:)} {cmd:LRES(}{it:int}{cmd:)} {cmd:DEC(}{it:int}{cmd:)} {cmd:SRES(}{it:string}{cmd:)} {cmd:DGRA(}{it:int}{cmd:)} {cmd:SGRA(}{it:string}{cmd:)} {cmd:EGRA(}{it:string}{cmd:)}
] {p_end}

{syntab :Y-Axis, X-Axis, Title, Caption, Legend, Overall}
{synopt :{it:{help twoway_options}}}any of the options documented in 
{bind:{bf:[G]} {it:twoway_options}}{p_end}
{synoptline}

{title:Version} 15.0 and higher.

{title:Description}

{p}{cmd:c_quantile} draws the quantile curve Q(p) of one or several variables, or of one variable for each group: a share p of the population has a value of Q(p) or less. Q(0.5) is the median. It is
the inverse of the cumulative distribution function: see {help cdf}. {p_end}

{p}Between two observations, the quantile is computed on a straight line; the curve starts at 0 when min() is 0. The standard error of a quantile is that of the share of the population below it,
divided by the density at the quantile. {p_end}


{title:Options}

{p 0 4} {cmdab:hsize}    The size of the household, to count persons and not households. The sampling weight comes from {help svyset}. {p_end}

{p 0 4} {cmdab:hgroup}    A variable of groups: one curve for each group, with the first variable only. {p_end}

{p 0 4} {cmdab:min}    The lowest percentile of the curve, between 0 and 1: 0 by default. {p_end}

{p 0 4} {cmdab:max}    The highest percentile of the curve, between 0 and 1: 1 by default. With max(0.95), the few highest values do not flatten the curve. {p_end}

{p 0 4} {cmdab:partition}    The number of intervals between min() and max(): 100 by default, so 101 points. Write a larger number for more points, for example partition(500), or partition(all): every
point of the data. With the confidence intervals, write a number. {p_end}

{p 0 4} {cmdab:type}    Select "nor" for the quantiles divided by the mean, "abs" for the quantiles minus the mean. {p_end}

{p 0 4} {cmdab:dci}    Select "yes" to draw the curves with their confidence intervals. {p_end}

{p 0 4} {cmdab:level}    The confidence level, in percent: 95 by default. {p_end}

{p 0 4} {cmdab:conf}    The type of the confidence interval: "ts" (two-sided, the default), "lb" (lower bound) or "ub" (upper bound). {p_end}

{p 0 4} {cmdab:dif}    Select "c1" to draw each curve minus the first one. {p_end}

{p 0 4} {cmdab:gcol}    The colours of the curves: vivid (the default), soft or gray, and an intensity from 1 to 100, for example gcol(gray). The options of Stata lcolor(), lpattern() and lwidth()
change the lines one by one, in the order of the legend. {p_end}

{p 0 4} {cmdab:lres}    If option "1" is selected, the points of the curves are shown in a table. Use partition() for a short table, for example partition(10). {p_end}

{p 0 4} {cmdab:dec}    The number of decimals in the table of lres(1). {p_end}

{p 0 4} {cmdab:sres}    To save the points of the curves in a Stata file, give the name of this file. The variables have labels: the points, then one variable for each curve. {p_end}

{p 0 4} {cmdab:dgra}    If option "0" is selected, the graph is not displayed. {p_end}

{p 0 4} {cmdab:sgra}    To save the graph in the format of Stata (*.gph), give the name of the file. {p_end}

{p 0 4} {cmdab:egra}    To export the graph in another format, give the name of the file with its extension, for example fig.png, fig.pdf or fig.emf. {p_end}


{title:Examples}

{p 4 4 2}Each example runs by a click on the blue links under it: in the Command window, or in the dialog box filled with the same options.{p_end}

{p 0 4}{cmd:Example 1:}  The quantile curves of the two areas, at all the points.{p_end}

sysuse bkf94I, clear
c_quantile exppc, hsize(size) hgroup(zone) max(0.95) partition(all)

{txt}      ({stata "dasp_examples ex_c_quantile_01"    :example 1: click to run in command window})
{txt}      ({stata "dasp_examples ex_c_quantile_db_01" :example 1: click to run in dialog box})


{p 0 4}{cmd:Example 2:}  The same, normalised by the mean.{p_end}

sysuse bkf94I, clear
c_quantile exppc, hsize(size) hgroup(zone) max(0.95) type(nor)

{txt}      ({stata "dasp_examples ex_c_quantile_02"    :example 2: click to run in command window})
{txt}      ({stata "dasp_examples ex_c_quantile_db_02" :example 2: click to run in dialog box})


{p 0 4}{cmd:Example 3:}  The same, with confidence intervals.{p_end}

sysuse bkf94I, clear
c_quantile exppc, hsize(size) hgroup(zone) max(0.95) dci(yes)

{txt}      ({stata "dasp_examples ex_c_quantile_03"    :example 3: click to run in command window})
{txt}      ({stata "dasp_examples ex_c_quantile_db_03" :example 3: click to run in dialog box})

{title:Authors}
Abdelkrim Araar
Jean-Yves Duclos


{title:Contact}
If you note any problems, please contact {bf:Abdelkrim Araar:} {browse "mailto:aabd@ecn.ulaval.ca"}
