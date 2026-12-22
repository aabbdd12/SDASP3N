{smcl}
{* August 2021}{...}
{hline}
{hi:DASP 3.10 : Distributive Analysis Stata Package}{right:{bf:PEP}}
help for {hi:clorenz }{right:Dialog box:  {bf:{dialog clorenz}}}
{hline}
{title:Lorenz and concentration curves}
{p 8 12}{cmd:clorenz}  {it:varlist}{cmd:,} [ 
{cmd:ETHIC(}{it:string}{cmd:)}
{cmd:HSize(}{it:varname}{cmd:)} 
{cmd:HGroup(}{it:varname}{cmd:)} 
{cmd:RANK(}{it:varname}{cmd:)} 
{cmd:TYPE(}{it:string}{cmd:)} 
{cmd:MIN(}{it:real}{cmd:)} 
{cmd:MAX(}{it:real}{cmd:)} 
{cmd:DIF(}{it:string}{cmd:)} 
{cmd:LEVEL(}{it:real}{cmd:)}
{cmd:CONF(}{it:string}{cmd:)}
{cmd:DCI(}{it:string}{cmd:)}
{cmd:LRES(}{it:int}{cmd:)} 
{cmd:SRES(}{it:string}{cmd:)} 
{cmd:DGRA(}{it:string}{cmd:)} 
{cmd:SGRA(}{it:string}{cmd:)} 
{cmd:EGRA(}{it:string}{cmd:)}
 {cmd:PARTition(}{it:string}{cmd:)} {cmd:DEC(}{it:int}{cmd:)} {cmd:GCOL(}{it:string}{cmd:)} {cmd:POP(}{it:string}{cmd:)}] {p_end}
{syntab :  twoway_options: Y-Axis, X-Axis, Title, Caption, Legend, Overall}

{synopt :{it:{help twoway_options}}} any of the options documented in {bind:{bf:[G]} {it:twoway_options}}


{p 0 4} where {cmd:varlist} is a list of variables. {p_end}

{title:Version} 15.0 and higher.
{title:Description}
 
{p 0 4}{cmd:clorenz} produces the following curves for a given list of variables:{p_end}
 
{p 4 8}{inp:. Lorenz curves}{p_end}
{p 4 8}{inp:. Generalized Lorenz curves}{p_end}
{p 4 8}{inp:. Absolute Lorenz curves}{p_end}
{p 4 8}{inp:. Concentration curves}{p_end}
{p 4 8}{inp:. Generalized concentration curves}{p_end}
{p 4 8}{inp:. Absolute concentration curves}{p_end}
{p 4 8}{inp:. Differences between curves}{p_end}
{p 4 8}{inp:. Deficit share curves}{p_end}
{title:Options}
 
{p 0 4} {cmdab:hsize}   Household size. For example, to compute inequality at the individual level, one will want to weight household-level observations by household size (in addition to sampling weights, best set in survey design).{p_end}
  
{p 0 4} {cmdab:hgroup}   Variable that captures a socio-demographic group. For example, this variable could equal 1 for rural households and 2 for urban ones. When this option is used, the associated
varlist should contain only one variable. If the values of variable {it:hgroup} are labelled, the graphs that will be produced will automatically show these labels. {p_end}
 
{p 0 4} {cmdab:rank}    Option to set the ranking variable. If a ranking variable is selected, concentration curves are estimated instead of Lorenz ones. {p_end}

{p 0 4} {cmdab:ethic}    The households with the same value of the ranking variable. By default, they keep the order of the data. With ethic(balanced), they receive the same rank: the share of the
population with a lower value, plus half of the share of the population with this value. They share their ethical weights: the result does not depend on the order of the data. {p_end}
 
{p 0 4} {cmdab:type}    Select option "gen" to compute generalized Lorenz (or concentration) or "abs" for absolute Lorenz  (or concentration) curves. {p_end}
{p 0 4} {cmdab:min}    To set the minimum value for the range of the horizontal axis, the percentiles (between 0 and 1). {p_end}
 
