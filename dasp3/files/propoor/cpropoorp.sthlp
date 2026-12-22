{smcl}
{* December 2026}{...}
{hline}
{hi:DASP 3.10 : Distributive Analysis Stata Package}{right:{bf:PEP}}
help for {hi:cpropoorp }{right:Dialog box:  {bf:{dialog cpropoorp}}}
{hline}

{title:Pro-poor curves: the primal approach}

{p 8 12}{cmd:cpropoorp}  {it:var1 var2}{cmd:,} {cmd:MAX(}{it:real}{cmd:)} [ {cmd:FILE1(}{it:string}{cmd:)} {cmd:FILE2(}{it:string}{cmd:)} {cmd:HSize1(}{it:varname}{cmd:)}
{cmd:HSize2(}{it:varname}{cmd:)} {cmd:COND1(}{it:string}{cmd:)} {cmd:COND2(}{it:string}{cmd:)} {cmd:ORDER(}{it:int}{cmd:)} {cmd:APP(}{it:string}{cmd:)} {cmd:CONS(}{it:real}{cmd:)}
{cmd:MIN(}{it:real}{cmd:)} {cmd:PARTition(}{it:string}{cmd:)} {cmd:LEVEL(}{it:real}{cmd:)} {cmd:CONF(}{it:string}{cmd:)} {cmd:XVAL(}{it:numlist}{cmd:)} {cmd:LRES(}{it:int}{cmd:)} {cmd:DEC(}{it:int}{cmd:)}
{cmd:SRES(}{it:string}{cmd:)} {cmd:DGRA(}{it:int}{cmd:)} {cmd:DHOL(}{it:int}{cmd:)} {cmd:SGRA(}{it:string}{cmd:)} {cmd:EGRA(}{it:string}{cmd:)} ] {p_end}

{syntab :Y-Axis, X-Axis, Title, Caption, Legend, Overall}
{synopt :{it:{help twoway_options}}}any of the options documented in 
{bind:{bf:[G]} {it:twoway_options}}{p_end}
{synoptline}




{title:References}
{p 4 8}Araar, A., J.-Y. Duclos, M. Audet and P. Makdissi (2009), Testing for pro-poorness of growth, with an application to Mexico, {it:Review of Income and Wealth}, 55, 853-881.{p_end}
{p 4 8}Duclos, J.-Y. (2009), What is pro-poor?, {it:Social Choice and Welfare}, 32, 37-58.{p_end}
{p 4 8}Ravallion, M. and S. Chen (2003), Measuring pro-poor growth, {it:Economics Letters}, 78, 93-99.{p_end}
{title:Version} 15.0 and higher.

{title:Description}

{p}{cmd:cpropoorp} draws a primal pro-poor curve, with its confidence interval: the difference between the poverty of the second distribution (after the growth) and that of the first one (before), for
all the poverty lines from min() to max(). {it:var1} is the variable of welfare of the first distribution, {it:var2} that of the second one. {p_end}

{p}P(z; alpha) is the FGT index and alpha = s - 1, s the order of the curve. The absolute curve compares the two distributions at the same line, or at a line higher by a constant c: the FGT index is not normalised by the line. {p_end}

{p 4 8}{inp:absolute:   D(z) = P2(z + c; alpha) - P1(z; alpha)}{p_end}

{p}The relative curve compares the first distribution at the line z with the second one at the line z mu2/mu1: the line grows like the mean. The FGT index is normalised by the line. The two means are
estimated: their variance is in the standard error. {p_end}

{p 4 8}{inp:relative:   D(z) = P2(z mu2/mu1; alpha) - P1(z; alpha)}{p_end}

{p}The growth is pro-poor, absolutely or relatively, at the order s when the curve is below 0 for all the lines from 0 to the highest poverty line that we accept; the upper bound of the confidence
interval below 0 makes this conclusion significant. {p_end}

{p}The two distributions come from one sample (one file, or the data in memory, with cond1() and cond2() for two groups, or two variables of the same households), or from two files. With one sample,
the standard errors take the sampling design of {help svyset} and the covariance of the two curves, and the intervals use Student. With two files, the samples are independent: the two variances are
added, and the intervals use the normal law. {p_end}

{p}The results are kept in the file of sres(): the point, the curve, its standard error and the bounds of the confidence interval. {p_end}


{title:Options}

{p 0 4} {cmdab:file1}    The data of the first distribution: a stored file, or the name of an open frame (Stata 16 or higher). By default, the data in memory are used as they are, with the changes that are not saved. {p_end}

{p 0 4} {cmdab:file2}    The data of the second distribution: a stored file, or the name of an open frame (Stata 16 or higher). By default, the data in memory are used as they are, with the changes that are not saved. {p_end}

{p 0 4} {cmdab:hsize1}    Household size for the first distribution, to count persons rather than households (the sampling weight comes from {help svyset}). {p_end}

{p 0 4} {cmdab:hsize2}    Household size for the second distribution, to count persons rather than households (the sampling weight comes from {help svyset}). {p_end}

{p 0 4} {cmdab:cond1}    A condition that selects a part of the first distribution, for example cond1(zone==1). {p_end}

{p 0 4} {cmdab:cond2}    A condition that selects a part of the second distribution, for example cond2(zone==2). {p_end}

{p 0 4} {cmdab:order}    The order s of the curve: 1 (the default), the headcount; 2, the poverty gap; 3, the squared poverty gap. {p_end}

{p 0 4} {cmdab:app}    "abs" (the default): the absolute curve; "rel": the relative curve. {p_end}

