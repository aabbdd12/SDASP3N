{smcl}
{* August 2021}{...}
{hline}
{hi:DASP 3.10 : Distributive Analysis Stata Package}{right:{bf:PEP}}
help for {hi:dicfgt }{right:Dialog box:  {bf:{dialog dicfgt}}}
{hline}

{title: Differences between FGT poverty curves with confidence interval} 

{p 8 10}{cmd:dicfgt}  {it:varlist}  {cmd:,} [ 
{cmd:FILE1(}{it:string}{cmd:)}  
{cmd:FILE2(}{it:string}{cmd:)} 
{cmd:HSIZE1(}{it:string}{cmd:)}  
{cmd:HSIZE2(}{it:string}{cmd:)} 
{cmd:COND1(}{it:string}{cmd:)}  
{cmd:COND2(}{it:string}{cmd:)}  
{cmd:ALpha(}{it:real}{cmd:)}
{cmd:MIN(}{it:real}{cmd:)} 
{cmd:MAX(}{it:real}{cmd:)} 
{cmd:TYPE(}{it:string}{cmd:)} 
{cmd:LEVEL(}{it:real}{cmd:)}
{cmd:CONF(}{it:string}{cmd:)}
{cmd:LRES(}{it:int}{cmd:)} 
{cmd:SRES(}{it:string}{cmd:)} 
{cmd:DGRA(}{it:string}{cmd:)} 
{cmd:SGRA(}{it:string}{cmd:)} 
{cmd:EGRA(}{it:string}{cmd:)}
 {cmd:PARTition(}{it:string}{cmd:)} {cmd:DEC(}{it:int}{cmd:)}]

{syntab :Y-Axis, X-Axis, Title, Caption, Legend, Overall}
{synopt :{it:{help twoway_options}}}any of the options documented in 
{bind:{bf:[G]} {it:twoway_options}}{p_end}
{synoptline}

{p}where {p_end}

{p 8 8} {cmd:varlist} is a list of two variables of interest (variable of interest of the first distribution followed by that of the second distribution).  {p_end}

{title:Version} 15.0 and higher.

{title:Description}
 {p}{cmd:dicfgt}: To estimate: {p_end}
 
{p 4 8}{inp:. The differences between FGT poverty curves with confidence interval.}{p_end}

 
{title:Remarks:}
{p 4 6}{inp:1- Differences between FGT curves}  Users should set their surveys' sampling design before using this module 
 (and save their data files). If the sampling design is not set, simple random sampling (SRS) will be automatically assigned 
by default. {p_end}
 {p 4 6}{inp:2- For each of the two distributions, users can use the data file currently in memory or a stored data file.} {p_end}

{title:Options}


{p 0 4} {cmdab:file1}    The data of the first distribution: a stored file, or the name of an open frame (Stata 16 or higher). By default, the data in memory are used as they are, with the changes that are not saved. {p_end}

{p 0 4} {cmdab:file2}    The data of the second distribution: a stored file, or the name of an open frame (Stata 16 or higher). By default, the data in memory are used as they are, with the changes that are not saved. {p_end}

{p 0 4} {cmdab:hsize1}    Household size for the first distribution. For example, to compute poverty at the individual level, one will want to weight household-level observations by household size (in
addition to sampling weights, best set in survey design).{p_end}

{p 0 4} {cmdab:hsize2}    Household size for the second distribution. For example, to compute poverty at the individual level, one will want to weight household-level observations by household size
(in addition to sampling weights, best set in survey design). {p_end}

{p 0 4} {cmdab:cond1}    To set a logical expression that will capture a socio-demographic group for the first distribution (for example, zone==3). See the help for {help operator}. {p_end}

{p 0 4} {cmdab:cond2}    To set a logical expression that will capture a socio-demographic group for the second distribution (for example, zone==2 & education==5). See the help for {help operator}.{p_end}

{p 0 4} {cmdab:alpha}    To set the FGT parameter (alpha). By default, alpha=0.   {p_end}

{p 0 4} {cmdab:min}    To set the minimum value for the range of the horizontal (poverty line) axis. By default, min=0. {p_end}
 
{p 0 4} {cmdab:max}    To set the maximum value for the range of the horizontal (poverty line) axis. This option is required. {p_end}
 
{p 0 4} {cmdab:type}  To estimate non-normalised FGT (not normalised by the poverty line) curves, select the option "not".  {p_end}

{p 0 4} {cmdab:partition}    The points where the curve is computed. By default, partition(100): 100 intervals of the same width, so 101 points between min() and max(). In the dialog box, a range
given in the tab X axis goes to the minimum and the maximum of the tab Main. Another number gives another precision. {p_end}

{p 0 4} {cmdab:lres}    If option "1" is selected, the points of the curves are shown in a table, with the standard error, t and the confidence interval of the difference. Use partition() for a short
table, for example partition(10). {p_end}

{p 0 4} {cmdab:dec}    The number of decimals in the table of lres(1): by default 4, or 2 for large numbers. {p_end}

{p 0 4} {cmdab:sres}    To save the coordinates of the curves in a Stata file, indicate the name of that file using this option. The variables have labels: the points, then one variable for each curve. {p_end}

{p 0 4} {cmdab:dgra}    If option "0" is selected, the graph is not displayed. By default, the graph is displayed. {p_end}

{p 0 4} {cmdab:sgra}    To save the graph in Stata format (*.gph), indicate the name of the graph file using this option. {p_end}

{p 0 4} {cmdab:egra}    To export the graph in another format, indicate the name of the file with its extension, for example fig.png, fig.pdf or fig.emf. {p_end}

{p 0 4} {cmdab:level}   To set the confidence level of the confidence interval to be produced. {p_end}

{p 0 4} {cmdab:conf}     To set the type of confidence interval desired: "ts" for two-sided, "lb" for lower-bounded and "ub" for upper-bounded.{p_end}

{title:Examples}

{p 4 4 2}Each example runs by a click on the blue links under it: in the Command window, or in the dialog box filled with the same options.{p_end}

{p 0 4}{cmd:Example 1:}  The difference between the headcount curves of the men and of the women.{p_end}

sysuse bkf98I, clear
dicfgt exppc exppc, hsize1(size) cond1(sex==1) hsize2(size) cond2(sex==2) alpha(0) min(0) max(100000)

{txt}      ({stata "dasp_examples ex_dicfgt_01"    :example 1: click to run in command window})
{txt}      ({stata "dasp_examples ex_dicfgt_db_01" :example 1: click to run in dialog box})


{p 0 4}{cmd:Example 2:}  1994 and 1998: the poverty gap curves, with the second distribution in a file.{p_end}

sysuse bkf98I, clear
save data98, replace
sysuse bkf94I, clear
dicfgt exppc exppcz, hsize1(size) file2(data98) hsize2(size) alpha(1) min(0) max(100000) partition(200)

{txt}      ({stata "dasp_examples ex_dicfgt_02"    :example 2: click to run in command window})
{txt}      ({stata "dasp_examples ex_dicfgt_db_02" :example 2: click to run in dialog box})

{title:Authors}
Abdelkrim Araar
Jean-Yves Duclos


{title:Contact}
If you note any problems, please contact {bf:Abdelkrim Araar:} {browse "mailto:aabd@ecn.ulaval.ca"}

