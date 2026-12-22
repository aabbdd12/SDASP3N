{smcl}
{* August 2021}{...}
{hline}
{hi:DASP 3.10 : Distributive Analysis Stata Package}{right:{bf:PEP}}
help for {hi:ogtpr }{right:Dialog box:  {bf:{dialog ogtpr}}}
{hline}

{title: Optimal Targeting of Population Groups for Poverty Reduction} 

{p 8 10}{cmd:ogtpr}  {it:varlist}  {cmd:,} [ 
{cmd:HSize(}{it:varname}{cmd:)} {cmd:HGroup(}{it:varname}{cmd:)} {cmd:PLine(}{it:real}{cmd:)}  {cmd:TRANS(}{it:real}{cmd:)}  {cmd:PART(}{it:int}{cmd:)}  {cmd:PARTItion(}{it:string}{cmd:)} {cmd:ERED(}{it:int}{cmd:)} 
{cmd:ALpha(}{it:real}{cmd:)} ]
 

{p}where {p_end}
{p 8 8} {cmd:varlist} is the variable of well-being (income). {p_end}


{title:Version} 15.0 and higher.

{title:Description}
 {p}{cmd:Poverty: Optimal Targeting by Population Groups}  {p_end}
 {p} Users should set their surveys' sampling design before using this module 
 (and save their data files). If the sampling design is not set, simple random sampling (SRS) will be automatically assigned 
by default. {cmd:ogtpr} estimates the group-lump-sum transfers  to reduce optimally  the aggregate poverty for a given predefined budget of transfers.
{p_end}


{title:Options}

{p 0 4} {cmdab:hsize}        Household size. For example, to compute poverty at the individual level, one will want to weight household-level observations by household size (in addition to sampling
weights, best set in survey design). {p_end}

{p 0 4} {cmdab:hgroup}       The groups that can receive a transfer, for example the areas or the occupations. All the members of a group receive the same amount. This option is needed. {p_end}

{p 0 4} {cmdab:alpha}        To set the FGT parameter (alpha). By default, alpha=0.   {p_end}

{p 0 4} {cmdab:pline}        To set the poverty line. This option is needed. {p_end}

{p 0 4} {cmdab:trans}        To set the budget, per head of the whole population. This option is needed. {p_end}

{p 0 4} {cmdab:partition}    How the size of each transfer is searched. {cmd:partition(adaptive)} (the default): without a grid. For alpha = 0, poverty falls only when a transfer reaches the poverty
gap of a household, so the transfers compared are these gaps, among those that the remaining budget can pay; the small part of the budget that can take nobody out of poverty is left unused. For alpha
>= 1, the transfers equalise the marginal fall of poverty per unit of cost between the groups helped, which is the optimum. {cmd:partition(fixed)}: on a uniform grid of part() points between 0 and the
largest useful transfer, as in the earlier versions of DASP. {p_end}

{p 0 4} {cmdab:part}         The number of points of the grid of partition(fixed) (400 if it is not given). With part() and without partition(), the fixed partition is used. {p_end}

{p 0 4} {cmdab:ered}         Set the value to one ( ered(1) ) to estimate the reduction in aggregate poverty and the quality of the group indicator. {p_end}

{p 0 4} {cmdab:dec}          To set the number of decimals used in the display of results. {p_end}



{title:Variables created}

{p 4 4} {it:varname}_tr: the variable of well-being after the optimal transfers to the groups. With ered(1), ptrans: the transfer that each person would receive with a perfect targeting of the same budget. {p_end}

{title:Examples}

{p 4 4 2}Each example runs by a click on the blue links under it: in the Command window, or in the dialog box filled with the same options.{p_end}

{p 0 4}{cmd:Example 1:}  The optimal allocation of a budget between the socio-economic groups.{p_end}

sysuse bkf98I, clear
ogtpr exppc, hgroup(gse) hsize(size) alpha(0) pline(80000) trans(4000) ered(1)

{txt}      ({stata "dasp_examples ex_ogtpr_01"    :example 1: click to run in command window})
{txt}      ({stata "dasp_examples ex_ogtpr_db_01" :example 1: click to run in dialog box})


{p 0 4}{cmd:Example 2:}  The same, in steps of 1,000 francs.{p_end}

sysuse bkf98I, clear
ogtpr exppc, hgroup(gse) hsize(size) alpha(0) pline(80000) trans(4000) part(1000) ered(1)

{txt}      ({stata "dasp_examples ex_ogtpr_02"    :example 2: click to run in command window})
{txt}      ({stata "dasp_examples ex_ogtpr_db_02" :example 2: click to run in dialog box})

{title:Author(s)}
Abdelkrim Araar

{title:Reference(s)}  
{p 4 4 2} 1 - Araar Abdelkrim  and Luca Tiberti (2020)	{browse	"https://aabbdd12.github.io/SDASP3N/dasp3/refs/Optimal_Targeting_and_Poverty_Reduction_april2020.pdf": Optimal Population Group Targeting and Poverty Reduction},	mimeo {p_end}
{p 4 4 2} 2 - Araar, A. (2026). Optimal Group Targeting for Poverty Reduction: Bridging Theory and Algorithm. Zenodo. {browse "https://doi.org/10.5281/zenodo.21216710"} {p_end}


{title:Contact}
If you note any problems, please contact {bf:Abdelkrim Araar:} {browse "mailto:aabd@ecn.ulaval.ca"}



