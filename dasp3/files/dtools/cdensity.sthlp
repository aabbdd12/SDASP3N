{smcl}
{* December 2026}{...}
{hline}
{hi:DASP 3.10 : Distributive Analysis Stata Package}{right:{bf:PEP}}
help for {hi:cdensity }{right:Dialog box:  {bf:{dialog cdensity}}}
{hline}

{title:Density curves}

{p 8 12}{cmd:cdensity}  {it:varlist}{cmd:,} [ {cmd:HSize(}{it:varname}{cmd:)} {cmd:HGroup(}{it:varname}{cmd:)} {cmd:MIN(}{it:real}{cmd:)} {cmd:MAX(}{it:real}{cmd:)} {cmd:PARTition(}{it:string}{cmd:)}
{cmd:TYPE(}{it:string}{cmd:)} {cmd:BAND(}{it:real}{cmd:)} {cmd:ADAPT(}{it:string}{cmd:)} {cmd:FAST(}{it:int}{cmd:)} {cmd:BCOR(}{it:string}{cmd:)} {cmd:BORDER(}{it:int}{cmd:)}
{cmd:POPB(}{it:int}{cmd:)} {cmd:XVAL(}{it:real}{cmd:)} {cmd:DIF(}{it:string}{cmd:)} {cmd:GCOL(}{it:string}{cmd:)} {cmd:LRES(}{it:int}{cmd:)} {cmd:DEC(}{it:int}{cmd:)} {cmd:SRES(}{it:string}{cmd:)}
{cmd:DGRA(}{it:int}{cmd:)} {cmd:SGRA(}{it:string}{cmd:)} {cmd:EGRA(}{it:string}{cmd:)} ] {p_end}

{syntab :Y-Axis, X-Axis, Title, Caption, Legend, Overall}
{synopt :{it:{help twoway_options}}}any of the options documented in 
{bind:{bf:[G]} {it:twoway_options}}{p_end}
{synoptline}

{title:Version} 15.0 and higher.

{title:Description}

{p}{cmd:cdensity} draws the density of one or several variables, or of one variable for each group, with a Gaussian kernel of bandwidth h: {p_end}

{p 4 8}{inp:f(y) = sum w K((y - y_i)/h) / (h sum w)        K(u) = exp(-u^2/2) / sqrt(2 pi)}{p_end}

{p}By default, the bandwidth of each curve is that of Silverman: h = 0.9 min(standard deviation, interquartile range/1.34) n^(-1/5). The bandwidths used are kept in r(band). {p_end}

{p}Near the lowest and the highest values, the kernel puts a part of the density outside the data. Two corrections are possible: the renormalisation of the kernel, of order 1, 2 or 3, and the
reflection of the data at the two bounds. {p_end}

{p}With xval(), the command gives the density at one value, in a table. {p_end}


{title:Options}

{p 0 4} {cmdab:hsize}    The size of the household, to count persons and not households. The sampling weight comes from {help svyset}. {p_end}

{p 0 4} {cmdab:hgroup}    A variable of groups: one curve for each group, with the first variable only. {p_end}

{p 0 4} {cmdab:min}    The lowest value of the horizontal axis: by default, 0, or the lowest value of the variable when it is negative. {p_end}

{p 0 4} {cmdab:max}    The highest value of the horizontal axis: by default, the 95th percentile of the variable, a round number. {p_end}

{p 0 4} {cmdab:partition}    The number of intervals between min() and max(): 100 by default, so 101 points. Write a larger number for more points, for example partition(500), or partition(all): every
point of the data. With the confidence intervals, write a number. {p_end}

{p 0 4} {cmdab:type}    Select "dde" for the derivative of the density. {p_end}

{p 0 4} {cmdab:band}    The bandwidth h, the same one for all the curves. By default, the bandwidth of Silverman for each curve. {p_end}

{p 0 4} {cmdab:adapt}    The adaptive bandwidth: each household has its own one, h (f(x_i)/G)^(-a), larger where the data are rare and smaller where they are many; f is a first density with the
bandwidth h, G its geometric mean, and a the sensitivity. Write adapt(yes) for a = 0.5 (Abramson, 1982), or a number between 0 (the same bandwidth for all, the default) and 1. {p_end}

{p 0 4} {cmdab:fast}    The way to compute the sums; the results are the same. 1: the fast way, for many points. 0: pair by pair. By default, the faster of the two. {p_end}

{p 0 4} {cmdab:bcor}    The correction near the bounds: "renor" (renormalisation) or "reflec" (reflection). With adapt(), the reflection only. {p_end}

{p 0 4} {cmdab:border}    The order of the renormalisation: 1 (the default), 2 or 3. {p_end}

