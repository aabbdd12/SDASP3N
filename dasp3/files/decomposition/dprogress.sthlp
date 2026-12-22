{smcl}
{* August 2021}{...}
{hline}
{hi:DASP 3.10 : Distributive Analysis Stata Package}{right:{bf:PEP}}
help for {hi:dprogress }{right:Dialog box:  {bf:{dialog dprogress}}}
{hline}

{title:Decomposition of the Kakwani index of progressivity by tax sources} 

{p 8 10}{cmd:dprogress}  {it:varlist}  {cmd:,} [ 
{cmd:GROSSINC(}{it:varname}{cmd:)} 
{cmd:HSize(}{it:varname}{cmd:)} 
{cmd:TYPE(}{it:string}{cmd:)}
{cmd:DSTE(}{it:int}{cmd:)}
{cmd:DEC(}{it:int}{cmd:)}
{cmd:XFIL(}{it:string}{cmd:)}
{cmd:XSHE(}{it:string}{cmd:)}
 {cmd:DGRA(}{it:int}{cmd:)} {cmd:SGRA(}{it:string}{cmd:)} {cmd:EGRA(}{it:string}{cmd:)} {cmd:GCOL(}{it:string}{cmd:)}
 ]


{p}where {p_end}
{p 8 8} {cmd:varlist} is a list of names of the tax variables. {p_end}


{title:Version} 15.0 and higher.

{title:Description}
The command {cmd:dprogress} decomposes the Kakwani progressivity index  by tax sources.

{title:Remark}
{p}Users should set their surveys' sampling design before using this module  (and save their data files). If the sampling design is not set, simple random sampling (SRS) will be automatically assigned  by default. {p_end}


{title:Options}

{p 2 8} {cmdab:hsize}        Household size. For example, to compute inequality at the individual level, one will want to weight household-level observations by household size (in addition to sampling
weights, best set in survey design). {p_end}

{p 2 8} {cmdab:dec}          To set the number of decimals used in the display of results. {p_end}

{p 2 8} {cmdab:dste}         If "0" is selected, standard errors are not displayed. {p_end}

{p 2 8} {cmd:xshe}   To indicate the name of the sheet of the Excel file. {p_end}

{p 2 8} {cmd:xtit}   To indicate the name of the table of the Excel file. {p_end}

{p 2 8} {cmd:xlan}   Select "fr" for the titles of the Excel file in French. {p_end}


{p 2 8} {cmd:dgra}   Select "1" to display the graph of the decomposition: one bar for each tax, its contribution to the Kakwani index. By default, no graph. {p_end}

{p 2 8} {cmd:sgra}   To save the graph in Stata format (*.gph), indicate the name of the file. {p_end}

{p 2 8} {cmd:egra}   To export the graph (*.png, *.pdf, *.eps...), indicate the name of the file. {p_end}

{p 2 8} {cmd:gcol}   The colours: gcol(soft), by default; gcol(vivid); or gcol(gray), for printing. A number from 1 to 100 is their intensity, and 100 the full colour: gcol(soft 60), or gcol(60) for the vivid colours. {p_end}

{p 2 4} With a graph, the options of {help twoway} are accepted, for example title() or ytitle(). {p_end}

{marker results}{...}
{title:Stored results}

{pstd}
{cmd:dprogress} stores in {cmd:e()} the estimates of its tables, in their order: {cmd:e(b)} and {cmd:e(se)}, the estimates and their standard errors, and {cmd:e(table)}, with the rows b, se, t, pvalue, ll, ul, df and crit, as the {cmd:r(table)} of Stata. The names come from the tables: the row, after the column as an equation when a table has several columns of estimates. After Example 1, the first one is {cmd:Tax_Share:IVA_en_Comida_y_Bebidas_con_equi}: {cmd:display _b[Tax_Share:IVA_en_Comida_y_Bebidas_con_equi]} gives the estimate, {cmd:display _se[Tax_Share:IVA_en_Comida_y_Bebidas_con_equi]} its standard error. Also {cmd:e(df_r)}, {cmd:e(level)}, {cmd:e(conf)}, {cmd:e(cmd)}, {cmd:e(cmdline)} and {cmd:e(title)}. The estimates of the user (a regression, for example) are put aside while {cmd:dprogress} runs: they come back when it leaves no table of estimates.{p_end}


{title:Examples}

{p 4 4 2}Each example runs by a click on the blue links under it: in the Command window, or in the dialog box filled with the same options.{p_end}

{p 0 4}{cmd:Example 1:}  The progressivity of the value added tax, split between ten groups of goods.{p_end}

sysuse vat_source_mx_2012, clear
svyset _n [pweight=factor_hog]
dprogress iva1_eq iva2_eq iva3_eq iva4_eq iva5_eq iva6_eq iva7_eq iva8_eq iva9_eq iva10_eq, grossinc(Xeq_12) dste(0)

{txt}      (Example 1: {stata "dasp_examples ex_dprogress_01":Run in Command Window} || {stata "dasp_examples ex_dprogress_db_01":Run in Dialog Box})


{p 0 4}{cmd:Example 2:}  The same, with a graph.{p_end}

sysuse vat_source_mx_2012, clear
svyset _n [pweight=factor_hog]
dprogress iva1_eq-iva10_eq, grossinc(Xeq_12) dgra(1)

{txt}      (Example 2: {stata "dasp_examples ex_dprogress_02":Run in Command Window} || {stata "dasp_examples ex_dprogress_db_02":Run in Dialog Box})

{title:Authors}
Abdelkrim Araar


{title:Contact}
If you note any problems, please contact {bf:Abdelkrim Araar:} {browse "mailto:aabd@ecn.ulaval.ca"}

{title:Reference(s)}
{p 0 4 2}Huesca, Luis & Araar, Abdelkrim (2014).
{browse  "https://www.researchgate.net/publication/260124997_Progressivity_of_Taxes_and_Transfers_The_Mexican_Case_2012" : Progressivity of Taxes and Transfers: The Mexican Case 2012}. SSRN Electronic
Journal. 10.2139/ssrn.2408682. {p_end}



