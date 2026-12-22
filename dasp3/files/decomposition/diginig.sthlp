{smcl}
{* August 2021}{...}
{hline}
{hi:DASP 3.10 : Distributive Analysis Stata Package}{right:{bf:PEP}}
help for {hi:diginig }{right:Dialog box:  {bf:{dialog diginig}}}
{hline}

{title: Decomposition of Gini index of inequality by groups} 

{p 8 10}{cmd:diginig}  {it:varname}  {cmd:,} [ 
{cmd:HSize(}{it:varname}{cmd:)} 
{cmd:HGroup(}{it:varname}{cmd:)}  
{cmd:TYPE(}{it:string}{cmd:)} 
{cmd:XFIL(}{it:string}{cmd:)}
{cmd:XSHE(}{it:string}{cmd:)}
{cmd:MODREP(}{it:string}{cmd:)}
{cmd:DEC(}{it:int}{cmd:)}
{cmd:DSTE(}{it:int}{cmd:)}
 {cmd:DGRA(}{it:int}{cmd:)} {cmd:GVAL(}{it:string}{cmd:)} {cmd:SGRA(}{it:string}{cmd:)} {cmd:EGRA(}{it:string}{cmd:)} {cmd:GCOL(}{it:string}{cmd:)}
 ]
 

{p}where {p_end}
{p 8 8} {cmd:varname} is the variable of interest (e.g., income per capita). {p_end}


{title:Version} 15.0 and higher.

{title:Description}
  {cmd:diginig} decomposes the Gini index of inequality by groups and provides standard errors on the elements of the decomposition.

{title:Remark}
{p}Users should set their surveys' sampling design before using this module  (and then save their data files). If the sampling design is not set, simple random sampling (SRS) will be automatically assigned  by default. {p_end}


{title:Options}

{p 2 4} {cmdab:hsize}        Household size. For example, to compute inequality at the individual level, one will want to weight household-level observations by household size (in addition to sampling
weights, best set in survey design). {p_end}

{p 2 4} {cmdab:hgroup}       Variable that captures the socio-demographic group to be used in the decomposition. For example, for an urban-rural decomposition of poverty, this variable could equal 1
for rural households and 2 for urban ones. The associated varlist should contain only one variable. {p_end}

{p 2 4} {cmdab:type}         If "abs" is selected, the decomposed index is the absolute Gini index. {p_end}

{p 2 4} {cmdab:dec}          To set the number of decimals used in the display of results. {p_end}

{p 2 4} {cmdab:dste}         If "0" is selected, standard errors are not displayed. {p_end}

{p 2 8} {cmd:xfil}   To indicate the name of the Excel file that will be used to save the results. {p_end}

{p 2 8} {cmd:xshe}   To indicate the name of the sheet of the Excel file. {p_end}

{p 2 8} {cmd:xtit}   To indicate the name of the table of the Excel file. {p_end}

{p 2 8} {cmd:modrep}   Add the option modrep(modify) to modify the Excel file instead of replacing it. {p_end}


{p 2 8} {cmd:dgra}   The type of the graph of the decomposition: 1 for a histogram, 2 for squares (the area is the share), 3 for a pie, 4 for a ring. The graph shows the contribution of each group,
the part between the groups and the overlap; the histogram also gives the share of each group in the population. By default, no graph. {p_end}

{p 2 8} {cmd:gval}   Where the shares are written: gval(legend), in the legend; or gval(graph), on the graph. A part that is too small for its number keeps it in the legend. By default, on the graph
with the squares, and in the legend with the others. {p_end}

{p 2 8} {cmd:sgra}   To save the graph in Stata format (*.gph), indicate the name of the file. {p_end}

{p 2 8} {cmd:egra}   To export the graph (*.png, *.pdf, *.eps...), indicate the name of the file. {p_end}

{p 2 8} {cmd:gcol}   The colours: gcol(soft), by default; gcol(vivid); or gcol(gray), for printing. A number from 1 to 100 is their intensity, and 100 the full colour: gcol(soft 60), or gcol(60) for the vivid colours. {p_end}

{p 2 4} With a graph, the options of {help twoway} are accepted, for example title() or ytitle(). To draw your own results in the same way, see {help decgraph}. {p_end}

{title:Examples}

{p 4 4 2}Each example runs by a click on the blue links under it: in the Command window, or in the dialog box filled with the same options.{p_end}

{p 0 4}{cmd:Example 1:}  The Gini index split between the socio-economic groups.{p_end}

sysuse bkf98I, clear
diginig exppc, hgroup(gse) hsize(size) dec(4)

{txt}      ({stata "dasp_examples ex_diginig_01"    :example 1: click to run in command window})
{txt}      ({stata "dasp_examples ex_diginig_db_01" :example 1: click to run in dialog box})


{p 0 4}{cmd:Example 2:}  The same between the towns and the villages, with a graph.{p_end}

sysuse bkf94I, clear
diginig exppc, hgroup(zone) hsize(size) dgra(4)

{txt}      ({stata "dasp_examples ex_diginig_02"    :example 2: click to run in command window})
{txt}      ({stata "dasp_examples ex_diginig_db_02" :example 2: click to run in dialog box})

{title:Reference(s)}
{p 4 4 2} Araar Abdelkrim (2006).
{browse "https://papers.ssrn.com/sol3/papers.cfm?abstract_id=877147":On the Decomposition of the Gini Coefficient: an Exact Approach, with an Illustration Using Cameroonian Data}, Mimeo, CIRPEE and
PEP, Universite Laval. {p_end}

{title:Authors}
Abdelkrim Araar
Jean-Yves Duclos


{title:Contact}
If you note any problems, please contact {bf:Abdelkrim Araar:} {browse "mailto:aabd@ecn.ulaval.ca"}