{p 0 4} {cmdab:popb}    With hgroup(), 1 (the default): the area under the curve of each group is 1. 2: this area is the share of the group in the population. {p_end}

{p 0 4} {cmdab:xval}    One value of the variable: the density at this value, in a table, without a graph. {p_end}

{p 0 4} {cmdab:dif}    Select "c1" to draw each curve minus the first one. {p_end}

{p 0 4} {cmdab:gcol}    The colours of the curves: vivid (the default), soft or gray, and an intensity from 1 to 100, for example gcol(gray). The options of Stata lcolor(), lpattern() and lwidth()
change the lines one by one, in the order of the legend. {p_end}

{p 0 4} {cmdab:lres}    If option "1" is selected, the points of the curves are shown in a table. Use partition() for a short table, for example partition(10). {p_end}

{p 0 4} {cmdab:dec}    The number of decimals in the table of lres(1). {p_end}

{p 0 4} {cmdab:sres}    To save the points of the curves in a Stata file, give the name of this file. The variables have labels: the points, then one variable for each curve. {p_end}

{p 0 4} {cmdab:dgra}    If option "0" is selected, the graph is not displayed. {p_end}

{p 0 4} {cmdab:sgra}    To save the graph in the format of Stata (*.gph), give the name of the file. {p_end}

{p 0 4} {cmdab:egra}    To export the graph in another format, give the name of the file with its extension, for example fig.png, fig.pdf or fig.emf. {p_end}


{title:Examples}

{p 4 4 2}Each example runs by a click on the blue links under it: in the Command window, or in the dialog box filled with the same options.{p_end}

{p 0 4}{cmd:Example 1:}  The densities of the two areas.{p_end}

sysuse bkf94I, clear
cdensity exppc, hsize(size) hgroup(zone) max(200000)

{txt}      ({stata "dasp_examples ex_cdensity_01"    :example 1: click to run in command window})
{txt}      ({stata "dasp_examples ex_cdensity_db_01" :example 1: click to run in dialog box})


{p 0 4}{cmd:Example 2:}  The same, each curve weighted by the share of its group.{p_end}

sysuse bkf94I, clear
cdensity exppc, hsize(size) hgroup(zone) max(200000) popb(2) partition(500)

{txt}      ({stata "dasp_examples ex_cdensity_02"    :example 2: click to run in command window})
{txt}      ({stata "dasp_examples ex_cdensity_db_02" :example 2: click to run in dialog box})


{p 0 4}{cmd:Example 3:}  The density of the population, with a correction at the border.{p_end}

sysuse bkf94I, clear
cdensity exppc, hsize(size) max(200000) bcor(renor) border(2)

{txt}      ({stata "dasp_examples ex_cdensity_03"    :example 3: click to run in command window})
{txt}      ({stata "dasp_examples ex_cdensity_db_03" :example 3: click to run in dialog box})


{p 0 4}{cmd:Example 4:}  The densities of the two areas, with an adaptive bandwidth.{p_end}

sysuse bkf94I, clear
cdensity exppc, hsize(size) hgroup(zone) max(200000) adapt(yes)

{txt}      ({stata "dasp_examples ex_cdensity_04"    :example 4: click to run in command window})
{txt}      ({stata "dasp_examples ex_cdensity_db_04" :example 4: click to run in dialog box})


{p 0 4}{cmd:Example 5:}  The density at 41,099 francs, in each area.{p_end}

sysuse bkf94I, clear
cdensity exppc, hsize(size) hgroup(zone) xval(41099)

{txt}      ({stata "dasp_examples ex_cdensity_05"    :example 5: click to run in command window})
{txt}      ({stata "dasp_examples ex_cdensity_db_05" :example 5: click to run in dialog box})

{title:References}
{p 4 8}Abramson, I. S. (1982), On bandwidth variation in kernel estimates: a square root law, {it:Annals of Statistics}, 10, 1217-1223.{p_end}
{p 4 8}Bearse, P., J. Canals and P. Rilstone (2007), Efficient semiparametric estimation of duration models with unobserved heterogeneity, {it:Econometric Theory}, 23, 281-308.{p_end}
{p 4 8}Jones, M. C. (1993), Simple boundary correction for kernel density estimation, {it:Statistics and Computing}, 3, 135-146.{p_end}
{p 4 8}Silverman, B. W. (1986), {it:Density Estimation for Statistics and Data Analysis}, Chapman and Hall.{p_end}


{title:Authors}
Abdelkrim Araar
Jean-Yves Duclos


{title:Contact}
If you note any problems, please contact {bf:Abdelkrim Araar:} {browse "mailto:aabd@ecn.ulaval.ca"}
