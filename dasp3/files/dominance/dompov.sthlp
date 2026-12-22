{smcl}
{* December 2026}{...}
{hline}
{hi:DASP 3.10 : Distributive Analysis Stata Package}{right:{bf:PEP}}
help for {hi:dompov }{right:Dialog box:  {bf:{dialog dompov}}}
{hline}

{title:Poverty dominance}

{p 8 12}{cmd:dompov}  {it:var1 var2}{cmd:,} [ {cmd:FILE1(}{it:string}{cmd:)} {cmd:FILE2(}{it:string}{cmd:)} {cmd:HSize1(}{it:varname}{cmd:)} {cmd:HSize2(}{it:varname}{cmd:)}
{cmd:COND1(}{it:string}{cmd:)} {cmd:COND2(}{it:string}{cmd:)} {cmd:ORDER(}{it:int}{cmd:)} {cmd:ZMIN(}{it:real}{cmd:)} {cmd:ZMAX(}{it:real}{cmd:)} {cmd:DEC(}{it:int}{cmd:)} ] {p_end}

{title:Version} 15.0 and higher.

{title:Description}

{p}{cmd:dompov} compares the poverty of two distributions for all the poverty lines of a range, and gives the lines at which their ranking changes: the critical poverty lines. {it:var1} is the
variable of welfare of the first distribution, {it:var2} that of the second one. {p_end}

{p}Distribution 1 dominates distribution 2 at the order s when its poverty index FGT, with alpha = s - 1, is the lower one for all the lines of the range: order 1, the poverty headcount; order 2, the
poverty gap; order 3, the squared poverty gap. A dominance at one order is a dominance at the next orders too, for the ranges that start at 0. {p_end}

{p}The table has one row for each range of lines with the same ranking. The critical lines are exact: they are not the points of a grid. They describe the two samples; for a test, draw the difference
of the two curves with its confidence interval: see {help dicfgt}. {p_end}

{p}The results are kept in r(): r(n_inter), the number of intersections, and r(ranges), the matrix of the ranges (from, to, the distribution with less poverty: 1, 2, or 0 for the same poverty). {p_end}


{title:Options}

{p 0 4} {cmdab:file1}    The data of the first distribution: a stored file, or the name of an open frame (Stata 16 or higher). By default, the data in memory are used as they are, with the changes that are not saved. {p_end}

{p 0 4} {cmdab:file2}    The data of the second distribution: a stored file, or the name of an open frame (Stata 16 or higher). By default, the data in memory are used as they are, with the changes that are not saved. {p_end}

{p 0 4} {cmdab:hsize1}    Household size for the first distribution, to count persons rather than households (the sampling weight comes from {help svyset}). {p_end}

{p 0 4} {cmdab:hsize2}    Household size for the second distribution, to count persons rather than households (the sampling weight comes from {help svyset}). {p_end}

{p 0 4} {cmdab:cond1}    A condition that selects a part of the first distribution, for example cond1(zone==1). {p_end}

{p 0 4} {cmdab:cond2}    A condition that selects a part of the second distribution, for example cond2(zone==2). {p_end}

{p 0 4} {cmdab:order}    The order of dominance: 1 (the default), 2 or 3. {p_end}

{p 0 4} {cmdab:zmin}    The lowest poverty line of the range: 0 by default. {p_end}

{p 0 4} {cmdab:zmax}    The highest poverty line of the range: by default, the highest value of the two distributions. {p_end}

{p 0 4} {cmdab:dec}    The number of decimals in the table: 3 by default. {p_end}


{title:Examples}

{p 4 4 2}Each example runs by a click on the blue links under it: in the Command window, or in the dialog box filled with the same options.{p_end}

{p 0 4}{cmd:Example 1:}  Poverty dominance of order 2 between 1994 and 1998.{p_end}

sysuse bkf94I, clear
save file_1994, replace
sysuse bkf98I, clear
save file_1998, replace
dompov exppc exppcz, file1(file_1994) hsize1(size) file2(file_1998) hsize2(size) order(2)

{txt}      ({stata "dasp_examples ex_dompov_01"    :example 1: click to run in command window})
{txt}      ({stata "dasp_examples ex_dompov_db_01" :example 1: click to run in dialog box})


{p 0 4}{cmd:Example 2:}  The same, for the lines from 0 to 100,000 francs.{p_end}

sysuse bkf94I, clear
save file_1994, replace
sysuse bkf98I, clear
save file_1998, replace
dompov exppc exppcz, file1(file_1994) hsize1(size) file2(file_1998) hsize2(size) order(2) zmin(0) zmax(100000)

{txt}      ({stata "dasp_examples ex_dompov_02"    :example 2: click to run in command window})
{txt}      ({stata "dasp_examples ex_dompov_db_02" :example 2: click to run in dialog box})


{p 0 4}{cmd:Example 3:}  The towns and the villages of one file.{p_end}

sysuse bkf94I, clear
dompov exppc exppc, hsize1(size) hsize2(size) cond1(zone==1) cond2(zone==2)

{txt}      ({stata "dasp_examples ex_dompov_03"    :example 3: click to run in command window})
{txt}      ({stata "dasp_examples ex_dompov_db_03" :example 3: click to run in dialog box})

{title:Reference}
{p 4 8}Araar, Abdelkrim (2006),
{browse "https://papers.ssrn.com/sol3/papers.cfm?abstract_id=938555":Poverty, Inequality and Stochastic Dominance, Theory and Practice: Illustration with Burkina Faso Surveys}, CIRPEE Working Paper
06-34, Universite Laval.{p_end}



{title:Authors}
Abdelkrim Araar
Jean-Yves Duclos


{title:Contact}
If you note any problems, please contact {bf:Abdelkrim Araar:} {browse "mailto:aabd@ecn.ulaval.ca"}
