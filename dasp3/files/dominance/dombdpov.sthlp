{smcl}
{* August 2021}{...}
{hline}
{hi:DASP 3.10 : Distributive Analysis Stata Package}{right:{bf:PEP}}
help for {hi:dombdpov }{right:Dialog box:  {bf:{dialog dombdpov}}}
{hline}

{title: Differences between bi-dimensional multiplicative FGT poverty indices (BD-FGT) with confidence intervals} 

{p 8 10}{cmd:dombdpov}  {it:varlist}  {cmd:,} [ 
{cmd:FILE1(}{it:string}{cmd:)}  
{cmd:FILE2(}{it:string}{cmd:)} 
{cmd:HSIZE1(}{it:string}{cmd:)}  
{cmd:HSIZE2(}{it:string}{cmd:)} 
{cmd:COND1(}{it:string}{cmd:)}  
{cmd:COND2(}{it:string}{cmd:)}  
{cmd:ALPHA1(}{it:real}{cmd:)}
{cmd:ALPHA2(}{it:real}{cmd:)}
{cmd:LEVEL(}{it:real}{cmd:)}
{cmd:CONF(}{it:string}{cmd:)}
{cmd:DIF(}{it:int}{cmd:)}
{cmd:LB(}{it:int}{cmd:)}
{cmd:UB(}{it:int}{cmd:)}
{cmd:MIN1(}{it:real}{cmd:)} 
{cmd:MAX1(}{it:real}{cmd:)} 
{cmd:PAR1(}{it:real}{cmd:)} 
{cmd:MIN2(}{it:real}{cmd:)} 
{cmd:MAX2(}{it:real}{cmd:)} 
{cmd:PAR2(}{it:real}{cmd:)} 
{cmd:LRES(}{it:int}{cmd:)} 
{cmd:SRES(}{it:string}{cmd:)} 
{cmd:SRESG(}{it:string}{cmd:)} 
{cmd:LAB1(}{it:string}{cmd:)}
{cmd:LAB2(}{it:string}{cmd:)}
{cmd:TITLE(}{it:string}{cmd:)}
{cmd:TGR(}{it:int}{cmd:)}
{cmd:WIRE}
{cmd:MESH}
{cmd:CUT(}{it:real}{cmd:)}
{cmd:DGRA(}{it:int}{cmd:)}
{cmd:SGRA(}{it:string}{cmd:)}
{cmd:DEC(}{it:int}{cmd:)}

]



{p}where {p_end}

{p 8 8} {cmd:varlist} is a list of four variables of interest (the first two are the variables of interest for the first distribution 
followed by the two variables of interest for the second distribution).  {p_end}

{title:Version} 15.0 and higher.

{title:Description}
 {p}{cmd:dombdpov}: To estimate the differences between bi-dimensional multiplicative FGT poverty (BD-FGT) surfaces with confidence interval.{p_end}

 
{title:Remarks:}
{p 4 7} 1- Users should set their surveys' sampling design before using this module  (and save their data files). If the sampling design is not set, simple random sampling (SRS) will be automatically assigned 
by default. {p_end}
{p 4 7} 2- For each of the two distributions, users can use the data file currently in memory or a stored data file. {p_end}

{p 4 7} 3- The command shows how many points of the grid have less poverty in the first distribution, and in the second one, with the number of points where the difference is significant. Distribution
1 dominates when the difference P2 - P1 is never negative. These numbers are kept in r(): n_pos, n_lb, n_neg, n_ub, n_nil and n_grid. {p_end}

{p 4 7} 4- When the lowest poverty line of a dimension is negative (for example, a height measured in standard deviations), the poverty gap of this dimension is not divided by the line. {p_end}

{title:Options}


{p 0 4} {cmdab:file1}    The data of the first distribution: a stored file, or the name of an open frame (Stata 16 or higher). By default, the data in memory are used as they are, with the changes that are not saved. {p_end}

{p 0 4} {cmdab:file2}    The data of the second distribution: a stored file, or the name of an open frame (Stata 16 or higher). By default, the data in memory are used as they are, with the changes that are not saved. {p_end}

{p 0 4} {cmdab:hsize1}    Household size for the first distribution. For example, to compute poverty at the individual level, one will want to weight household-level observations by household size (in
addition to sampling weights, best set in survey design).{p_end}

{p 0 4} {cmdab:hsize2}    Household size for the second distribution. For example, to compute poverty at the individual level, one will want to weight household-level observations by household size
(in addition to sampling weights, best set in survey design). {p_end}

{p 0 4} {cmdab:cond1}    To set a logical expression that will capture a socio-demographic group for the first distribution (for example, zone==3). See the help for {help operator}. {p_end}

{p 0 4} {cmdab:cond2}    To set a logical expression that will capture a socio-demographic group for the second distribution (for example, zone==2 & education==5). See the help for {help operator}.{p_end}

{p 0 4} {cmdab:alpha1}    To set the BD-FGT parameter (alpha) for the first dimension. By default, alpha1=0.   {p_end}

{p 0 4} {cmdab:alpha2}    To set the BD-FGT parameter (alpha) for the second dimension. By default, alpha2=0.   {p_end}

{p 0 4} {cmdab:min1}      The minimum value of the range of the X-axis. {p_end}
 
