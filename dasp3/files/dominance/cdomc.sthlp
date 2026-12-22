{smcl}
{* December 2026}{...}
{hline}
{hi:DASP 3.10 : Distributive Analysis Stata Package}{right:{bf:PEP}}
help for {hi:cdomc }{right:Dialog box:  {bf:{dialog cdomc}}}
{hline}

{title:Consumption dominance curves}

{p 8 12}{cmd:cdomc}  {it:varlist}{cmd:,} {cmd:INC(}{it:varname}{cmd:)} [ {cmd:HSize(}{it:varname}{cmd:)} {cmd:HGroup(}{it:varname}{cmd:)} {cmd:ORDER(}{it:real}{cmd:)} {cmd:PLINE(}{it:real}{cmd:)}
{cmd:PRC(}{it:real}{cmd:)} {cmd:CNOR(}{it:string}{cmd:)} {cmd:FNOR(}{it:string}{cmd:)} {cmd:DIF(}{it:string}{cmd:)} {cmd:DSTE(}{it:int}{cmd:)} {cmd:PARTition(}{it:string}{cmd:)}
{cmd:DCI(}{it:string}{cmd:)} {cmd:LEVEL(}{it:real}{cmd:)} {cmd:CONF(}{it:string}{cmd:)} {cmd:POP(}{it:string}{cmd:)} {cmd:MIN(}{it:real}{cmd:)} {cmd:MAX(}{it:real}{cmd:)} {cmd:GCOL(}{it:string}{cmd:)}
{cmd:LRES(}{it:int}{cmd:)} {cmd:DEC(}{it:int}{cmd:)} {cmd:SRES(}{it:string}{cmd:)} {cmd:DGRA(}{it:int}{cmd:)} {cmd:SGRA(}{it:string}{cmd:)} {cmd:EGRA(}{it:string}{cmd:)} ] {p_end}

{syntab :Y-Axis, X-Axis, Title, Caption, Legend, Overall}
{synopt :{it:{help twoway_options}}}any of the options documented in 
{bind:{bf:[G]} {it:twoway_options}}{p_end}
{synoptline}

{title:Version} 15.0 and higher.

{title:Description}

{p}{cmd:cdomc} estimates the impact on poverty of a higher price of a good: the consumption dominance curve CD(z). {it:varlist} is the list of the components of consumption, by person or by household,
in the same unit as the variable of welfare. {p_end}

{p}x is the component, y the variable of welfare, z the poverty line, w the weight (the sampling weight times the size): {p_end}

{p 4 8}{inp:order 1:          CD(z) = E[x | y = z] f(z)        the consumption of the persons at the line, times the density of y at z}{p_end}
{p 4 8}{inp:order s >= 2:     CD(z) = (alpha/z) sum w ((z-y)/z)^(alpha-1) I(y<z) x / sum w        alpha = s - 1}{p_end}

{p}The estimate is multiplied by prc()/100: it is the change of the index of poverty FGT (alpha = s - 1) when the price rises by prc() percent. With cnor(yes), it is divided by the mean of the
component: the goods are then compared for the same total amount paid by the consumers. {p_end}

{p}With pline(), a table for this line; with min() and max(), the curves over this range of lines. {p_end}


{title:Options}

{p 0 4} {cmdab:inc}    The variable of welfare, compared with the poverty line. This option is required. {p_end}

{p 0 4} {cmdab:order}    The order of dominance s: 1 (the default), 2 or more. {p_end}

{p 0 4} {cmdab:pline}    The poverty line of the table. {p_end}

{p 0 4} {cmdab:prc}    The change of the price, in percent: 1 by default. {p_end}

{p 0 4} {cmdab:cnor}    Select "yes" to divide the curve by the mean of the component. {p_end}

{p 0 4} {cmdab:fnor}    Select "no" for an index of poverty that is not normalised by the line. {p_end}

{p 0 4} {cmdab:dif}    Select "c1" to draw each curve minus the first one. {p_end}

{p 0 4} {cmdab:dste}    Select "0" to leave out the standard errors of the table of the groups. {p_end}

{p 0 4} {cmdab:hsize}    Household size. For example, to compute inequality at the individual level, one will want to weight household-level observations by household size (in addition to sampling
weights, best set in survey design). {p_end}

