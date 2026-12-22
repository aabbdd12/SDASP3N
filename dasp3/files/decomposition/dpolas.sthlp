{smcl}
{* August 2021}{...}
{hline}
{hi:DASP 3.10 : Distributive Analysis Stata Package}{right:{bf:PEP}}
help for {hi:dpolas }{right:Dialog box:  {bf:{dialog dpolas}}}
{hline}

{title:Decomposition of the Duclos, Esteban and Ray polarization index by income sources} 

{p 8 10}{cmd:dpolas}  {it:varlist}  {cmd:,} 
[   
{cmd:HSize(}{it:varname}{cmd:)} 
{cmd:HGroup(}{it:varname}{cmd:)} 
{cmd:ALpha(}{it:real}{cmd:)}
{cmd:FAST(}{it:int}{cmd:)}
{cmd:DEC(}{it:int}{cmd:)} 
{cmd:ETHIC(}{it:string}{cmd:)}
 {cmd:DGRA(}{it:int}{cmd:)} {cmd:GVAL(}{it:string}{cmd:)} {cmd:SGRA(}{it:string}{cmd:)} {cmd:EGRA(}{it:string}{cmd:)} {cmd:GCOL(}{it:string}{cmd:)}
 ]
 

{p}where {p_end}
{p 8 8} {cmd:varlist} is a list of variables (income components or income sources). {p_end}

{title:Version} 15.0 and higher.

{title:Description}
{p} This module can be used to perform a decomposition of the DER polarization index (see reference 2) by income sources. {p_end} 
{p} Users should set their surveys' sampling design before using this module (and save their data files). If the sampling design is not set, simple random sampling (SRS) will be automatically assigned by default. {p_end}


{title:Options}

{p 0 4} {cmdab:hsize}   Household size. For example, to compute polarization at the individual level, one will want to weight household-level observations by household size (in addition to sampling
weights, best set in survey design). {p_end}

{p 0 4} {cmdab:hgroup}   Variable that identifies the socio-demographic groups. For example, this variable could equal 1 for rural households and 2 for urban ones. When this option is used, the
associated varlist should contain only one variable. {p_end}

{p 0 4} {cmdab:alpha}   The parameter alpha (see references). {p_end}

{p 0 4} {cmdab:fast}    Kept for the programs written for earlier versions. The density at every observation is now computed exactly and quickly, even with large data sets: fast(1) and fast(0) give the same results. {p_end}

{p 0 4} {cmdab:dec}    To set the number of decimals used in the display of results. {p_end}

{p 0 4} {cmdab:ethic}    The households with the same value of the total, which ranks them. By default, they keep the order of the data. With ethic(balanced), they receive the same rank: the share of
the population with a lower value, plus half of the share of the population with this value. They share their ethical weights: the result does not depend on the order of the data. {p_end}

{p 2 8} {cmd:dgra}   The type of the graph of the decomposition: 1 for a histogram, 2 for squares (the area is the share), 3 for a pie, 4 for a ring. The graph shows the contribution of each source;
the histogram also gives its share of the income. By default, no graph. {p_end}

{p 2 8} {cmd:gval}   Where the shares are written: gval(legend), in the legend; or gval(graph), on the graph. A part that is too small for its number keeps it in the legend. By default, on the graph
with the squares, and in the legend with the others. {p_end}

{p 2 8} {cmd:sgra}   To save the graph in Stata format (*.gph), indicate the name of the file. {p_end}

{p 2 8} {cmd:egra}   To export the graph (*.png, *.pdf, *.eps...), indicate the name of the file. {p_end}

{p 2 8} {cmd:gcol}   The colours: gcol(soft), by default; gcol(vivid); or gcol(gray), for printing. A number from 1 to 100 is their intensity, and 100 the full colour: gcol(soft 60), or gcol(60) for the vivid colours. {p_end}

{p 2 4} With a graph, the options of {help twoway} are accepted, for example title() or ytitle(). To draw your own results in the same way, see {help decgraph}. {p_end}

{title:References}  

{p 4 4 2} 1_ Araar Abdelkrim (2008) {browse "https://ideas.repec.org/p/lvl/lacicr/0806.html":On the Decomposition of Polarization Indices: Illustrations with Chinese and Nigerian Household Surveys}, CIRPEE W.P. 08-06 {p_end}

{p 4 4 2} 2_ Duclos, Esteban and Ray (2004)  {browse "https://ideas.repec.org/a/ecm/emetrp/v72y2004i6p1737-1772.html":Polarization: Concepts, Measurement, Estimation}, Econometrica 72(6), 1737-1772 (2004){p_end}



{marker results}{...}
{title:Stored results}

{pstd}
{cmd:dpolas} stores in {cmd:e()} the estimates of its tables, in their order: {cmd:e(b)} and {cmd:e(se)}, the estimates and their standard errors, and {cmd:e(table)}, with the rows b, se, t, pvalue, ll, ul, df and crit, as the {cmd:r(table)} of Stata. The names come from the tables: the row, after the column as an equation when a table has several columns of estimates. After Example 1, the first one is {cmd:Income_Share:source1}: {cmd:display _b[Income_Share:source1]} gives the estimate, {cmd:display _se[Income_Share:source1]} its standard error. Also {cmd:e(df_r)}, {cmd:e(level)}, {cmd:e(conf)}, {cmd:e(cmd)}, {cmd:e(cmdline)} and {cmd:e(title)}. The estimates of the user (a regression, for example) are put aside while {cmd:dpolas} runs: they come back when it leaves no table of estimates.{p_end}


{title:Examples}

{p 4 4 2}Each example runs by a click on the blue links under it: in the Command window, or in the dialog box filled with the same options.{p_end}

{p 0 4}{cmd:Example 1:}  The polarization index split between the six sources of income.{p_end}

sysuse Nigeria_2004I, clear
dpolas source1-source6, hsize(hhsize)

{txt}      (Example 1: {stata "dasp_examples ex_dpolas_01":Run in Command Window} || {stata "dasp_examples ex_dpolas_db_01":Run in Dialog Box})


{p 0 4}{cmd:Example 2:}  The same, with a graph.{p_end}

sysuse Nigeria_2004I, clear
dpolas source1-source6, hsize(hhsize) dgra(1)

{txt}      (Example 2: {stata "dasp_examples ex_dpolas_02":Run in Command Window} || {stata "dasp_examples ex_dpolas_db_02":Run in Dialog Box})

{title:Authors}
Abdelkrim Araar
Jean-Yves Duclos


{title:Contact}
If you note any problems, please contact {bf:Abdelkrim Araar:} {browse "mailto:aabd@ecn.ulaval.ca"}