{p 0 4} {cmdab:max1}      The maximum value of the range of the X-axis. {p_end}

{p 0 4} {cmdab:par1}      The number of partitions of the range of the X-axis (an integer). {p_end}

{p 0 4} {cmdab:min2}      The minimum value of the range of the Y-axis. {p_end}
 
{p 0 4} {cmdab:max2}      The maximum value of the range of the Y-axis. {p_end}

{p 0 4} {cmdab:par2}      The number of partitions of the range of the Y-axis (an integer). {p_end}
 
{p 0 4} {cmdab:lres}      If option "1" is selected, the coordinates of the surfaces are listed. {p_end}

{p 0 4} {cmdab:sres}    To save the coordinates of the curves in a Stata file, indicate the name of that file using this option. {p_end}

{p 0 4} {cmdab:sresg}    To save the coordinates of the curves in a Gnuplot-ASCII file, indicate the name of that file using this option. {p_end}

{p 0 4} {cmdab:level}   To set the confidence level of the confidence interval to be produced. {p_end}

{p 0 4} {cmdab:conf}     To set the type of confidence interval desired: "ts" for two-sided, "lb" for lower-bounded and "ub" for upper-bounded.{p_end}

{p 0 4} {cmdab:dif}     By default, its value is 1. Select 0 if you do not want to plot the surface of the difference.{p_end}

{p 0 4} {cmdab:lb}    Select 1 to plot the surface of the lower bound of the confidence interval.{p_end}

{p 0 4} {cmdab:ub}    Select 1 to plot the surface of the upper bound of the confidence interval.{p_end}

{p 0 4} {cmdab:tgr}      The type of graph: 1 for the surfaces in 3-D (the default), 2 for the maps seen from above, in 2-D: the difference, the lower bound and the upper bound, one after the other,
each with its own scale of colours, from red (negative) to blue (positive), grey around zero. {p_end}

{p 0 4} {cmdab:wire}     To draw the surface as a wire-frame grid instead of a solid surface. {p_end}

{p 0 4} {cmdab:mesh}     To draw the solid surface with the lines of its mesh. {p_end}

{p 0 4} {cmdab:cut}      To cut the surfaces at a level: a plane at that level and the line where each surface crosses it (in 2-D, that line on each map; where a surface stays exactly at the level
over an area, as the difference does where no one is poor in either distribution, the map draws both edges of that area). With the cut, the colours of each surface follow the level: red below it,
light grey at it, blue above it. The field of the page is filled with 0, where the difference changes sign; cut(0) shows the cut at once. {p_end}

{p 0 4} {cmdab:dgra}     Set dgra(0) to not display the graph; with sgra(), its page is still saved. {p_end}

{p 0 4} {cmdab:sgra}     To save the page of the graph (a *.html file), indicate the name of that file using this option. {p_end}

{p 0 4} {cmdab:dec}      The number of decimals of the coordinates listed with lres(1) (default: 6). {p_end}

{p 0 4} {cmdab:sgemf}    The option of the earlier versions, kept for their do-files: it now saves the page of the graph, as sgra() does. {p_end}

{p 0 4} The page holds the three surfaces: the 3-D views show first those chosen with dif(), lb() and ub(); the others are in the legend, a click shows them. {p_end}

{title:The graph}

{p}The graph is drawn by the web browser: Stata writes a page with the surfaces (a *.html file that holds the
library plotly.js) and opens it. Turn the surfaces with the mouse, zoom with the wheel, and read the values under the
pointer. The bar at the top of the page changes the view
(Surface, Surface + mesh, Wire-frame, 2-D map of the levels by colours) and cuts the surface at the level typed in
its field; the options wire, mesh, tgr(2) and cut() only choose what the page shows first. The page needs no internet connection and can be sent to someone
else. Without sgra(), the page is written in the temporary folder of Stata. Before version 3.10, the graph was drawn
by the program gnuplot.{p_end}

{p}The buttons {cmd:Save as}, at the top of the page, write the figure as it is on the screen: {cmd:PNG} (a picture),
{cmd:SVG}, {cmd:PDF}, {cmd:EPS} and {cmd:EMF} (drawings that stay sharp at any size: EMF for Word and PowerPoint, PDF or EPS
for LaTeX, SVG for the web and Inkscape). The file goes to the download folder of the browser.{p_end}



{title:Examples}

{p 4 4 2}Each example runs by a click on the blue links under it: in the Command window, or in the dialog box filled with the same options.{p_end}

{p 0 4}{cmd:Example 1:}  Poverty dominance with two dimensions: Burkina Faso, 1994 and 1998.{p_end}

sysuse bkf94I, clear
save file_1994, replace
sysuse bkf98I, clear
save file_1998, replace
dombdpov exppc gse exppcz gse, alpha1(0) alpha2(0) max1(100000) max2(4) file1(file_1994.dta) hsize1(size) file2(file_1998.dta) hsize2(size)

{txt}      ({stata "dasp_examples ex_dombdpov_01"    :example 1: click to run in command window})
{txt}      ({stata "dasp_examples ex_dombdpov_db_01" :example 1: click to run in dialog box})

{title:Authors}
Abdelkrim Araar
Jean-Yves Duclos


{title:Contact}
If you note any problems, please contact {bf:Abdelkrim Araar:} {browse "mailto:aabd@ecn.ulaval.ca"}