{p 0 4} {cmdab:max}    To set the maximum value for the range of the horizontal axis, the percentiles (between 0 and 1). {p_end}
{p 0 4} {cmdab:dif}     If option "ds" is selected, the differences between percentiles and Lorenz (concentration) curves are displayed. If option "c1" is selected, the differences between the first
curve and the other curves are displayed. With hgroup(), the differences are with the curve of the population. {help diclorenz} gives the confidence interval of a difference. {p_end}

{p 0 4} {cmdab:pop}    With hgroup(), the curve of the population is drawn too, in black. Select "no" to leave it out. {p_end}

 
{p 0 4} {cmdab:dci}      To draw the confidence interval of curves, select the option "yes". {p_end}
{p 0 4} {cmdab:level}    To set the confidence level of the confidence interval to be produced. {p_end}
{p 0 4} {cmdab:conf}     To set the type of confidence interval desired: "ts" for two-sided, "lb" for lower-bounded and "ub" for upper-bounded.{p_end}
 
{p 0 4} {cmdab:partition}    The points where the curves are computed. By default, partition(100): 100 intervals of the same width, so 101 points between min() and max(). In the dialog box, a range
given in the tab X axis goes to the minimum and the maximum of the tab Main. Another number gives another precision. partition(all): every point of the data, so the exact curve; it is for the curves
without confidence intervals. {p_end}

{p 0 4} {cmdab:gcol}    The colours of the curves: vivid (the default), soft or gray, and an intensity from 1 to 100, for example gcol(gray). The options of Stata lcolor(), lpattern() and lwidth()
change the lines one by one, in the order of the legend: lcolor(gs9 navy red). {p_end}

{p 0 4} {cmdab:lres}    If option "1" is selected, the points of the curves are shown in a table, with their confidence intervals if dci(yes) is selected. Use partition() for a short table, for example partition(10). {p_end}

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

{p 0 4}{cmd:Example 1:}  The Lorenz curves of the gross and of the net incomes.{p_end}

sysuse can6, clear
clorenz X N

{txt}      ({stata "dasp_examples ex_clorenz_01"    :example 1: click to run in command window})
{txt}      ({stata "dasp_examples ex_clorenz_db_01" :example 1: click to run in dialog box})


{p 0 4}{cmd:Example 2:}  The concentration curve of the tax.{p_end}

sysuse can6, clear
clorenz X T, rank(X)

{txt}      ({stata "dasp_examples ex_clorenz_02"    :example 2: click to run in command window})
{txt}      ({stata "dasp_examples ex_clorenz_db_02" :example 2: click to run in dialog box})


{p 0 4}{cmd:Example 3:}  The difference between the two Lorenz curves, at all the points.{p_end}

sysuse can6, clear
clorenz X N, partition(all) dif(ds)

{txt}      ({stata "dasp_examples ex_clorenz_03"    :example 3: click to run in command window})
{txt}      ({stata "dasp_examples ex_clorenz_db_03" :example 3: click to run in dialog box})


{p 0 4}{cmd:Example 4:}  The Lorenz curves of the two areas.{p_end}

sysuse bkf94I, clear
clorenz exppc, hsize(size) hgroup(zone)

{txt}      ({stata "dasp_examples ex_clorenz_04"    :example 4: click to run in command window})
{txt}      ({stata "dasp_examples ex_clorenz_db_04" :example 4: click to run in dialog box})


{p 0 4}{cmd:Example 5:}  The same, with confidence intervals.{p_end}

sysuse bkf94I, clear
clorenz exppc, hsize(size) hgroup(zone) dci(yes)

{txt}      ({stata "dasp_examples ex_clorenz_05"    :example 5: click to run in command window})
{txt}      ({stata "dasp_examples ex_clorenz_db_05" :example 5: click to run in dialog box})


{p 0 4}{cmd:Example 6:}  The generalised Lorenz curves, and their difference with the first one.{p_end}

sysuse bkf94I, clear
clorenz exppc, hsize(size) hgroup(zone) type(gen) dif(c1)

{txt}      ({stata "dasp_examples ex_clorenz_06"    :example 6: click to run in command window})
{txt}      ({stata "dasp_examples ex_clorenz_db_06" :example 6: click to run in dialog box})

{title:Authors}
Abdelkrim Araar
Jean-Yves Duclos

{title:Contact}
If you note any problems, please contact {bf:Abdelkrim Araar:} {browse "mailto:aabd@ecn.ulaval.ca"}