{p 0 4} {cmdab:hgroup}    A variable of groups: one row or one curve for each group, with the first component only. Without cnor(yes), the values of the groups add up to that of the population. {p_end}

{p 0 4} {cmdab:pop}    With hgroup(), select "no" to leave out the curve of the population. {p_end}

{p 0 4} {cmdab:ethic}    The households with the same value of the ranking variable. By default, they keep the order of the data. With ethic(balanced), they receive the same rank: the share of the
population with a lower value, plus half of the share of the population with this value. They share their ethical weights: the result does not depend on the order of the data. {p_end}

{p 0 4} {cmdab:dci}    Select "yes" to draw the curves with their confidence intervals. {p_end}

{p 0 4} {cmdab:level}    The confidence level, in percent: 95 by default. {p_end}

{p 0 4} {cmdab:conf}    The type of the confidence interval: "ts" (two-sided, the default), "lb" (lower bound) or "ub" (upper bound). {p_end}

{p 0 4} {cmdab:min}    The lowest poverty line of the curves: 0 by default. {p_end}

{p 0 4} {cmdab:max}    The highest poverty line of the curves. With this option, the curves are drawn. {p_end}

{p 0 4} {cmdab:partition}    The points where the curves are computed. By default, partition(100): 100 intervals of the same width, so 101 points between min() and max(). In the dialog box, a range
given in the tab X axis goes to the minimum and the maximum of the tab Main. Another number gives another precision. {p_end}

{p 0 4} {cmdab:gcol}    The colours of the curves: vivid (the default), soft or gray, and an intensity from 1 to 100, for example gcol(gray). The options of Stata lcolor(), lpattern() and lwidth()
change the lines one by one, in the order of the legend. {p_end}

{p 0 4} {cmdab:lres}    If option "1" is selected, the points of the curves are shown in a table. Use partition() for a short table, for example partition(10). {p_end}

{p 0 4} {cmdab:dec}    The number of decimals in the table of lres(1): 4 by default. {p_end}

{p 0 4} {cmdab:sres}    To save the points of the curves in a Stata file, give the name of this file. The variables have labels: the percentiles, then one variable for each curve. {p_end}

{p 0 4} {cmdab:dgra}    If option "0" is selected, the graph is not displayed. {p_end}

{p 0 4} {cmdab:sgra}    To save the graph in the format of Stata (*.gph), give the name of the file. {p_end}

{p 0 4} {cmdab:egra}    To export the graph in another format, give the name of the file with its extension, for example fig.png, fig.pdf or fig.emf. {p_end}


{title:Examples}

{p 4 4 2}Each example runs by a click on the blue links under it: in the Command window, or in the dialog box filled with the same options.{p_end}

{p 0 4}{cmd:Example 1:}  The consumption dominance curves of food and housing, at the line of 262 dollars.{p_end}

sysuse Namibia_2004, clear
cdomc hcons1 hcons3, inc(apci) hsize(hsize) order(2) pline(262)

{txt}      ({stata "dasp_examples ex_cdomc_01"    :example 1: click to run in command window})
{txt}      ({stata "dasp_examples ex_cdomc_db_01" :example 1: click to run in dialog box})


{p 0 4}{cmd:Example 2:}  The curves, normalised by the line, from 0 to 1,000 dollars.{p_end}

sysuse Namibia_2004, clear
cdomc hcons1 hcons3, inc(apci) hsize(hsize) order(2) min(0) max(1000) cnor(yes)

{txt}      ({stata "dasp_examples ex_cdomc_02"    :example 2: click to run in command window})
{txt}      ({stata "dasp_examples ex_cdomc_db_02" :example 2: click to run in dialog box})


{p 0 4}{cmd:Example 3:}  The same, with confidence intervals.{p_end}

sysuse Namibia_2004, clear
cdomc hcons1 hcons3, inc(apci) hsize(hsize) order(2) min(0) max(1000) cnor(yes) dci(yes)

{txt}      ({stata "dasp_examples ex_cdomc_03"    :example 3: click to run in command window})
{txt}      ({stata "dasp_examples ex_cdomc_db_03" :example 3: click to run in dialog box})

{title:Authors}
Abdelkrim Araar
Jean-Yves Duclos


{title:Contact}
If you note any problems, please contact {bf:Abdelkrim Araar:} {browse "mailto:aabd@ecn.ulaval.ca"}
