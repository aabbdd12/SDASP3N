{smcl}
{* December 2026}{...}
{hline}
{hi:DASP 3.10 : Distributive Analysis Stata Package}{right:{bf:PEP}}
help for {hi:imean }{right:Dialog box:  {bf:{dialog imean}}}
{hline}

{title:Mean}

{p 8 12}{cmd:imean}  {it:varlist}{cmd:,} [ {cmd:HSize(}{it:varname}{cmd:)} {cmd:HGroup(}{it:varlist}{cmd:)} {cmd:LEVEL(}{it:real}{cmd:)} {cmd:CONF(}{it:string}{cmd:)} {cmd:DEC(}{it:int}{cmd:)}
{cmd:DGRA(}{it:int}{cmd:)} {cmd:SGRA(}{it:string}{cmd:)} {cmd:EGRA(}{it:string}{cmd:)} {cmd:SRES(}{it:string}{cmd:)} {cmd:GCOL(}{it:string}{cmd:)} ] {p_end}

{title:Version} 15.0 and higher.

{title:Description}

{p}{cmd:imean} estimates the mean of one or several variables, or the mean of one variable for each group of the population. The mean is a ratio of two totals: the sum of w*y over the sum of w, where
the weight w is the sampling weight times the size of the household. The standard error is that of {help svy: ratio}, for the sampling design. {p_end}

{p}The results are kept in e(est) and e(std), with one row for each variable, or for each group and the population. {p_end}


{title:Options}

{p 0 4} {cmdab:hsize}    The size of the household, to count persons and not households. The sampling weight comes from {help svyset}. {p_end}

{p 0 4} {cmdab:hgroup}    One or several variables of groups: one row for each group, and the population. The means are those of the first variable of varlist. {p_end}

{p 0 4} {cmdab:level}    The confidence level, in percent: 95 by default. {p_end}

{p 0 4} {cmdab:conf}    The type of the confidence interval: "ts" (two-sided, the default), "lb" (lower bound) or "ub" (upper bound). {p_end}

{p 0 4} {cmdab:dec}    The number of decimals in the table: by default, 4, or 2 for large numbers. {p_end}

{p 0 4} {cmdab:dgra}    The graph of the estimates: 1, points with their confidence intervals; 2, horizontal bars; 3, vertical bars. By default, no graph. The option {cmd:interval} draws the
confidence intervals on the bars; {cmd:keeporder} keeps the order of the groups. {p_end}

{p 0 4} {cmdab:sgra}    To save the graph in the format of Stata (*.gph), give the name of the file. {p_end}

{p 0 4} {cmdab:egra}    To export the graph in another format, give the name of the file with its extension, for example fig.png, fig.pdf or fig.emf. {p_end}

{p 0 4} {cmdab:sres}    To save the estimates in a Stata file, give its name; the command {help indgraph} draws several files in one graph. {p_end}

{p 0 4} {cmdab:gcol}    The colours: soft (the default), vivid or gray, and an intensity from 1 to 100, for example gcol(gray 80). {p_end}


{title:Examples}

{p 4 4 2}Each example runs by a click on the blue links under it: in the Command window, or in the dialog box filled with the same options.{p_end}

{p 0 4}{cmd:Example 1:}  The means of two variables.{p_end}

sysuse bkf94I, clear
imean exppc expeq, hsize(size)

{txt}      ({stata "dasp_examples ex_imean_01"    :example 1: click to run in command window})
{txt}      ({stata "dasp_examples ex_imean_db_01" :example 1: click to run in dialog box})


{p 0 4}{cmd:Example 2:}  The mean by area and by socio-economic group.{p_end}

sysuse bkf94I, clear
imean exppc, hsize(size) hgroup(zone gse)

{txt}      ({stata "dasp_examples ex_imean_02"    :example 2: click to run in command window})
{txt}      ({stata "dasp_examples ex_imean_db_02" :example 2: click to run in dialog box})


{p 0 4}{cmd:Example 3:}  The means of the socio-economic groups, with a graph.{p_end}

sysuse bkf94I, clear
imean exppc, hsize(size) hgroup(gse) dgra(1)

{txt}      ({stata "dasp_examples ex_imean_03"    :example 3: click to run in command window})
{txt}      ({stata "dasp_examples ex_imean_db_03" :example 3: click to run in dialog box})

{title:Authors}
Abdelkrim Araar
Jean-Yves Duclos


{title:Contact}
If you note any problems, please contact {bf:Abdelkrim Araar:} {browse "mailto:aabd@ecn.ulaval.ca"}
