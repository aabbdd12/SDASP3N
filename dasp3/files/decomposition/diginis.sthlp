{smcl}
{* August 2021}{...}
{hline}
{hi:DASP 3.10 : Distributive Analysis Stata Package}{right:{bf:PEP}}
help for {hi:diginis }{right:Dialog box:  {bf:{dialog diginis}}}
{hline}

{title: Decomposition of the Gini index of inequality by income sources} 

{p 8 10}{cmd:diginis}  {it:varlist}  {cmd:,} [ 
{cmd:HSize(}{it:varname}{cmd:)} 
{cmd:APPR(}{it:string}{cmd:)} 
{cmd:SAPPR(}{it:string}{cmd:)} 
{cmd:TYPE(}{it:string}{cmd:)}
{cmd:XFIL(}{it:string}{cmd:)}
{cmd:XSHE(}{it:string}{cmd:)}
{cmd:MODREP(}{it:string}{cmd:)}
{cmd:DEC(}{it:int}{cmd:)}
{cmd:DSTE(}{it:int}{cmd:)}
{cmd:ETHIC(}{it:string}{cmd:)}
 {cmd:DGRA(}{it:int}{cmd:)} {cmd:GVAL(}{it:string}{cmd:)} {cmd:SGRA(}{it:string}{cmd:)} {cmd:EGRA(}{it:string}{cmd:)} {cmd:GCOL(}{it:string}{cmd:)}
 ]
 

{p}where {p_end}
{p 8 8} {cmd:varlist} is a list of variables (income sources). {p_end}


{title:Version} 15.0 and higher.

{title:Description}
The command {cmd:diginis} decomposes the Gini index of inequality by income sources and provides standard errors on the elements of the decomposition.

{title:Remark}
{p}Users should set their surveys' sampling design before using this module  (and save their data files). If the sampling design is not set, simple random sampling (SRS) will be automatically assigned  by default. {p_end}


{title:Options}

{p 2 4} {cmdab:hsize}        Household size. For example, to compute inequality at the individual level, one will want to weight household-level observations by household size (in addition to sampling
weights, best set in survey design). {p_end}

{p 2 4} {cmdab:appr}         By default, Rao's approach (1969) is used. To use the Lerman and Yitzhaki (1985) approach, choose appr(lay). To use the Araar (2006) approach, choose the option appr(ara).
For the Shapley approach, use the option appr(sha). {p_end}
 
{p 2 4} {cmdab:type}         If "abs" is selected, the decomposed index is the absolute Gini index. {p_end}

{p 2 4} {cmdab:sappr}        This option is for the Shapley approach. By default, when a component is missing from a set, we replace it by its mean value. To replace it by zero, select the option sappr(zero). {p_end}

{p 2 4} {cmdab:dec}          To set the number of decimals used in the display of results. {p_end}

{p 2 4} {cmdab:ethic}    The households with the same value of the total, which ranks them. By default, they keep the order of the data. With ethic(balanced), they receive the same rank: the share of
the population with a lower value, plus half of the share of the population with this value. They share their ethical weights: the result does not depend on the order of the data. {p_end}

{p 2 4} {cmdab:dste}         If "0" is selected, standard errors are not displayed. {p_end}

{p 2 8} {cmd:xshe}   To indicate the name of the sheet of the Excel file. {p_end}

{p 2 8} {cmd:xtit}   To indicate the name of the table of the Excel file. {p_end}

{p 2 8} {cmd:modrep}   Add the option modrep(modify) to modify the Excel file instead of replacing it. {p_end}

{p 2 8} {cmd:dgra}   The type of the graph of the decomposition: 1 for a histogram, 2 for squares (the area is the share), 3 for a pie, 4 for a ring. The graph shows the contribution of each source;
the histogram also gives its share of the income. By default, no graph. {p_end}

{p 2 8} {cmd:gval}   Where the shares are written: gval(legend), in the legend; or gval(graph), on the graph. A part that is too small for its number keeps it in the legend. By default, on the graph
with the squares, and in the legend with the others. {p_end}

{p 2 8} {cmd:sgra}   To save the graph in Stata format (*.gph), indicate the name of the file. {p_end}

{p 2 8} {cmd:egra}   To export the graph (*.png, *.pdf, *.eps...), indicate the name of the file. {p_end}

{p 2 8} {cmd:gcol}   The colours: gcol(soft), by default; gcol(vivid); or gcol(gray), for printing. A number from 1 to 100 is their intensity, and 100 the full colour: gcol(soft 60), or gcol(60) for the vivid colours. {p_end}

{p 2 4} With a graph, the options of {help twoway} are accepted, for example title() or ytitle(). To draw your own results in the same way, see {help decgraph}. {p_end}

{title:Examples}

{p 4 4 2}Each example runs by a click on the blue links under it: in the Command window, or in the dialog box filled with the same options.{p_end}

{p 0 4}{cmd:Example 1:}  The Gini index split between three sources of income.{p_end}

sysuse Nigeria_2004I, clear
diginis source1 source2 source3, hsize(hhsize)

{txt}      ({stata "dasp_examples ex_diginis_01"    :example 1: click to run in command window})
{txt}      ({stata "dasp_examples ex_diginis_db_01" :example 1: click to run in dialog box})


{p 0 4}{cmd:Example 2:}  The same by the Shapley approach.{p_end}

sysuse Nigeria_2004I, clear
diginis source1 source2 source3, hsize(hhsize) appr(sha)

{txt}      ({stata "dasp_examples ex_diginis_02"    :example 2: click to run in command window})
{txt}      ({stata "dasp_examples ex_diginis_db_02" :example 2: click to run in dialog box})


{p 0 4}{cmd:Example 3:}  The six sources, with a graph.{p_end}

sysuse Nigeria_2004I, clear
diginis source1-source6, hsize(hhsize) dgra(1)

{txt}      ({stata "dasp_examples ex_diginis_03"    :example 3: click to run in command window})
{txt}      ({stata "dasp_examples ex_diginis_db_03" :example 3: click to run in dialog box})

{title:Reference(s)}
{p 4 4 2} Araar Abdelkrim (2006_a).
{browse "https://papers.ssrn.com/sol3/papers.cfm?abstract_id=877147":On the Decomposition of the Gini Coefficient: an Exact Approach, with an Illustration Using Cameroonian Data}, Mimeo, CIRPEE and
PEP, Universite Laval. {p_end}
{p 4 4 2} Araar Abdelkrim (2006_b). {browse "https://dad.ecn.ulaval.ca/technical_notes/note12/Ref/ABS_GINI_Araar.pdf":The Absolute Gini Coefficient: Decomposition and Stochastic Dominance}, Mimeo, CIRPEE and PEP, Universite Laval. {p_end}
{p 4 4 2} Lerman, R. I. , and S. Yitzhaki. "Income Inequality Effects by Income Source: A New Approach and Applications to the United States." Review of Economics and Statistics 67 (1985): 151-56. {p_end}
{p 4 4 2} Abdelkrim Araar and Jean-Yves Duclos (2008), {browse "https://dad.ecn.ulaval.ca/pdf_files/shap_dec_aj.pdf":An algorithm for computing the Shapley Value}, Mimeo, PEP and CIRPEE, Universite Laval. {p_end} 

{title:Authors}
Abdelkrim Araar
Jean-Yves Duclos


{title:Contact}
If you note any problems, please contact {bf:Abdelkrim Araar:} {browse "mailto:aabd@ecn.ulaval.ca"}
