{smcl}
{* December 2026}{...}
{hline}
{hi:DASP 3.10 : Distributive Analysis Stata Package}{right:{bf:PEP}}
help for {hi:quinsh }{right:Dialog box:  {bf:{dialog quinsh}}}
{hline}

{title:Shares of the quantile groups}

{p 8 12}{cmd:quinsh}  {it:varlist}{cmd:,} [ {cmd:HSize(}{it:varname}{cmd:)} {cmd:RANK(}{it:varname}{cmd:)} {cmd:PARtition(}{it:int}{cmd:)} {cmd:TYPE(}{it:string}{cmd:)} {cmd:VNAME(}{it:string}{cmd:)}
{cmd:LEVEL(}{it:real}{cmd:)} {cmd:CONF(}{it:string}{cmd:)} {cmd:DEC(}{it:int}{cmd:)} {cmd:DGRA(}{it:int}{cmd:)} {cmd:SGRA(}{it:string}{cmd:)} {cmd:EGRA(}{it:string}{cmd:)}
{cmd:SRES(}{it:string}{cmd:)} {cmd:GCOL(}{it:string}{cmd:)} ] {p_end}

{title:Version} 15.0 and higher.

{title:Description}

{p}{cmd:quinsh} divides the population, from the poorest to the richest, into groups of the same size (quartiles, quintiles, deciles...), and estimates the share of the total that each group receives, with its standard error. {p_end}

{p}With rank(), the groups are those of another variable: for example, the share of a tax or of a transfer in each quintile of the income. {p_end}

{p}The limits of the groups are estimated from the sample; the standard errors take it into account. A household is not divided between two groups. The results are kept in r(shares). {p_end}


{title:Options}

{p 0 4} {cmdab:hsize}    The size of the household, to count persons and not households. The sampling weight comes from {help svyset}. {p_end}

{p 0 4} {cmdab:rank}    The variable that makes the groups. By default, each variable makes its own groups. {p_end}

{p 0 4} {cmdab:partition}    The number of groups: 4 by default (quartiles); 5 for the quintiles, 10 for the deciles. {p_end}

{p 0 4} {cmdab:type}    Select "cum" for the cumulative shares: the share of all the groups up to this one. {p_end}

{p 0 4} {cmdab:vname}    The name of a new variable: the number of the group of each household. {p_end}

{p 0 4} {cmdab:level}    The confidence level, in percent: 95 by default. {p_end}

{p 0 4} {cmdab:conf}    The type of the confidence interval: "ts" (two-sided, the default), "lb" (lower bound) or "ub" (upper bound). {p_end}

{p 0 4} {cmdab:dec}    The number of decimals in the table: by default, 4, or 2 for large numbers. {p_end}

{p 0 4} {cmdab:dgra}    The graph of the estimates: 1, points with their confidence intervals; 2, horizontal bars; 3, vertical bars. By default, no graph. The option {cmd:interval} draws the
confidence intervals on the bars; {cmd:keeporder} keeps the order of the groups. {p_end}

{p 0 4} {cmdab:sgra}    To save the graph in the format of Stata (*.gph), give the name of the file. {p_end}

{p 0 4} {cmdab:egra}    To export the graph in another format, give the name of the file with its extension, for example fig.png, fig.pdf or fig.emf. {p_end}

{p 0 4} {cmdab:sres}    To save the estimates in a Stata file, give its name; the command {help indgraph} draws several files in one graph. {p_end}

{p 0 4} {cmdab:gcol}    The colours: soft (the default), vivid or gray, and an intensity from 1 to 100, for example gcol(gray 80). {p_end}


{marker results}{...}
{title:Stored results}

{pstd}
{cmd:quinsh} stores in {cmd:e()} the estimates of its tables, in their order: {cmd:e(b)} and {cmd:e(se)}, the estimates and their standard errors, and {cmd:e(table)}, with the rows b, se, t, pvalue, ll, ul, df and crit, as the {cmd:r(table)} of Stata. The names come from the tables: the row, after the column as an equation when a table has several columns of estimates. After Example 1, the first one is {cmd:Quintile_1}: {cmd:display _b[Quintile_1]} gives the estimate, {cmd:display _se[Quintile_1]} its standard error. Also {cmd:e(df_r)}, {cmd:e(level)}, {cmd:e(conf)}, {cmd:e(cmd)}, {cmd:e(cmdline)} and {cmd:e(title)}. The estimates of the user (a regression, for example) are put aside while {cmd:quinsh} runs: they come back when it leaves no table of estimates.{p_end}


{title:Examples}

{p 4 4 2}Each example runs by a click on the blue links under it: in the Command window, or in the dialog box filled with the same options.{p_end}

{p 0 4}{cmd:Example 1:}  The shares of the total expenditure of the five quintiles.{p_end}

sysuse bkf94I, clear
quinsh exppc, hsize(size) partition(5)

{txt}      (Example 1: {stata "dasp_examples ex_quinsh_01":Run in Command Window} || {stata "dasp_examples ex_quinsh_db_01":Run in Dialog Box})


{p 0 4}{cmd:Example 2:}  The cumulative shares of the ten deciles.{p_end}

sysuse bkf94I, clear
quinsh exppc, hsize(size) partition(10) type(cum)

{txt}      (Example 2: {stata "dasp_examples ex_quinsh_02":Run in Command Window} || {stata "dasp_examples ex_quinsh_db_02":Run in Dialog Box})


{p 0 4}{cmd:Example 3:}  The shares of the gross income, of the tax and of the transfers, with a graph.{p_end}

sysuse can6, clear
quinsh X T B, rank(X) partition(5) dgra(3)

{txt}      (Example 3: {stata "dasp_examples ex_quinsh_03":Run in Command Window} || {stata "dasp_examples ex_quinsh_db_03":Run in Dialog Box})

{title:Authors}
Abdelkrim Araar
Jean-Yves Duclos


{title:Contact}
If you note any problems, please contact {bf:Abdelkrim Araar:} {browse "mailto:aabd@ecn.ulaval.ca"}
