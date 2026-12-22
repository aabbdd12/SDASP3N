{smcl}
{* December 2026}{...}
{hline}
{hi:DASP 3.10 : Distributive Analysis Stata Package}{right:{bf:PEP}}
help for {hi:sjdistrub }{right:Dialog box:  {bf:{dialog sjdistrub}}}
{hline}

{title:Joint distribution function}

{p 8 12}{cmd:sjdistrub}  {it:var1 var2}{cmd:,} [ {cmd:HSize(}{it:varname}{cmd:)} {cmd:HGroup(}{it:varname}{cmd:)} {cmd:NGroup(}{it:int}{cmd:)} {cmd:MIN1(}{it:real}{cmd:)} {cmd:MAX1(}{it:real}{cmd:)}
{cmd:PAR1(}{it:int}{cmd:)} {cmd:MIN2(}{it:real}{cmd:)} {cmd:MAX2(}{it:real}{cmd:)} {cmd:PAR2(}{it:int}{cmd:)} {cmd:INDEP(}{it:int}{cmd:)} {cmd:TGR(}{it:int}{cmd:)} {cmd:CUT(}{it:real}{cmd:)}
{cmd:LAB1(}{it:string}{cmd:)} {cmd:LAB2(}{it:string}{cmd:)} {cmd:TITLE(}{it:string}{cmd:)} {cmd:LRES(}{it:int}{cmd:)} {cmd:DEC(}{it:int}{cmd:)} {cmd:SRES(}{it:string}{cmd:)} {cmd:DGRA(}{it:int}{cmd:)}
{cmd:SGRA(}{it:string}{cmd:)} ] {p_end}

{title:Version} 15.0 and higher.

{title:Description}

{p}{cmd:sjdistrub} draws the joint distribution function of two variables: F(x,y) is the share of the population with a first variable of x or less, and a second variable of y or less. The figure is a
surface, in a page of the web browser that the mouse turns. {p_end}


{title:Options}

{p 0 4} {cmdab:hsize}    The size of the household, to count persons and not households. The sampling weight comes from {help svyset}. {p_end}

{p 0 4} {cmdab:hgroup}    A variable of groups: the surface is that of one group, whose code is given by ngroup(). {p_end}

{p 0 4} {cmdab:ngroup}    The code of the group: 1 by default. {p_end}

{p 0 4} {cmdab:min1, max1}    The range of the first variable: by default, from 0 to the 95th percentile, a round number. {p_end}

{p 0 4} {cmdab:min2, max2}    The range of the second variable. {p_end}

{p 0 4} {cmdab:par1, par2}    The number of intervals of each variable: 50 by default, so 51 x 51 = 2601 points. {p_end}

{p 0 4} {cmdab:indep}    If option "1" is selected, the surface is the product F(x) F(y) of the two marginal distributions: the joint distribution if the two variables were independent. {p_end}

{p 0 4} {cmdab:tgr}    1 (the default), a surface; 2, a map with contour lines. The page has buttons for the two. {p_end}

{p 0 4} {cmdab:cut}    A level where the surface is cut by a plane. {p_end}

{p 0 4} {cmdab:wire, mesh}    The surface drawn with lines; the surface with its grid. {p_end}

{p 0 4} {cmdab:lab1, lab2}    The names of the two variables on the figure. {p_end}

{p 0 4} {cmdab:title}    The title of the figure. {p_end}

{p 0 4} {cmdab:lres}    If option "1" is selected, the points are listed. {p_end}

{p 0 4} {cmdab:dec}    The number of decimals of this list. {p_end}

{p 0 4} {cmdab:sres}    To save the points in a Stata file, give its name: __xx, __yy and __zz. {p_end}

{p 0 4} {cmdab:dgra}    If option "0" is selected, the figure is not shown. {p_end}

{p 0 4} {cmdab:sgra}    To save the page of the figure (*.html), give its name. {p_end}


{title:Examples}

{p 4 4 2}Each example runs by a click on the blue links under it: in the Command window, or in the dialog box filled with the same options.{p_end}

{p 0 4}{cmd:Example 1:}  The joint distribution function of the gross and of the net incomes.{p_end}

sysuse can6, clear
sjdistrub X N, min1(0) max1(60000) min2(0) max2(60000)

{txt}      ({stata "dasp_examples ex_sjdistrub_01"    :example 1: click to run in command window})
{txt}      ({stata "dasp_examples ex_sjdistrub_db_01" :example 1: click to run in dialog box})


{p 0 4}{cmd:Example 2:}  The same, compared with the one of two independent incomes.{p_end}

sysuse can6, clear
sjdistrub X N, min1(0) max1(60000) min2(0) max2(60000) indep(1)

{txt}      ({stata "dasp_examples ex_sjdistrub_02"    :example 2: click to run in command window})
{txt}      ({stata "dasp_examples ex_sjdistrub_db_02" :example 2: click to run in dialog box})

{title:Authors}
Abdelkrim Araar
Jean-Yves Duclos


{title:Contact}
If you note any problems, please contact {bf:Abdelkrim Araar:} {browse "mailto:aabd@ecn.ulaval.ca"}
