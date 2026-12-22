{smcl}
{* August 2021}{...}
{hline}
{hi:DASP 3.10 : Distributive Analysis Stata Package}{right:{bf:PEP}}
help for {hi:cpoverty}{right:Dialog box:  {bf:{dialog cpoverty}}}
{hline}

{title:Poverty Gap and Cumulative Poverty Gap Curves }

{p 8 12}{cmd:cpoverty}  {it:varlist}{cmd:,} [ 
{cmd:HSize(}{it:varname}{cmd:)} 
{cmd:HGroup(}{it:varname}{cmd:)} 
{cmd:PLine(}{it:string}{cmd:)} 
{cmd:TYPE(}{it:string}{cmd:)} 
{cmd:MIN(}{it:real}{cmd:)} 
{cmd:MAX(}{it:real}{cmd:)} 
{cmd:DIF(}{it:string}{cmd:)} 
{cmd:LRES(}{it:int}{cmd:)} 
{cmd:SRES(}{it:string}{cmd:)} 
{cmd:DGRA(}{it:string}{cmd:)} 
{cmd:SGRA(}{it:string}{cmd:)} 
{cmd:EGRA(}{it:string}{cmd:)}
 {cmd:PARTition(}{it:string}{cmd:)} {cmd:DEC(}{it:int}{cmd:)} {cmd:GCOL(}{it:string}{cmd:)} {cmd:CURVE(}{it:string}{cmd:)}]
 
  {syntab :Y-Axis, X-Axis, Title, Caption, Legend, Overall}
  {synopt :{it:{help twoway_options}}}any of the options documented in 
  {bind:{bf:[G]} {it:twoway_options}}{p_end}
  {synoptline}

{p}where {cmd:varlist} is a list of variables. {p_end}

{title:Version} 15.0 and higher.

{title:Description}
 
 {p}{cmd:cpoverty} produces the following curves for a given list of variables:{p_end}
 
{p 4 8}{inp:. Poverty gap curves : g(p,z) = max (0, z - Q(p))}{p_end}
{p 4 8}{inp:. Cumulative poverty gap or "TIP" curves }{p_end}


{title:Options}
 
{p 0 4} {cmdab:hsize}   Household size. For example, to estimate curves for the population of individuals, one will want to weight household-level observations by household size (in addition to
sampling weights, best set in survey design). {p_end}
  
{p 0 4} {cmdab:hgroup}   Variable that conditions the analysis on a socio-demographic group. For example, this variable could equal 1 for rural households and 2 for urban ones. When this option is
used, the associated varlist should contain only one variable. {p_end}
 
{p 0 4} {cmdab:pline}    The poverty line. This option is required. {p_end} 
 
{p 0 4} {cmdab:curve}   By default, poverty gap curves are estimated. Select the option "cpg" for estimating cumulative poverty gap curves. {p_end}

{p 0 4} {cmdab:type}    By default, "nor": the gaps are divided by the poverty line. Select "not" for the gaps in the unit of the income. {p_end}

{p 0 4} {cmdab:dif}    If option "c1" is selected, the differences between the first curve and the others are displayed. {p_end}

{p 0 4} {cmdab:min}    To indicate the minimum value of the range for percentiles (by default, this is equal to 0). {p_end}
 
{p 0 4} {cmdab:max}    To indicate the maximum value of the range for percentiles (by default, this is equal to 1). {p_end}

{p 0 4} {cmdab:partition}    The points where the curves are computed. By default, partition(100): 100 intervals of the same width, so 101 points between min() and max(). In the dialog box, a range
given in the tab X axis goes to the minimum and the maximum of the tab Main. Another number gives another precision. partition(all): every point of the data, so the exact curve; it is for the curves
without confidence intervals. {p_end}

{p 0 4} {cmdab:gcol}    The colours of the curves: vivid (the default), soft or gray, and an intensity from 1 to 100, for example gcol(gray). The options of Stata lcolor(), lpattern() and lwidth()
change the lines one by one, in the order of the legend: lcolor(gs9 navy red). {p_end}

{p 0 4} {cmdab:lres}    If option "1" is selected, the points of the curves are shown in a table. Use partition() for a short table, for example partition(10). {p_end}

{p 0 4} {cmdab:dec}    The number of decimals in the table of lres(1): by default 4, or 2 for large numbers. {p_end}

{p 0 4} {cmdab:sres}    To save the coordinates of the curves in a Stata file, indicate the name of that file using this option. The variables have labels: the points, then one variable for each curve. {p_end}

{p 0 4} {cmdab:dgra}    If option "0" is selected, the graph is not displayed. By default, the graph is displayed. {p_end}

{p 0 4} {cmdab:sgra}    To save the graph in Stata format (*.gph), indicate the name of the graph file using this option. {p_end}

{p 0 4} {cmdab:egra}    To export the graph in another format, indicate the name of the file with its extension, for example fig.png, fig.pdf or fig.emf. {p_end}


{dlgtab:Y-Axis, X-Axis, Title, Caption, Legend, Overall, By}

{phang}
{it:twoway_options} are any of the options documented in 
{it:{help twoway_options}}.  These include options for titling the graph 
(see {it:{help title_options}}), options for saving the graph to disk (see 
{it:{help saving_option}}), and the {opt by()} option (see 
{it:{help by_option}}).

{title:Examples}

{p 4 4 2}Each example runs by a click on the blue links under it: in the Command window, or in the dialog box filled with the same options.{p_end}

{p 0 4}{cmd:Example 1:}  The poverty gap curves of the two areas.{p_end}

sysuse bkf94I, clear
cpoverty exppc, hsize(size) hgroup(zone) pline(41099)

{txt}      ({stata "dasp_examples ex_cpoverty_01"    :example 1: click to run in command window})
{txt}      ({stata "dasp_examples ex_cpoverty_db_01" :example 1: click to run in dialog box})


{p 0 4}{cmd:Example 2:}  The cumulative poverty gap curves, at all the points.{p_end}

sysuse bkf94I, clear
cpoverty exppc, hsize(size) hgroup(zone) pline(41099) curve(cpg) partition(all)

{txt}      ({stata "dasp_examples ex_cpoverty_02"    :example 2: click to run in command window})
{txt}      ({stata "dasp_examples ex_cpoverty_db_02" :example 2: click to run in dialog box})


{p 0 4}{cmd:Example 3:}  The difference between the cumulative curves of two variables.{p_end}

sysuse bkf94I, clear
cpoverty exppc expeq, hsize(size) pline(41099) curve(cpg) dif(c1)

{txt}      ({stata "dasp_examples ex_cpoverty_03"    :example 3: click to run in command window})
{txt}      ({stata "dasp_examples ex_cpoverty_db_03" :example 3: click to run in dialog box})

{title:Authors}
Abdelkrim Araar
Jean-Yves Duclos

{title:Contact}
If you note any problems, please contact {bf:Abdelkrim Araar:} {browse "mailto:aabd@ecn.ulaval.ca"}

