{smcl}
{* August 2021}{...}
{hline}
{hi:DASP 3.10 : Distributive Analysis Stata Package}{right:{bf:PEP}}
help for {hi:itargetg }{right:Dialog box:  {bf:{dialog itargetg}}}
{hline}

{title:Poverty and targeting by population groups}

{p 8 12}{cmd:itargetg}  {it:varlist}{cmd:,} [  
{cmd:HSize(}{it:varname}{cmd:)} 
{cmd:HGroup(}{it:varname}{cmd:)} 
{cmd:TYPE(}{it:string}{cmd:)} 
{cmd:ALpha(}{it:real}{cmd:)} 
{cmd:PLINE(}{it:real}{cmd:)} 
{cmd:MIN(}{it:real}{cmd:)} 
{cmd:MAX(}{it:real}{cmd:)}  
{cmd:CONSTAM(}{it:real}{cmd:)}
{cmd:PROP(}{it:real}{cmd:)}
{cmd:CNOR(}{it:string}{cmd:)}
{cmd:DEC(}{it:int}{cmd:)}
{cmd:DSTE(}{it:int}{cmd:)}
{cmd:DCI(}{it:string}{cmd:)}
{cmd:LEVEL(}{it:real}{cmd:)}
{cmd:CONF(}{it:string}{cmd:)}
{cmd:DIF(}{it:string}{cmd:)}
{cmd:LRES(}{it:int}{cmd:)} 
{cmd:SRES(}{it:string}{cmd:)} 
{cmd:DGRA(}{it:string}{cmd:)} 
{cmd:SGRA(}{it:string}{cmd:)} 
{cmd:EGRA(}{it:string}{cmd:)}]

{syntab :Y-Axis, X-Axis, Title, Caption, Legend, Overall}
{synopt :{it:{help twoway_options}}}any of the options documented in 
{bind:{bf:[G]} {it:twoway_options}}{p_end}
{synoptline}
 
{p}where {cmd:varlist} is a list of variables. {p_end}

{title:Version} 15.0 and higher.

{title:Description}
 
 {p}{cmd:itargetg} produces the following estimates and curves for a given list of population groups:{p_end}
 
{p 4 8}{inp:. Impact of targeting population groups on FGT indices}{p_end}
{p 4 8}{inp:. Impact of targeting population groups on FGT curves (along an axis of poverty lines)}{p_end}
{p 4 8}{inp:. The confidence interval of the impact of targeting population groups on FGT curves (along an axis of poverty lines)}{p_end}

{title:Notes:}

{p 0 4} Users should set their surveys' sampling design {help svyset} before using this module 
 (and save their data files). If the sampling design is not set, simple random sampling (SRS) will be automatically assigned 
by default. {p_end}
 
 
{title:Options:} 

{p 0 4} {cmdab:hsize}   Household size. For example, to compute poverty at the individual level, one will want to weight household-level observations by household size (in addition to sampling weights, best set in survey design). {p_end}
  
{p 0 4} {cmdab:hgroup}   Variable that captures a socio-demographic group. For example, this variable could equal 1 for rural households and 2 for urban ones. When this option is used, the associated
varlist should contain only one variable. If the values of variable {it:hgroup} are labelled, the graphs that will be produced will automatically show these labels.  {p_end}
  
{p 0 4} {cmdab:alpha}   To set the FGT parameter (alpha). By default, alpha=0. {p_end}

{p 0 4} {cmdab:pline}    To set the poverty line. {p_end}

{p 0 4} {cmdab:min}    To set the minimum value for the range of the horizontal (poverty line) axis.  If the options "min" and "max" of X-axis are indicated, results are displayed with curves automatically.{p_end}
 
{p 0 4} {cmdab:max}    To set the maximum value for the range of the horizontal (poverty line) axis. {p_end}
 
{p 0 4} {cmdab:type}    The lump-sum targeting is the default scheme of targeting. Select the option "prop" for the proportional scheme of targeting. {p_end}

{p 0 4} {cmdab:constam}   To indicate the constant amount of lump-sum targeting. With cnor(yes), it is the budget per head of the whole population, for the two types of transfer. {p_end}

{p 0 4} {cmdab:prop}    To indicate the proportion of the proportional scheme of targeting. {p_end}

{p 0 4} {cmdab:cnor}    Select the option "yes" to divide the impact by the cost of the transfer, per head of the population. By default, cnor(no). {p_end}

{p 0 4} {cmdab:dci}    To draw the confidence interval of curves, select the option "yes". {p_end}

{p 0 4} {cmdab:level}   To set the confidence level of the confidence interval to be produced. {p_end}

{p 0 4} {cmdab:conf}     To set the type of confidence interval desired: "ts" for two-sided, "lb" for lower-bounded and "ub" for upper-bounded.{p_end}

{p 0 4} {cmdab:dec}    To set the number of decimals used in the display of results. {p_end}

{p 0 4} {cmdab:dste}    To display the standard errors, between parentheses under the estimates: dste(1), by default. With dste(0), they are not displayed. {p_end}

{p 0 4} {cmdab:dif}     If option "c1" is selected, the differences between the first curve and the others are displayed.{p_end}
 
{p 0 4} {cmdab:lres}    If option "1" is selected, the (x,y) coordinates of the curves are listed. {p_end}

{p 0 4} {cmdab:sres}    To save the coordinates of the curves in a Stata file, indicate the name of that file using this option. {p_end}

{p 0 4} {cmdab:dgra}    If option "0" is selected, the graph is not displayed. By default, the graph is displayed. {p_end}

{p 0 4} {cmdab:sgra}    To save the graph in Stata format (*.gph), indicate the name of the graph file using this option. {p_end}

{p 0 4} {cmdab:egra}    To export the graph in an EPS or WMF format, indicate the name of the graph file using this option. {p_end}


{dlgtab:Y-Axis, X-Axis, Title, Caption, Legend, Overall, By}

{phang}
{it:twoway_options} are any of the options documented in 
{it:{help twoway_options}}.  These include options for titling the graph 
(see {it:{help title_options}}), options for saving the graph to disk (see 
{it:{help saving_option}}), and the {opt by()} option (see 
{it:{help by_option}}).
{title:Examples}

{p 4 4 2}Each example runs by a click on the blue links under it: in the Command window, or in the dialog box filled with the same options.{p_end}

{p 0 4}{cmd:Example 1:}  The impact on the headcount of the same transfer to each sector.{p_end}

sysuse Nigeria_2004I, clear
itargetg income, alpha(0) pline(12000) hsize(hhsize) hgroup(sector) constam(1) cnor(yes)

{txt}      ({stata "dasp_examples ex_itargetg_01"    :example 1: click to run in command window})
{txt}      ({stata "dasp_examples ex_itargetg_db_01" :example 1: click to run in dialog box})


{p 0 4}{cmd:Example 2:}  The impact at each line of a transfer proportional to the income.{p_end}

sysuse Nigeria_2004I, clear
itargetg income, hsize(hhsize) hgroup(sector) alpha(0) type(prop) min(0) max(30000)

{txt}      ({stata "dasp_examples ex_itargetg_02"    :example 2: click to run in command window})
{txt}      ({stata "dasp_examples ex_itargetg_db_02" :example 2: click to run in dialog box})

{title:Authors}
Abdelkrim Araar and Jean-Yves Duclos


{title:Contact}
If you note any problems, please contact {bf:Abdelkrim Araar:} {browse "mailto:aabd@ecn.ulaval.ca"}  or please contact {bf:Jean-Yves Duclos:} {browse "mailto:jyves@ecn.ulaval.ca"}

