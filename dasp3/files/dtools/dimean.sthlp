{smcl}
{* December 2026}{...}
{hline}
{hi:DASP 3.10 : Distributive Analysis Stata Package}{right:{bf:PEP}}
help for {hi:dimean }{right:Dialog box:  {bf:{dialog dimean}}}
{hline}

{title:Difference between means}

{p 8 12}{cmd:dimean}  {it:var1 var2}{cmd:,} [ {cmd:FILE1(}{it:string}{cmd:)} {cmd:FILE2(}{it:string}{cmd:)} {cmd:HSize1(}{it:varname}{cmd:)} {cmd:HSize2(}{it:varname}{cmd:)}
{cmd:COND1(}{it:string}{cmd:)} {cmd:COND2(}{it:string}{cmd:)} {cmd:HGroup(}{it:varlist}{cmd:)} {cmd:TEST(}{it:real}{cmd:)} {cmd:LEVEL(}{it:real}{cmd:)} {cmd:CONF(}{it:string}{cmd:)}
{cmd:DEC(}{it:int}{cmd:)} {cmd:DGRA(}{it:int}{cmd:)} {cmd:SGRA(}{it:string}{cmd:)} {cmd:EGRA(}{it:string}{cmd:)} {cmd:SRES(}{it:string}{cmd:)} {cmd:GCOL(}{it:string}{cmd:)} ] {p_end}

{title:Version} 15.0 and higher.

{title:Description}

{p}{cmd:dimean} estimates the mean of {it:var1} in the first distribution, the mean of {it:var2} in the second distribution, and their difference: the second mean minus the first one, with its standard error. {p_end}

{p}With two files, the two samples are independent: the variance of the difference is the sum of the two variances. With one file (the same one twice, or the data in memory), the two means come from
the same sample: the standard error takes into account their covariance. {p_end}

{p}The results are kept in e(): see the stored results below. {p_end}


{title:Options}

{p 0 4} {cmdab:file1}    The first distribution: a Stata file, or the name of an open frame. By default, the data in memory. {p_end}

{p 0 4} {cmdab:file2}    The second distribution, in the same way. {p_end}

{p 0 4} {cmdab:hsize1}    The size of the household in the first distribution, to count persons and not households. The sampling weight comes from {help svyset}. {p_end}

{p 0 4} {cmdab:hsize2}    The size of the household in the second distribution. {p_end}

{p 0 4} {cmdab:cond1}    A condition that selects a part of the first distribution, for example cond1(zone==1). {p_end}

{p 0 4} {cmdab:cond2}    A condition that selects a part of the second distribution. {p_end}

{p 0 4} {cmdab:hgroup}    One or several variables of groups, present in the two distributions: one row for each group, and the population. {p_end}

{p 0 4} {cmdab:test}    A value to test: is the difference equal to this number? For example, test(0). {p_end}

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

{p 0 4}{cmd:Example 1:}  The difference between the mean expenditures of 1994 and 1998, and its test.{p_end}

sysuse bkf98I, clear
save data98, replace
sysuse bkf94I, clear
save data94, replace
dimean exppc exppcz, file1(data94) hsize1(size) file2(data98) hsize2(size) test(0)

{txt}      (Example 1: {stata "dasp_examples ex_dimean_01":Run in Command Window} || {stata "dasp_examples ex_dimean_db_01":Run in Dialog Box})


{p 0 4}{cmd:Example 2:}  The same, by area.{p_end}

sysuse bkf98I, clear
save data98, replace
sysuse bkf94I, clear
save data94, replace
dimean exppc exppcz, file1(data94) hsize1(size) file2(data98) hsize2(size) hgroup(zone)

{txt}      (Example 2: {stata "dasp_examples ex_dimean_02":Run in Command Window} || {stata "dasp_examples ex_dimean_db_02":Run in Dialog Box})


{p 0 4}{cmd:Example 3:}  The towns and the villages of one file.{p_end}

sysuse bkf98I, clear
save data98, replace
sysuse bkf94I, clear
save data94, replace
dimean exppc exppc, hsize1(size) hsize2(size) cond1(zone==1) cond2(zone==2)

{txt}      (Example 3: {stata "dasp_examples ex_dimean_03":Run in Command Window} || {stata "dasp_examples ex_dimean_db_03":Run in Dialog Box})

{title:Stored results}

{pstd}
{cmd:dimean} stores in {cmd:e()} the estimates of its table: the groups of the variable of groups, then the population, or the population only. Each one is three times in {cmd:e(b)}: the estimate of the first distribution in the equation {cmd:d1}, that of the second one in {cmd:d2}, and the difference in {cmd:diff}, as in {cmd:d1:Rural}, {cmd:d2:Rural} and {cmd:diff:Rural}.{p_end}

{synoptset 20 tabbed}{...}
{p2col 5 20 24 2: Scalars}{p_end}
{synopt:{cmd:e(df_r)}}the degrees of freedom of the difference{p_end}
{synopt:{cmd:e(level)}}the confidence level{p_end}
{synopt:{cmd:e(df)}}the degrees of freedom of the difference{p_end}

{p2col 5 20 24 2: Macros}{p_end}
{synopt:{cmd:e(cmd)}}{cmd:dimean}{p_end}
{synopt:{cmd:e(cmdline)}}the command as typed{p_end}
{synopt:{cmd:e(title)}}the estimate{p_end}
{synopt:{cmd:e(conf)}}the type of interval: {cmd:ts}, {cmd:lb} or {cmd:ub}{p_end}

{p2col 5 20 24 2: Matrices}{p_end}
{synopt:{cmd:e(b)}}the estimates, one column for each{p_end}
{synopt:{cmd:e(se)}}their standard errors{p_end}
{synopt:{cmd:e(table)}}one column for each estimate; the rows {cmd:b}, {cmd:se}, {cmd:t}, {cmd:pvalue}, {cmd:ll}, {cmd:ul}, {cmd:df} and {cmd:crit}, as {cmd:r(table)} after an estimation command of Stata; each distribution with its degrees of freedom{p_end}
{synopt:{cmd:e(d1)}, {cmd:e(d2)}, {cmd:e(di)}}the first distribution, the second one and the difference: one row for each estimate; the columns est, std, lb and ub{p_end}

{pstd}
After {cmd:dimean exppc exppcz, file1(data94) hsize1(size) file2(data98) hsize2(size)}, {cmd:display _b[diff:Population]} gives the difference of the means.{p_end}

{title:Authors}
Abdelkrim Araar
Jean-Yves Duclos


{title:Contact}
If you note any problems, please contact {bf:Abdelkrim Araar:} {browse "mailto:aabd@ecn.ulaval.ca"}
