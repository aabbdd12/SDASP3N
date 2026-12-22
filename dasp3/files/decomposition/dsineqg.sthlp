{smcl}
{* August 2021}{...}
{hline}
{hi:DASP 3.10 : Distributive Analysis Stata Package}{right:{bf:PEP}}
help for {hi:dsineqg }{right:Dialog box:  {bf:{dialog dsineqg}}}
{hline}

{title: Decomposition of inequality indices by population groups} 

{p 8 10}{cmd:dsineqg}  {it:varlist}  {cmd:,} [ 
{cmd:HSize(}{it:varname}{cmd:)} 
{cmd:HGroup(}{it:varname}{cmd:)} 
{cmd:Index(}{it:string}{cmd:)}
{cmd:EPSilon(}{it:real}{cmd:)}
{cmd:THETA(}{it:real}{cmd:)}
{cmd:DEC(}{it:string}{cmd:)}
 {cmd:DGRA(}{it:int}{cmd:)} {cmd:GVAL(}{it:string}{cmd:)} {cmd:SGRA(}{it:string}{cmd:)} {cmd:EGRA(}{it:string}{cmd:)} {cmd:GCOL(}{it:string}{cmd:)}
 ]
 

{p}where {p_end}
{p 8 8} {cmd:varlist} is the variable of interest (income or consumption). {p_end}


{title:Version} 15.0 and higher.

{title:Description}
{p} The command {cmd:dsineqg} decomposes inequality indices by population groups. 
The decomposition is performed using the Shapley value. The user can select among the following inequality indices {p_end}
{p 4 8}{inp:. Gini}{p_end}
{p 4 8}{inp:. Atkinson}{p_end}
{p 4 8}{inp:. Coefficient of variation}{p_end}
{p 4 8}{inp:. Generalised entropy}{p_end}
{title:Options}

{p 0 4} {cmdab:hsize}          Household size. For example, to compute poverty at the individual level, one will want to weight household-level observations by household size (in addition to sampling
weights, best set in survey design). {p_end}

{p 0 4} {cmdab:hgroup}   Variable that captures a socio-demographic group. For example, this variable could equal 1 for rural households and 2 for urban ones. When this option is used, the associated
varlist should contain only one variable. If the values of the variable {it:hgroup} are labelled, the graphs that will be produced will automatically show these labels.  {p_end}
  
{p 0 4} {cmdab:index}    To select the inequality index. By default, the Gini index is used.   {p_end}

{p 4 8}{inp:. gini:  Gini}{p_end}
{p 4 8}{inp:. atk :  Atkinson}{p_end}
{p 4 8}{inp:. cvar:  Coefficient of variation}{p_end}
{p 4 8}{inp:. ge  :  Generalised entropy}{p_end}

{p 0 4} {cmdab:epsilon}    To set the Atkinson parameter (epsilon), if this index is selected. By default, epsilon=0.5.   {p_end}

{p 0 4} {cmdab:theta}    To set the generalised entropy parameter (theta), if this index is selected. By default, theta=0.5.   {p_end}

{p 0 4} {cmdab:dec}            To set the number of decimals used in the display of results. {p_end}

{p 2 8} {cmd:dgra}   The type of the graph of the decomposition: 1 for a histogram, 2 for squares (the area is the share), 3 for a pie, 4 for a ring. The graph shows the contribution of each group and
the part between the groups. By default, no graph. {p_end}

{p 2 8} {cmd:gval}   Where the shares are written: gval(legend), in the legend; or gval(graph), on the graph. A part that is too small for its number keeps it in the legend. By default, on the graph
with the squares, and in the legend with the others. {p_end}

{p 2 8} {cmd:sgra}   To save the graph in Stata format (*.gph), indicate the name of the file. {p_end}

{p 2 8} {cmd:egra}   To export the graph (*.png, *.pdf, *.eps...), indicate the name of the file. {p_end}

{p 2 8} {cmd:gcol}   The colours: gcol(soft), by default; gcol(vivid); or gcol(gray), for printing. A number from 1 to 100 is their intensity, and 100 the full colour: gcol(soft 60), or gcol(60) for the vivid colours. {p_end}

{p 2 4} With a graph, the options of {help twoway} are accepted, for example title() or ytitle(). To draw your own results in the same way, see {help decgraph}. {p_end}

{title:Examples}

{p 4 4 2}Each example runs by a click on the blue links under it: in the Command window, or in the dialog box filled with the same options.{p_end}

{p 0 4}{cmd:Example 1:}  The index of Atkinson (epsilon = 0.5) split between the socio-economic groups.{p_end}

sysuse bkf98I, clear
dsineqg exppcz, hgroup(gse) index(atk) epsilon(0.5) hsize(size)

{txt}      ({stata "dasp_examples ex_dsineqg_01"    :example 1: click to run in command window})
{txt}      ({stata "dasp_examples ex_dsineqg_db_01" :example 1: click to run in dialog box})


{p 0 4}{cmd:Example 2:}  The Gini index, with a graph.{p_end}

sysuse bkf94I, clear
dsineqg exppc, hgroup(gse) hsize(size) index(gini) dgra(1)

{txt}      ({stata "dasp_examples ex_dsineqg_02"    :example 2: click to run in command window})
{txt}      ({stata "dasp_examples ex_dsineqg_db_02" :example 2: click to run in dialog box})

{title:Reference(s)}
{p 4 4 2} Abdelkrim Araar and Jean-Yves Duclos (2008), {browse "https://dad.ecn.ulaval.ca/pdf_files/shap_dec_aj.pdf":An algorithm for computing the Shapley Value}, Mimeo, PEP and CIRPEE, Universite Laval. {p_end} 
{p 4 4 2} Abdelkrim Araar, (2006).
{browse  "http://ideas.repec.org/p/lvl/lacicr/0602.html": On the Decomposition of the Gini Coefficient: an Exact Approach, with an Illustration Using Cameroonian Data}, Cahiers de recherche 0602,
CIRPEE.  {p_end} 


{title:Authors}
Abdelkrim Araar
Jean-Yves Duclos


{title:Contact}
If you note any problems, please contact {bf:Abdelkrim Araar:} {browse "mailto:aabd@ecn.ulaval.ca"}
