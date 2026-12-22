{smcl}
{* August 2021}{...}
{hline}
{hi:DASP 3.10 : Distributive Analysis Stata Package}{right:{bf:PEP}}
help for {hi:itargetg2d }{right:Dialog box:  {bf:{dialog itargetg2d}}}
{hline}

{title: Bi-Dimensional Poverty and targeting by population groups}

{p 8 12}{cmd:itargetg2d}  {it:varlist}{cmd:,} [  
{cmd:HSize(}{it:varname}{cmd:)} 
{cmd:HGroup(}{it:varname}{cmd:)} 
{cmd:TYPE(}{it:string}{cmd:)} 
{cmd:ALpha(}{it:real}{cmd:)} 
{cmd:PLINE1(}{it:real}{cmd:)}
{cmd:PLINE2(}{it:real}{cmd:)} 
{cmd:CONSTAM(}{it:real}{cmd:)}
{cmd:PROP(}{it:real}{cmd:)}
{cmd:SLEVEL(}{it:int}{cmd:)}
{cmd:SO(}{it:real}{cmd:)}
{cmd:CNOR(}{it:string}{cmd:)}
{cmd:DEC(}{it:int}{cmd:)}
{cmd:DSTE(}{it:int}{cmd:)}]


 
{p}where {cmd:varlist} is the dimension that receives the transfer, then the other one. {p_end}

{title:Version} 15.0 and higher.

{title:Description}
 
 {p}{cmd:itargetg2d} produces the following estimates for a given list of population groups:{p_end}
 
{p 4 8}{inp:. Impact of targeting population groups with the first dimension of well-being on the bidimensional poverty indices (Duclos, Sahn and Younger (2006)).}{p_end}

{title:Notes:}

{p 0 4} Users should set their surveys' sampling design {help svyset} before using this module 
 (and save their data files). If the sampling design is not set, simple random sampling (SRS) will be automatically assigned 
by default. {p_end}
 
 
{title:Options:} 

{p 0 4} {cmdab:hsize}   Household size. For example, to compute poverty at the individual level, one will want to weight household-level observations by household size (in addition to sampling weights, best set in survey design). {p_end}
  
{p 0 4} {cmdab:hgroup}   The population groups to compare, for example the rural and the urban areas. This option is needed. {p_end}
  
{p 0 4} {cmdab:alpha}   To set the FGT parameter (alpha). By default, alpha=0.  Note that alpha is supposed to be the same for the two dimensions.{p_end}

{p 0 4} {cmdab:pline1}    To set the poverty line of the first  dimension. This option is needed. {p_end}
{p 0 4} {cmdab:pline2}    To set the poverty line of the second dimension. This option is needed. {p_end}

{p 0 4} {cmdab:type}    The lump-sum targeting is the default scheme of targeting. Select the option "prop" for the proportional scheme of targeting. {p_end}

{p 0 4} {cmdab:constam}   To indicate the constant amount of lump-sum targeting. With cnor(yes), it is the budget per head of the whole population, for the two types of transfer. {p_end}

{p 0 4} {cmdab:prop}    To indicate the proportion of the proportional scheme of targeting. {p_end}

{p 0 4} {cmdab:slevel}    Level of the test, in % (5 by default). {p_end}

{p 0 4} {cmdab:so}    Spill-over parameter, in % (0 by default): what one more unit of the first dimension adds to the second one. so(10): 0.10 unit. With type(prop): what an increase of 1% of the
first dimension adds to the second one. so(10): 0.10%. {p_end}

{p 0 4} {cmdab:cnor}    Select the option "yes" to divide the impact by the cost of the transfer, per head of the population. By default, cnor(no). {p_end}

{p 0 4} {cmdab:dec}    To set the number of decimals used in the display of results. {p_end}

{p 0 4} {cmdab:dste}    To display the standard errors, between parentheses under the estimates: dste(1), by default. With dste(0), they are not displayed. {p_end}


{title:Examples}

{p 4 4 2}Each example runs by a click on the blue links under it: in the Command window, or in the dialog box filled with the same options.{p_end}

{p 0 4}{cmd:Example 1:}  Targeting with two dimensions: the expenditure and the height of the children.{p_end}

sysuse targeting, clear
itargetg2d tot98eq haz, alpha(0) pline1(1790) pline2(8) hgroup(urban92) constam(1) slevel(5) so(10)

{txt}      ({stata "dasp_examples ex_itargetg2d_01"    :example 1: click to run in command window})
{txt}      ({stata "dasp_examples ex_itargetg2d_db_01" :example 1: click to run in dialog box})

{title:Authors}
Abdelkrim Araar and Jean-Yves Duclos


{title:Contact}
If you note any problems, please contact {bf:Abdelkrim Araar:} {browse "mailto:aabd@ecn.ulaval.ca"}  or please contact {bf:Jean-Yves Duclos:} {browse "mailto:jyves@ecn.ulaval.ca"}