{p 0 4} {cmdab:cons}    With app(abs), the constant c added to the line of the second distribution: 0 by default. {p_end}

{p 0 4} {cmdab:min}    The lowest poverty line of the curve: 0 by default. {p_end}

{p 0 4} {cmdab:max}    The highest poverty line of the curve. By default, the highest of the 95th percentiles of the two distributions, rounded. {p_end}

{p 0 4} {cmdab:partition}    The points of the curve: by default, partition(100), so 101 points between min() and max(). In the dialog box, a range given in the tab X axis goes to the minimum and the maximum of the tab Main. {p_end}

{p 0 4} {cmdab:level}    The confidence level, in percent: 95 by default. {p_end}

{p 0 4} {cmdab:conf}    The type of the confidence interval: "ts" (two-sided, the default), "lb" (lower bound) or "ub" (upper bound). {p_end}

{p 0 4} {cmdab:xval}    The curve at given poverty lines, for example xval(41099 50000): one table for each value, with the estimate, its standard error, t, P>|t| and the confidence interval of level() and conf(). No graph is drawn: lres(), sres(), sgra() and egra() are for the curves. In the dialog box: Estimates, Values at given points (a table). {p_end}

{p 0 4} {cmdab:lres}    If option "1" is selected, the points of the curve are shown in a table. Use partition() for a short table, for example partition(10). {p_end}

{p 0 4} {cmdab:dec}    The number of decimals in the table of lres(1). {p_end}

{p 0 4} {cmdab:sres}    To save the points of the curve in a Stata file, give the name of this file. {p_end}

{p 0 4} {cmdab:dgra}    If option "0" is selected, the graph is not displayed. {p_end}

{p 0 4} {cmdab:dhol}    If option "0" is selected, the horizontal line of reference is not drawn. {p_end}

{p 0 4} {cmdab:sgra}    To save the graph in the format of Stata (*.gph), give the name of the file. {p_end}

{p 0 4} {cmdab:egra}    To export the graph in another format, give the name of the file with its extension, for example fig.png, fig.pdf or fig.emf. {p_end}


{title:Stored results}

{p 0 4} With xval(): r(est), r(se), r(lb), r(ub), matrices with one column for each value: the estimate, its standard error and the bounds of its confidence interval; r(xval), the values. {p_end}

{pstd}
With {cmd:xval()} and the standard errors, {cmd:cpropoorp} also stores the estimates of its table in {cmd:e()}, as the indices do: {cmd:e(b)}, {cmd:e(se)} and {cmd:e(table)} (the rows b, se, t, pvalue, ll, ul, df and crit), the difference, one column for each value; with several values, each value is an equation, named by the value (p = 0.5 gives p_0_5:). Also {cmd:e(xval)}, the values, and {cmd:e(df_r)}, {cmd:e(level)}, {cmd:e(conf)}, {cmd:e(cmd)}, {cmd:e(title)}. Without {cmd:xval()}, {cmd:cpropoorp} leaves {cmd:e()} as it was: the estimates of a regression, for example, stay.{p_end}


{title:Examples}

{p 4 4 2}Each example runs by a click on the blue links under it: in the Command window, or in the dialog box filled with the same options.{p_end}

{p 0 4}{cmd:Example 1:}  The primal pro-poor curve: the change of the headcount at each line.{p_end}

sysuse bkf94I, clear
save file_1994, replace
sysuse bkf98I, clear
save file_1998, replace
cpropoorp exppc exppc, file1(file_1994) hsize1(size) file2(file_1998) hsize2(size) max(60000)

{txt}      (Example 1: {stata "dasp_examples ex_cpropoorp_01":Run in Command Window} || {stata "dasp_examples ex_cpropoorp_db_01":Run in Dialog Box})


{p 0 4}{cmd:Example 2:}  The relative curve.{p_end}

sysuse bkf94I, clear
save file_1994, replace
sysuse bkf98I, clear
save file_1998, replace
cpropoorp exppc exppc, file1(file_1994) hsize1(size) file2(file_1998) hsize2(size) max(60000) app(rel)

{txt}      (Example 2: {stata "dasp_examples ex_cpropoorp_02":Run in Command Window} || {stata "dasp_examples ex_cpropoorp_db_02":Run in Dialog Box})


{p 0 4}{cmd:Example 3:}  The relative curve of order 2, with an upper bound.{p_end}

sysuse bkf94I, clear
save file_1994, replace
sysuse bkf98I, clear
save file_1998, replace
cpropoorp exppc exppc, file1(file_1994) hsize1(size) file2(file_1998) hsize2(size) max(60000) app(rel) order(2) conf(ub)

{txt}      (Example 3: {stata "dasp_examples ex_cpropoorp_03":Run in Command Window} || {stata "dasp_examples ex_cpropoorp_db_03":Run in Dialog Box})


{p 0 4}{cmd:Example 4:}  The towns and the villages of one file.{p_end}

sysuse bkf94I, clear
cpropoorp exppc exppc, hsize1(size) hsize2(size) cond1(zone==1) cond2(zone==2) max(60000)

{txt}      (Example 4: {stata "dasp_examples ex_cpropoorp_04":Run in Command Window} || {stata "dasp_examples ex_cpropoorp_db_04":Run in Dialog Box})

{title:Authors}
Abdelkrim Araar
Jean-Yves Duclos


{title:Contact}
If you note any problems, please contact {bf:Abdelkrim Araar:} {browse "mailto:aabd@ecn.ulaval.ca"}
