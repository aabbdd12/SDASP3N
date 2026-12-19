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
{cmd:EGRA(}{it:string}{cmd:)}]
 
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
 
{p 0 4} {cmdab:hsize}   Household size. For example, to estimate curves for the population of individuals, one will want to weight household-level observations by household size (in addition to sampling weights, best set in survey design). {p_end}
  
{p 0 4} {cmdab:hgroup}   Variable that conditions the analysis on a socio-demographic group. For example, this variable could equal 1 for rural households and 2 for urban ones. When this option is used, the associated varlist should contain only one variable. {p_end}
 
{p 0 4} {cmdab:pline}    To indicate the level of the poverty line. {p_end} 
 
{p 0 4} {cmdab:type}    By default, poverty gap curves are estimated. Select the option "cpg" for estimating cumulative poverty gap curves. {p_end}

{p 0 4} {cmdab:min}    To indicate the minimum value of the range for percentiles (by default, this is equal to 0). {p_end}
 
{p 0 4} {cmdab:max}    To indicate the maximum value of the range for percentiles (by default, this is equal to 1). {p_end}

{p 0 4} {cmdab:lres}    If option yes is selected, the coordinates of the curves are listed. {p_end}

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
sysuse bkf98I, replace
cpoverty exppc, hsize(size) hgroup(zone) pline(100000) min(0) max(1)
cpoverty exppc, hsize(size) hgroup(zone) curve(cpg) pline(100000) min(0) max(1)

{title:Authors}
Abdelkrim Araar
Jean-Yves Duclos

{title:Contact}
If you note any problems, please contact {bf:Abdelkrim Araar:} {browse "mailto:aabd@ecn.ulaval.ca"}

