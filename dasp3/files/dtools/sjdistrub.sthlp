{smcl}
{* December 2026}{...}
{hline}
{hi:DASP 3.10 : Distributive Analysis Stata Package}{right:{bf:PEP}}
help for {hi:sjdistrub}{right:Dialog box:  {bf:{dialog sjdistrub}}}
{hline}

{title:Joint distribution surface}

{p 8 12}{cmd:sjdistrub}  {it:varlist}{cmd:,} [ 
{cmd:HSize(}{it:varname}{cmd:)} 
{cmd:HGroup(}{it:varname}{cmd:)} 
{cmd:NGroup(}{it:int}{cmd:)}
{cmd:INDEP(}{it:int}{cmd:)}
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
 
 
{p} where {cmd:varlist} is a list of the two variables of interest (X,Y). {p_end}

{title:Version} 15.0 and higher.

{title:Description}
 
{p}{cmd:sjdistrub} produces the joint distribution function of two variables in the form of a surface:
F(x,y) is the share of the population with X <= x and Y <= y.{p_end}

{p}With {cmd:indep(1)}, the surface is the product of the two marginal distributions, F(x)*F(y): the joint
distribution that X and Y would have if they were independent. Comparing the two surfaces shows the dependence
between X and Y. Before version 3.10, {cmd:sjdistrub} drew this product only.{p_end}

{title:Options}
 
{p 0 4} {cmdab:hsize}    Household size. For example, if the population of interest is the population of individuals, one should weight household observations by household size.{p_end}
  
{p 0 4} {cmdab:hgroup}   Variable that conditions the analysis on a socio-demographic group. For example, this variable could equal 1 for rural households and 2 for urban ones. {p_end}

{p 0 4} {cmdab:ngroup}   Identification number of the group to select. {p_end}

{p 0 4} {cmdab:indep}    Set indep(1) to draw the distribution under independence, the product of the two marginal distributions. {p_end}

{p 0 4} {cmdab:min1}      The minimum value of the range of the X-axis. {p_end}
 
{p 0 4} {cmdab:max1}      The maximum value of the range of the X-axis. {p_end}

{p 0 4} {cmdab:par1}      The number of partitions of the range of the X-axis (an integer). {p_end}

{p 0 4} {cmdab:min2}      The minimum value of the range of the Y-axis. {p_end}
 
{p 0 4} {cmdab:max2}      The maximum value of the range of the Y-axis. {p_end}

{p 0 4} {cmdab:par2}      The number of partitions of the range of the Y-axis (an integer). {p_end}

{p 0 4} {cmdab:lab1}    To indicate the label for dimension 1. {p_end}

{p 0 4} {cmdab:lab2}    To indicate the label for dimension 2.{p_end}

{p 0 4} {cmdab:title}    To indicate the main title for the graph.{p_end}
 
{p 0 4} {cmdab:lres}      If option "1" is selected, the coordinates of the surface are listed. {p_end}

{p 0 4} {cmdab:sres}    To save the coordinates of the surface in a Stata file, indicate the name of that file using this option. {p_end}

{p 0 4} {cmdab:sresg}    To save the coordinates of the surface in a Gnuplot-ASCII file, indicate the name of that file using this option. {p_end}

{p 0 4} {cmdab:tgr}      The type of graph: 1 for a surface in 3-D (the default), 2 for a map seen from above, in 2-D. {p_end}

{p 0 4} {cmdab:wire}     To draw the surface as a wire-frame grid instead of a solid surface. {p_end}

{p 0 4} {cmdab:mesh}     To draw the solid surface with the lines of its mesh. {p_end}

{p 0 4} {cmdab:cut}      To cut the surface at a level: a plane at that level and the line where the surface crosses it (in 2-D, that line on the map; where the surface stays exactly at the level over an area, the map draws both edges of that area). With the cut, the colours follow the level: red below it, light grey at it, blue above it. {p_end}

{p 0 4} {cmdab:dgra}     Set dgra(0) to not display the graph; with sgra(), its page is still saved. {p_end}

{p 0 4} {cmdab:sgra}     To save the page of the graph (a *.html file), indicate the name of that file using this option. {p_end}

{p 0 4} {cmdab:dec}      The number of decimals of the coordinates listed with lres(1) (default: 6). {p_end}

{p 0 4} {cmdab:sgemf}    The option of the earlier versions, kept for their do-files: it now saves the page of the graph, as sgra() does. {p_end}

{title:The graph}

{p}The graph is drawn by the web browser: Stata writes a page with the surface (a *.html file that holds the
library plotly.js) and opens it. Turn the surface with the mouse, zoom with the wheel, and read the values under the
pointer. The bar at the top of the page changes the view
(Surface, Surface + mesh, Wire-frame, 2-D map of the levels by colours) and cuts the surface at the level typed in
its field; the options wire, mesh, tgr(2) and cut() only choose what the page shows first. The page needs no internet connection and can be sent to someone
else. Without sgra(), the page is written in the temporary folder of Stata. Before version 3.10, the graph was drawn
by the program gnuplot.{p_end}

{p}The buttons {cmd:Save as}, at the top of the page, write the figure as it is on the screen: {cmd:PNG} (a picture),
{cmd:SVG}, {cmd:PDF}, {cmd:EPS} and {cmd:EMF} (drawings that stay sharp at any size: EMF for Word and PowerPoint, PDF or EPS
for LaTeX, SVG for the web and Inkscape). The file goes to the download folder of the browser.{p_end}

{title:Remark}

The user has to initialise the sampling weight with the command {help svyset} before using this module to take into account this weight in the estimation of the results.

{title:Examples}
sysuse can6, replace 
sjdistrub X N, max1(40000) par1(20) max2(40000) par2(20)
sjdistrub X N, max1(40000) par1(20) max2(40000) par2(20) indep(1)
sjdistrub X N, max1(40000) par1(20) max2(40000) par2(20) tgr(2)


{title:Authors}
Abdelkrim Araar
Jean-Yves Duclos


{title:Contact}
If you note any problems, please contact {bf:Abdelkrim Araar:} {browse "mailto:aabd@ecn.ulaval.ca"}
