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

{p}The results are kept in e(): see the stored results below. {p_end}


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

{txt}      (Example 1: {stata "dasp_examples ex_imean_01":Run in Command Window} || {stata "dasp_examples ex_imean_db_01":Run in Dialog Box})


{p 0 4}{cmd:Example 2:}  The mean by area and by socio-economic group.{p_end}

sysuse bkf94I, clear
imean exppc, hsize(size) hgroup(zone gse)

{txt}      (Example 2: {stata "dasp_examples ex_imean_02":Run in Command Window} || {stata "dasp_examples ex_imean_db_02":Run in Dialog Box})


{p 0 4}{cmd:Example 3:}  The means of the socio-economic groups, with a graph.{p_end}

sysuse bkf94I, clear
imean exppc, hsize(size) hgroup(gse) dgra(1)

{txt}      (Example 3: {stata "dasp_examples ex_imean_03":Run in Command Window} || {stata "dasp_examples ex_imean_db_03":Run in Dialog Box})

{title:Stored results}

{pstd}
{cmd:imean} stores in {cmd:e()} the estimates of its table, in the same order: the variables, or the groups of each variable of groups and then the population. Their names are the names of the variables, the labels of the groups made names ({cmd:Rural}, {cmd:Urban}...) and {cmd:Population}; with several variables of groups, each one is an equation, as in {cmd:zone:Rural}.{p_end}

{synoptset 20 tabbed}{...}
{p2col 5 20 24 2: Scalars}{p_end}
{synopt:{cmd:e(N)}}the number of observations{p_end}
{synopt:{cmd:e(df_r)}}the degrees of freedom: the primary sampling units minus the strata{p_end}
{synopt:{cmd:e(level)}}the confidence level{p_end}
{synopt:{cmd:e(df)}}the same as {cmd:e(df_r)}{p_end}

{p2col 5 20 24 2: Macros}{p_end}
{synopt:{cmd:e(cmd)}}{cmd:imean}{p_end}
{synopt:{cmd:e(cmdline)}}the command as typed{p_end}
{synopt:{cmd:e(title)}}the estimate, for example {cmd:Mean}{p_end}
{synopt:{cmd:e(conf)}}the type of interval: {cmd:ts}, {cmd:lb} or {cmd:ub}{p_end}

{p2col 5 20 24 2: Matrices}{p_end}
{synopt:{cmd:e(b)}}the estimates, one column for each{p_end}
{synopt:{cmd:e(se)}}their standard errors{p_end}
{synopt:{cmd:e(table)}}one column for each estimate; the rows {cmd:b}, {cmd:se}, {cmd:t}, {cmd:pvalue}, {cmd:ll}, {cmd:ul}, {cmd:df} and {cmd:crit}, as {cmd:r(table)} after an estimation command of Stata; {cmd:ll} and {cmd:ul} are the bounds of the table{p_end}
{synopt:{cmd:e(est)}, {cmd:e(std)}}the estimates and their standard errors in one column{p_end}

{pstd}
After {cmd:imean exppc, hsize(size) hgroup(zone)}, {cmd:display _b[Urban] - _b[Rural]} gives the difference between the means of the two areas. Its standard error needs the covariance of the two means: {help dimean} gives it.{p_end}

{title:Authors}
Abdelkrim Araar
Jean-Yves Duclos


{title:Contact}
If you note any problems, please contact {bf:Abdelkrim Araar:} {browse "mailto:aabd@ecn.ulaval.ca"}
