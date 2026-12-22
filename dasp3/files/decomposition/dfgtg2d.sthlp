{smcl}
{* August 2021}{...}
{hline}
{hi:DASP 3.10 : Distributive Analysis Stata Package}{right:{bf:PEP}}
help for {hi:dfgtg2d }{right:Dialog box:  {bf:{dialog dfgtg2d}}}
{hline}

{title: The sectoral decomposition of the differences between FGT poverty indices} 

{p 8 10}{cmd:dfgtg2d}  {it:varlist}  {cmd:,} [ 
{cmd:FILE1(}{it:string}{cmd:)}  
{cmd:FILE2(}{it:string}{cmd:)} 
{cmd:HSIZE1(}{it:string}{cmd:)}  
{cmd:HSIZE2(}{it:string}{cmd:)}
{cmd:HGROUP(}{it:string}{cmd:)}  
{cmd:ALpha(}{it:real}{cmd:)}
{cmd:PLINE(}{it:real}{cmd:)} 
{cmd:REF(}{it:string}{cmd:)} 
{cmd:DEC(}{it:int}{cmd:)}
{cmd:DSTE(}{it:int}{cmd:)}
 {cmd:DGRA(}{it:int}{cmd:)} {cmd:SGRA(}{it:string}{cmd:)} {cmd:EGRA(}{it:string}{cmd:)} {cmd:GCOL(}{it:string}{cmd:)}
 ]

{p}where {p_end}

{p 8 8} {cmd:varlist} is a list of two variables of interest (variable of interest of the first distribution followed by that of the second distribution).  {p_end}

{title:Version} 15.0 and higher.

{title:Description}
 {p}{cmd:dfgtg2d}: To estimate: {p_end}
 
{p 4 8}{inp:. The sectoral decomposition components of the difference between FGT poverty indices.}{p_end}
{p 4 8}{inp:. The standard errors taking full account of survey design}{p_end}
 

{title:Remarks:}
{p 4 6}{inp:1-  Users should set their surveys' sampling design before using this module (and save their data files). If the sampling design is not set, simple random sampling (SRS) will be automatically assigned  by default.} {p_end}
{p 4 6}{inp:2-  For each of the two distributions, users can use the data file currently in memory or a stored data file.} {p_end}

{title:Options}


{p 0 4} {cmdab:file1}    The data of the first distribution: a stored file, or the name of an open frame (Stata 16 or higher). By default, the data in memory are used as they are, with the changes that are not saved. {p_end}

{p 0 4} {cmdab:file2}    The data of the second distribution: a stored file, or the name of an open frame (Stata 16 or higher). By default, the data in memory are used as they are, with the changes that are not saved. {p_end}

{p 0 4} {cmdab:hsize1}    Household size for the first distribution. For example, to compute poverty at the individual level, one will want to weight household-level observations by household size (in
addition to sampling weights, best set in survey design).{p_end}

{p 0 4} {cmdab:hsize2}    Household size for the second distribution. For example, to compute poverty at the individual level, one will want to weight household-level observations by household size
(in addition to sampling weights, best set in survey design). {p_end}

{p 0 4} {cmdab:hgroup}    Variable that captures a socio-demographic group. For example, this variable could equal 1 for rural households and 2 for urban ones. The variable must be in the data of the
two distributions, with the same codes. {p_end}

{p 0 8} {cmdab: The variable must have the same name and the same categories in the two distributions.} 

{p 0 4} {cmdab:alpha}    To set the FGT parameter (alpha). By default, alpha=0.   {p_end}

{p 0 4} {cmdab:pline}    To set the poverty line. {p_end}

{p 0 4} {cmdab:ref}     To set the reference period of the decomposition (1=initial, 2=final). Further, the user can set its value to zero (ref(0)) in order to perform the decomposition with the Shapley approach. {p_end}


{p 0 4} {cmdab:dec}    To set the number of decimals used in the display of results. {p_end}

{p 0 4} {cmdab:dste}    To display the standard errors, between parentheses under the estimates: dste(1), by default. With dste(0), they are not displayed. {p_end}


{p 2 8} {cmd:dgra}   Select "1" to display the graph of the decomposition: one bar for the poverty component of each group, then the population component, and their sum, the change in the index. By default, no graph. {p_end}

{p 2 8} {cmd:sgra}   To save the graph in Stata format (*.gph), indicate the name of the file. {p_end}

{p 2 8} {cmd:egra}   To export the graph (*.png, *.pdf, *.eps...), indicate the name of the file. {p_end}

{p 2 8} {cmd:gcol}   The colours: gcol(soft), by default; gcol(vivid); or gcol(gray), for printing. A number from 1 to 100 is their intensity, and 100 the full colour: gcol(soft 60), or gcol(60) for the vivid colours. {p_end}

{p 2 4} With a graph, the options of {help twoway} are accepted, for example title() or ytitle(). To draw your own results in the same way, see {help decgraph}. {p_end}

{title:Examples}

{p 4 4 2}Each example runs by a click on the blue links under it: in the Command window, or in the dialog box filled with the same options.{p_end}

{p 0 4}{cmd:Example 1:}  The change of the headcount between 1994 and 1998, split by the sex of the head.{p_end}

sysuse bkf94I, clear
save file_1994, replace
sysuse bkf98I, clear
save file_1998, replace
dfgtg2d exppc exppcz, file1(file_1994.dta) hsize1(size) file2(file_1998.dta) hsize2(size) alpha(0) pline(40000) hgroup(sex) ref(0)

{txt}      ({stata "dasp_examples ex_dfgtg2d_01"    :example 1: click to run in command window})
{txt}      ({stata "dasp_examples ex_dfgtg2d_db_01" :example 1: click to run in dialog box})


{p 0 4}{cmd:Example 2:}  The same by area, at the line of 41,099 francs, with a graph.{p_end}

sysuse bkf94I, clear
save file_1994, replace
sysuse bkf98I, clear
save file_1998, replace
dfgtg2d exppc exppcz, file1(file_1994.dta) hsize1(size) file2(file_1998.dta) hsize2(size) alpha(0) pline(41099) hgroup(zone) ref(0) dgra(1)

{txt}      ({stata "dasp_examples ex_dfgtg2d_02"    :example 2: click to run in command window})
{txt}      ({stata "dasp_examples ex_dfgtg2d_db_02" :example 2: click to run in dialog box})

{title:Authors}
Abdelkrim Araar
Jean-Yves Duclos


{title:Contact}
If you note any problems, please contact {bf:Abdelkrim Araar:} {browse "mailto:aabd@ecn.ulaval.ca"}

