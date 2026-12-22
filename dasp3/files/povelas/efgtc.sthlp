{smcl}
{* August 2021}{...}
{hline}
{hi:DASP 3.10 : Distributive Analysis Stata Package}{right:{bf:PEP}}
help for {hi:efgtc }{right:Dialog box:  {bf:{dialog efgtc}}}
{hline}

{title:Description}
{p 8 8} 
The module {cmd:efgtc} estimates FGT poverty elasticities with respect to total inequality as well as with respect to within/between income components of inequality.

{title:Syntax}

{p 8 10}{cmd:efgtc}  {it:varlist}  {cmd:,} [ 
{cmd:ETHIC(}{it:string}{cmd:)}
{cmd:HSize(}{it:varname}{cmd:)} {cmd:TOT(}{it:varname}{cmd:)} {cmd:PLine(}{it:real}{cmd:)}  
{cmd:ALpha(}{it:real}{cmd:)} 
{cmd:PRC(}{it:real}{cmd:)} {cmd:APPR(}{it:string}{cmd:)} {cmd:DEC(}{it:int}{cmd:)} ]
 

{p}where {p_end}
{p 8 8} {cmd:varlist} The list of income components. {p_end}
{p 8 8} {cmd:TOT}     The total income (required). The components should add up to this total. {p_end}

{title:Version} 15.0 and higher.

{title:Remark}
 {p} Users should set their surveys' sampling design before using this module 
 (and save their data files). If the sampling design is not set, simple random sampling (SRS) will be automatically assigned 
by default.
{p_end}


{title:Options}

{p 0 4} {cmdab:hsize}        Household size. For example, to compute poverty at the individual level, one will want to weight household-level observations by household size (in addition to sampling
weights, best set in survey design). {p_end}

{p 0 4} {cmdab:alpha}        To set the FGT parameter (alpha). By default, alpha=0.   {p_end}

{p 0 4} {cmdab:pline}        To set the poverty line. This option is required. {p_end}

{p 0 4} {cmdab:appr}         By default, the income components are not truncated. To use the truncated approach, choose the option appr(trn). See reference [1]. {p_end}

{p 0 4} {cmdab:prc}          Percentage of change in total inequality (by default 1%). {p_end}

{p 0 4} {cmdab:dec}          To set the number of decimals used in the display of results. {p_end}

{p 0 4} {cmdab:ethic}    The households with the same value of the total, which ranks them. By default, they keep the order of the data. With ethic(balanced), they receive the same rank: the share of
the population with a lower value, plus half of the share of the population with this value. They share their ethical weights: the result does not depend on the order of the data. {p_end}

{title:Saved results}

{p 4 4 2} r(est): a matrix with one row for each component, then Within and Between; the columns are the income share, the impact on inequality, the impact on poverty and the elasticity. {p_end}

{title:Reference(s)}
{p 4 4 2} Araar Abdelkrim and Jean-Yves Duclos (2007). {browse "https://papers.ssrn.com/sol3/papers.cfm?abstract_id=1023643":Poverty and Inequality Components: a Micro Framework}, W.P. 35-07 CIRPEE, Universite Laval. {p_end}


{title:Examples}

{p 4 4 2}Each example runs by a click on the blue links under it: in the Command window, or in the dialog box filled with the same options.{p_end}

{p 0 4}{cmd:Example 1:}  The elasticity of the headcount to each source of income.{p_end}

sysuse Nigeria_2004I, clear
efgtc source1-source6, tot(income) hsize(hhsize) alpha(0) pline(10000) prc(1)

{txt}      ({stata "dasp_examples ex_efgtc_01"    :example 1: click to run in command window})
{txt}      ({stata "dasp_examples ex_efgtc_db_01" :example 1: click to run in dialog box})

{title:Authors}
Abdelkrim Araar
Jean-Yves Duclos

{title:Contact}
If you note any problems, please contact {bf:Abdelkrim Araar:} {browse "mailto:aabd@ecn.ulaval.ca"}



