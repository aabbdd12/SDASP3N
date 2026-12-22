{smcl}
{* December 2026}{...}
{hline}
{hi:DASP 3.10 : Distributive Analysis Stata Package}{right:{bf:PEP}}
help for {hi:cdf }{right:Dialog box:  {bf:{dialog cdf}}}
{hline}

{title:Cumulative distribution function}

{p 8 12}{cmd:cdf}  {it:varlist}{cmd:,} [ {cmd:HSize(}{it:varname}{cmd:)} {cmd:HGroup(}{it:varname}{cmd:)} {cmd:MIN(}{it:real}{cmd:)} {cmd:MAX(}{it:real}{cmd:)} {cmd:PARTition(}{it:string}{cmd:)}
{cmd:DCI(}{it:string}{cmd:)} {cmd:LEVEL(}{it:real}{cmd:)} {cmd:CONF(}{it:string}{cmd:)} {cmd:DIF(}{it:string}{cmd:)} {cmd:GCOL(}{it:string}{cmd:)} {cmd:LRES(}{it:int}{cmd:)} {cmd:DEC(}{it:int}{cmd:)}
{cmd:SRES(}{it:string}{cmd:)} {cmd:DGRA(}{it:int}{cmd:)} {cmd:SGRA(}{it:string}{cmd:)} {cmd:EGRA(}{it:string}{cmd:)} ] {p_end}

{syntab :Y-Axis, X-Axis, Title, Caption, Legend, Overall}
{synopt :{it:{help twoway_options}}}any of the options documented in 
{bind:{bf:[G]} {it:twoway_options}}{p_end}
{synoptline}

{title:Version} 15.0 and higher.

{title:Description}

{p}{cmd:cdf} draws the cumulative distribution function of one or several variables, or of one variable for each group: F(y) is the share of the population with a value lower than y, or equal to y. {p_end}

{p}At a poverty line, F(z) is the poverty headcount. {p_end}


{title:Options}

{p 0 4} {cmdab:hsize}    The size of the household, to count persons and not households. The sampling weight comes from {help svyset}. {p_end}

{p 0 4} {cmdab:hgroup}    A variable of groups: one curve for each group, with the first variable only. {p_end}

{p 0 4} {cmdab:min}    The lowest value of the horizontal axis: by default, 0, or the lowest value of the variable when it is negative. {p_end}

{p 0 4} {cmdab:max}    The highest value of the horizontal axis: by default, the 95th percentile of the variable, a round number. {p_end}

{p 0 4} {cmdab:partition}    The number of intervals between min() and max(): 100 by default, so 101 points. Write a larger number for more points, for example partition(500), or partition(all): every
point of the data. With the confidence intervals, write a number. {p_end}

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

{p 0 4}{cmd:Example 1:}  The distribution functions of the expenditure per person and per adult equivalent.{p_end}

sysuse bkf94I, clear
cdf exppc expeq, hsize(size)

{txt}      ({stata "dasp_examples ex_cdf_01"    :example 1: click to run in command window})
{txt}      ({stata "dasp_examples ex_cdf_db_01" :example 1: click to run in dialog box})


{p 0 4}{cmd:Example 2:}  The distribution functions of the two areas, at all the points.{p_end}

sysuse bkf94I, clear
cdf exppc, hsize(size) hgroup(zone) max(200000) partition(all)

{txt}      ({stata "dasp_examples ex_cdf_02"    :example 2: click to run in command window})
{txt}      ({stata "dasp_examples ex_cdf_db_02" :example 2: click to run in dialog box})


{p 0 4}{cmd:Example 3:}  The same, with confidence intervals.{p_end}

sysuse bkf94I, clear
cdf exppc, hsize(size) hgroup(zone) max(200000) dci(yes)

{txt}      ({stata "dasp_examples ex_cdf_03"    :example 3: click to run in command window})
{txt}      ({stata "dasp_examples ex_cdf_db_03" :example 3: click to run in dialog box})

{title:Authors}
Abdelkrim Araar
Jean-Yves Duclos


{title:Contact}
If you note any problems, please contact {bf:Abdelkrim Araar:} {browse "mailto:aabd@ecn.ulaval.ca"}
