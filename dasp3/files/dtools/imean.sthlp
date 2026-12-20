{smcl}
{* August 2021}{...}
{hline}
{hi:DASP 3.10 : Distributive Analysis Stata Package}{right:{bf:PEP}}
help for {hi:imean }{right:Dialog box:  {bf:{dialog imean}}}
{hline}

{title:Mean} 

{p 8 10}{cmd:imean}  {it:varlist}  {cmd:,} 
[   
{cmd:HSize(}{it:varname}{cmd:)} 
{cmd:HGroup(}{it:varname}{cmd:)} 
{cmd:LEVEL(}{it:real}{cmd:)}
{cmd:CONF(}{it:string}{cmd:)} 
{cmd:DEC(}{it:int}{cmd:)}
 {cmd:DGRA(}{it:int}{cmd:)} {cmd:SRES(}{it:string}{cmd:)} {cmd:SGRA(}{it:string}{cmd:)} {cmd:EGRA(}{it:string}{cmd:)} {cmd:GCOL(}{it:string}{cmd:)} {cmd:INTErval} {cmd:KEEPorder} {cmd:noVALues}
]
 

{p}where {p_end}
{p 8 8} {cmd:varlist} is a list of variables. {p_end}


{title:Version} 15.0 and higher.

Users should set their surveys' sampling design before using this module 
(and then save their data files). If the sampling design is not set, simple random sampling (SRS) will be automatically assigned 
by default. {cmd:imean} estimates the mean and its standard error. {p_end}


{title:Description} 
{p}{cmd:Distribution:} To estimate the mean. 

{title:Options}

{p 0 4} {cmdab:hsize}   Household size. For example, to compute the mean at the individual level, one will want to weight household-level observations by household size (in addition to sampling weights, best set in survey design). {p_end}

{p 0 4} {cmdab:hgroup}   Variable that captures a socio-demographic group. For example, this variable could equal 1 for rural households and 2 for urban ones. When this option is used, the associated varlist should contain only one variable. {p_end}

{p 0 4} {cmdab:level}   To set the confidence level of the confidence interval to be produced. {p_end}

{p 0 4} {cmdab:conf}     To set the type of confidence interval desired: "ts" for two-sided, "lb" for lower-bounded and "ub" for upper-bounded.{p_end}

{p 0 4} {cmdab:dec}    To set the number of decimals used in the display of results. {p_end}

{title:Options of the graph:}

{p 2 8} {cmd:dgra}   The type of the graph of the estimates: 1 for a point and a line, the estimate and its confidence interval; 2 for horizontal bars; 3 for vertical bars. With groups, the population is apart. By default, no graph. {p_end}

{p 2 8} {cmd:interval}   With dgra(2) or dgra(3), the confidence intervals are drawn on the bars too. {p_end}

{p 2 8} {cmd:sres}   To keep the estimates in a Stata file, indicate its name. The command {help indgraph} compares several of these files in one graph, for example two years. {p_end}

{p 2 8} {cmd:sgra}   To save the graph in Stata format (*.gph), indicate the name of the file. {p_end}

{p 2 8} {cmd:egra}   To export the graph (*.png, *.pdf, *.eps...), indicate the name of the file. {p_end}

{p 2 8} {cmd:gcol}   The colours: gcol(soft), by default; gcol(vivid); or gcol(gray), for printing. A number from 1 to 100 is their intensity, and 100 the full colour: gcol(soft 60), or gcol(60) for the vivid colours. {p_end}

{p 2 8} {cmd:keeporder}   The groups in the order of their codes. By default, the largest estimate comes first. {p_end}

{p 2 8} {cmd:novalues}   Without the numbers at the right of the intervals. {p_end}

{p 2 4} With a graph, the options of {help twoway} are accepted, for example title() or ytitle(). {p_end}

{title:Examples}
sysuse bkf98I, replace 
imean exppc, hsize(size) hgroup(gse) conf(lb)

sysuse bkf94I, clear
imean exppc, hsize(size) hgroup(gse) dgra(1)


{title:Authors}
Abdelkrim Araar
Jean-Yves Duclos


{title:Contact}
If you note any problems, please contact {bf:Abdelkrim Araar:} {browse "mailto:aabd@ecn.ulaval.ca"}
