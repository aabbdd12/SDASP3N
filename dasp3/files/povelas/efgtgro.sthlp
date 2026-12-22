{smcl}
{* August 2021}{...}
{hline}
{hi:DASP 3.10 : Distributive Analysis Stata Package}{right:{bf:PEP}}
help for {hi:efgtgro }{right:Dialog box:  {bf:{dialog efgtgro}}}
{hline}

{title:Description}
{p 8 8} The module {cmd:efgtgro} estimates the FGT semi-elasticity and elasticity with respect to growth.  The user can select among the following approaches to perform the estimation: {p_end}
{p 4 8}{inp:[1] Analytical;}{p_end}
{p 4 8}{inp:[2] Simulated -counterfactual-;}{p_end}
{p 4 8}{inp:[3] Parametrized (Log normal distribution of incomes);}{p_end}
{p 4 8}{inp:[4] Numerical (Kernel density estimation).}{p_end}

{p 4 8} For more details, consult the following reference: {p_end}

{p 4 4 2} Araar Abdelkrim (2012). {browse "https://ideas.repec.org/p/lvl/lacicr/1222.html":Expected poverty changes with economic growth and redistribution}, CIRPEE W.P. 12-22, Université Laval. {p_end}


{title:Syntax}
{p 8 10}{cmd:efgtgro}  {it:varlist}  {cmd:,} [ 
{cmd:HSize(}{it:varname}{cmd:)} 
{cmd:HGroup(}{it:varname}{cmd:)} 
{cmd:PLine(}{it:real}{cmd:)}  
{cmd:ALpha(}{it:real}{cmd:)} 
{cmd:EST(}{it:string}{cmd:)} 
{cmd:APPR(}{it:string}{cmd:)} 
{cmd:PERC(}{it:real}{cmd:)} 
{cmd:DEC(}{it:int}{cmd:)} 
{cmd:MIN(}{it:real}{cmd:)} 
{cmd:MAX(}{it:real}{cmd:)}  
{cmd:LRES(}{it:int}{cmd:)} 
{cmd:SRES(}{it:string}{cmd:)}
{cmd:DGRA(}{it:string}{cmd:)} 
{cmd:SGRA(}{it:string}{cmd:)} 
{cmd:EGRA(}{it:string}{cmd:)}
]
 

{p}where {p_end}
{p 8 8} {cmd:varlist} Living standards (e.g., income or consumption). {p_end}


{title:Version} 15.0 and higher.

{title:Remark}
 {p} Users should set their surveys' sampling design before using this module 
 (and save their data files). If the sampling design is not set, simple random sampling (SRS) will be automatically assigned 
by default.
{p_end}


{title:Options}

{p 0 4} {cmdab:hsize}        Household size. For example, to compute poverty at the individual level, one will want to weight household-level observations by household size (in addition to sampling
weights, best set in survey design). {p_end}

{p 0 4} {cmdab:hgroup}       Variable that captures the socio-demographic group to be used in the decomposition. For example, for an urban-rural decomposition of poverty, this variable could equal 1
for rural households and 2 for urban ones. The associated varlist should contain only one variable. With est(elas), when the incomes grow by 1% in one group only, the change of total poverty, in %, is
the population share of the group x its estimate. With est(smelas), the row of a group is the change of its own poverty index. {p_end}

{p 0 4} {cmdab:alpha}         To set the FGT parameter (alpha). By default, alpha=0.   {p_end}

{p 0 4} {cmdab:pline}        To set the poverty line. This option is required. {p_end}

{p 0 4} {cmdab:est}          elas (by default) for the elasticity: the change of poverty in %, for 1% of change. smelas for the semi-elasticity: the change of the poverty index, for a change of perc(). {p_end}

{p 0 4} {cmdab:perc}          Percentage of change in average income, with est(smelas) (by default 1%). {p_end}

{p 0 4} {cmdab:dec}          To set the number of decimals used in the display of results. {p_end}

{p 0 4} {cmdab:appr}          To select the approach of estimation. {p_end}

{p 4 8}{inp:(analytic) Analytical;}{p_end}
{p 4 8}{inp:(simulated) Simulated -counterfactual-;}{p_end}
{p 4 8}{inp:(lnmodel) Parametrized (Log normal distribution of incomes), for alpha(0) and alpha(1);}{p_end}
{p 4 8}{inp:(numeric) Numerical (Kernel density estimation);}{p_end}
{p 4 8}{inp:(all) To estimate for each of the four approaches.}{p_end}

{p 0 4} {cmdab:min}    To indicate the minimum of the range of change (in percentage). {p_end}
 
{p 0 4} {cmdab:max}    To indicate the maximum of the range of change (in percentage). {p_end}
 
{p 0 4} {cmdab:lres}    If option "1" is selected, the (x,y) coordinates of the curves are listed. {p_end}

{p 0 4} {cmdab:sres}    To save the coordinates of the curves in a Stata file, indicate the name of that file using this option. {p_end}

{p 0 4} {cmdab:dgra}    If option "0" is selected, the graph is not displayed. By default, the graph is displayed. {p_end}

{p 0 4} {cmdab:sgra}    To save the graph in Stata format (*.gph), indicate the name of the graph file using this option. {p_end}

{p 0 4} {cmdab:egra}    To export the graph in an EPS or WMF format, indicate the name of the graph file using this option. {p_end}


{title:Saved results}

{p 4 4 2} r(est): a matrix with the estimates, one column for each approach. {p_end}

{title:Reference(s)}

{p 4 4 2} Araar, A. (2012) {browse "https://papers.ssrn.com/sol3/papers.cfm?abstract_id=2042163&download=yes":Expected poverty changes with economic growth and redistribution}, CIRPEE Working Paper, Université Laval. {p_end}
{p 4 4 2} Bourguignon, F. (2002) "The growth elasticity of poverty reduction: explaining heterogeneity across countries and time periods", Tech. rep. . {p_end}
{p 4 4 2} Kakwani, N. (1993) "Poverty and economic growth with application to Côte D’Ivoire", Review of Income and Wealth, 39(2): 121:139. {p_end}

{title:Examples}

{p 4 4 2}Each example runs by a click on the blue links under it: in the Command window, or in the dialog box filled with the same options.{p_end}

{p 0 4}{cmd:Example 1:}  The elasticity of the headcount to growth: all the approaches.{p_end}

sysuse Nigeria_2004I, clear
efgtgro income, hgroup(sector) hsize(hhsize) alpha(0) pline(10000) appr(all) est(elas)

{txt}      ({stata "dasp_examples ex_efgtgro_01"    :example 1: click to run in command window})
{txt}      ({stata "dasp_examples ex_efgtgro_db_01" :example 1: click to run in dialog box})

{title:Authors}
Abdelkrim Araar
Jean-Yves Duclos


{title:Contact}
If you note any problems, please contact {bf:Abdelkrim Araar:} {browse "mailto:aabd@ecn.ulaval.ca"}



