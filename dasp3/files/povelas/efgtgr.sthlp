{smcl}
{* August 2021}{...}
{hline}
{hi:DASP 3.10 : Distributive Analysis Stata Package}{right:{bf:PEP}}
help for {hi:efgtgr }{right:Dialog box:  {bf:{dialog efgtgr}}}
{hline}

{title:Description}
{p 8 8} 
The module {cmd:efgtgr} estimates FGT elasticities with respect to average income growth.

{title:Syntax}

{p 8 10}{cmd:efgtgr}  {it:varlist}  {cmd:,} [ 
{cmd:HSize(}{it:varname}{cmd:)} {cmd:HGroup(}{it:varname}{cmd:)} {cmd:PLine(}{it:real}{cmd:)}  
{cmd:ALpha(}{it:real}{cmd:)} {cmd:CONF(}{it:string}{cmd:)} {cmd:LEVEL(}{it:real}{cmd:)} {cmd:GROWTH(}{it:string}{cmd:)} {cmd:DEC(}{it:int}{cmd:)} ]
 

{p}where {p_end}
{p 8 8} {cmd:varlist} Living standard (e.g., income or consumption). {p_end}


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
for rural households and 2 for urban ones. The associated varlist should contain only one variable. The row of a group is the elasticity of total poverty when the incomes grow in this group only: see
growth(). {p_end}

{p 0 4} {cmdab:growth}       With hgroup(), the growth of 1% of the row of a group. By default, growth(group): the incomes of the group grow by 1%. The change of total poverty, in %, is the population
share of the group x the estimate. With growth(pop), the average income of the population grows by 1%, and all this growth comes from the group. The estimate is the change of total poverty, in %. It
is the first estimate x (average income of the population / average income of the group). Use it to compare the groups: 1% of growth is more money in a rich group. {p_end}

{p 0 4} {cmdab:alpha}         To set the FGT parameter (alpha). By default, alpha=0.   {p_end}

{p 0 4} {cmdab:pline}        To set the poverty line. This option is required. {p_end}

{p 0 4} {cmdab:conf}         The confidence interval: ts (two-sided, by default), lb (lower bound) or ub (upper bound). {p_end}

{p 0 4} {cmdab:level}        The confidence level, in %. By default, 95. {p_end}

{p 0 4} {cmdab:dec}          To set the number of decimals used in the display of results. {p_end}

{title:Saved results}

{p 4 4 2} e(est) and e(std): the estimates and their standard errors, one row for each variable or group. {p_end}

{title:Reference(s)}

{p 4 4 2} Araar Abdelkrim and Jean-Yves Duclos (2007). {browse "https://ideas.repec.org/p/lvl/lacicr/0735.html":Poverty and Inequality Components: a Micro Framework}, W.P. 35-07 CIRPEE, Université Laval. {p_end}
{p 4 4 2} Kakwani, N. (1993) "Poverty and economic growth with application to Côte d’Ivoire", Review of Income and Wealth, 39(2): 121-139. {p_end}


{title:Examples}

{p 4 4 2}Each example runs by a click on the blue links under it: in the Command window, or in the dialog box filled with the same options.{p_end}

{p 0 4}{cmd:Example 1:}  The elasticity of the poverty gap to growth, by sector.{p_end}

sysuse Nigeria_2004I, clear
efgtgr income, hgroup(sector) hsize(hhsize) alpha(1) pline(10000)

{txt}      ({stata "dasp_examples ex_efgtgr_01"    :example 1: click to run in command window})
{txt}      ({stata "dasp_examples ex_efgtgr_db_01" :example 1: click to run in dialog box})

{title:Authors}
Abdelkrim Araar
Jean-Yves Duclos


{title:Contact}
If you note any problems, please contact {bf:Abdelkrim Araar:} {browse "mailto:aabd@ecn.ulaval.ca"}



