{smcl}
{* December 2026}{...}
{hline}
{hi:DASP 3.10 : Distributive Analysis Stata Package}{right:{bf:PEP}}
help for {hi:cnpe }{right:Dialog box:  {bf:{dialog cnpe}}}
{hline}

{title:Nonparametric regression}

{p 8 12}{cmd:cnpe}  {it:varlist}{cmd:,} {cmd:XVAR(}{it:varname}{cmd:)} [ {cmd:HSize(}{it:varname}{cmd:)} {cmd:HGroup(}{it:varname}{cmd:)} {cmd:MIN(}{it:real}{cmd:)} {cmd:MAX(}{it:real}{cmd:)}
{cmd:PARTition(}{it:string}{cmd:)} {cmd:POP(}{it:string}{cmd:)} {cmd:TYPE(}{it:string}{cmd:)} {cmd:APProach(}{it:string}{cmd:)} {cmd:RTYPE(}{it:string}{cmd:)} {cmd:BAND(}{it:string}{cmd:)}
{cmd:ADAPT(}{it:string}{cmd:)} {cmd:FAST(}{it:int}{cmd:)} {cmd:XVAL(}{it:real}{cmd:)} {cmd:VGEN(}{it:string}{cmd:)} {cmd:DCI(}{it:string}{cmd:)} {cmd:LEVEL(}{it:real}{cmd:)}
{cmd:CONF(}{it:string}{cmd:)} {cmd:SCATter(}{it:string}{cmd:)} {cmd:DOTSize(}{it:string}{cmd:)} {cmd:DIF(}{it:string}{cmd:)} {cmd:GCOL(}{it:string}{cmd:)} {cmd:LRES(}{it:int}{cmd:)}
{cmd:DEC(}{it:int}{cmd:)} {cmd:SRES(}{it:string}{cmd:)} {cmd:DGRA(}{it:int}{cmd:)} {cmd:SGRA(}{it:string}{cmd:)} {cmd:EGRA(}{it:string}{cmd:)} ] {p_end}

{syntab :Y-Axis, X-Axis, Title, Caption, Legend, Overall}
{synopt :{it:{help twoway_options}}}any of the options documented in 
{bind:{bf:[G]} {it:twoway_options}}{p_end}
{synoptline}

{title:Version} 15.0 and higher.

{title:Description}

{p}{cmd:cnpe} estimates E[Y|X=x], the mean of a variable Y for the households whose X is near x, without choosing the form of the relation; or its derivative, dE[Y|X]/dX. Each household has the weight
w K((x - x_i)/h): the sampling weight, times the size, times a Gaussian kernel of bandwidth h. {p_end}

{p}Two approaches: the local linear one (lle, the default) fits a polynomial around each x, by weighted least squares of Y on 1, (x_i - x) and (x_i - x)^2/2; the estimate is the constant, and the
derivative is the first slope. The one of Nadaraya and Watson (nw) is the weighted mean of Y. The local linear approach is better near the bounds of the data. {p_end}

{p}The confidence interval uses the sampling design given by {help svyset}: the weights, the strata and the clusters. At each x, the standard error is the one of svy: regress (of svy: mean, with nw)
with the weights wK; the bandwidth is taken as known. The default bandwidth is that of Silverman (0.9 min(sd, iqr/1.34) n^(-1/5); for the derivative, 1.00927 and n^(-1/7)); the bandwidths used are
kept in r(band). A curve stops at the lowest and at the highest X of its households: there is no estimate outside the data. {p_end}


{title:Options}

{p 0 4} {cmdab:xvar}    The variable X. This option is required. {p_end}

{p 0 4} {cmdab:hsize}    The size of the household, to count persons and not households. The sampling weight comes from {help svyset}. {p_end}

{p 0 4} {cmdab:hgroup}    A variable of groups: one curve for each group, with the first variable only. {p_end}

{p 0 4} {cmdab:pop}    With hgroup(), select "yes" to draw the curve of the population too. {p_end}

{p 0 4} {cmdab:min}    The lowest value of the horizontal axis: by default, 0, or the lowest value of the variable when it is negative. {p_end}

{p 0 4} {cmdab:max}    The highest value of the horizontal axis: by default, the 95th percentile of the variable, a round number. {p_end}

{p 0 4} {cmdab:partition}    The number of intervals between min() and max(): 100 by default, so 101 points. Write a larger number for more points, for example partition(500), or partition(all): every
point of the data. With the confidence intervals, write a number. {p_end}

{p 0 4} {cmdab:type}    "npr" (the default), the regression; "dnp", its derivative; "ksd", the standard deviation of Y for the households near x. {p_end}

{p 0 4} {cmdab:approach}    "lle" (the default), local linear; "nw", Nadaraya-Watson. {p_end}

{p 0 4} {cmdab:rtype}    The horizontal axis: "lvl" (the default), the values of X; "prc", the percentiles of X: min() and max() are then between 0 and 1. {p_end}

{p 0 4} {cmdab:band}    The bandwidth h. By default, that of Silverman, computed with all the households, the same one for all the curves. band(group): one bandwidth for each group, computed with its own households. {p_end}

{p 0 4} {cmdab:adapt}    The adaptive bandwidth: each household has its own one, h (f(x_i)/G)^(-a), larger where the data are rare and smaller where they are many; f is a first density with the
bandwidth h, G its geometric mean, and a the sensitivity. Write adapt(yes) for a = 0.5 (Abramson, 1982), or a number between 0 (the same bandwidth for all, the default) and 1. {p_end}

{p 0 4} {cmdab:fast}    The way to compute the sums; the results are the same. 1: the fast way, for many points. 0: pair by pair. By default, the faster of the two. {p_end}

{p 0 4} {cmdab:scatter}    The points (X, Y) of the observations behind the curves. Select "yes" (5,000 points at most, chosen at random), "all", or another number. With yes or a number, the highest
1% of Y is not shown if it crushes the curves. When Y has few values (a number of persons), the points are moved a little up or down, so that they do not hide each other. A note under the graph tells
it; the curves always use all the observations. {p_end}

{p 0 4} {cmdab:dotsize}    The size of these points, for example dotsize(tiny) or dotsize(0.5). {p_end}

{p 0 4} {cmdab:xval}    One value of X (or one percentile, with rtype(prc)): the estimate at this value, in a table, without a graph. {p_end}

{p 0 4} {cmdab:vgen}    Select "yes" to create a variable: the value predicted for each household, _npe_ and the name of Y (_nped_ for the derivative). With nw, the household itself is not used for its own prediction. {p_end}

{p 0 4} {cmdab:dci}    Select "yes" to draw the curves with their confidence intervals. {p_end}

{p 0 4} {cmdab:level}    The confidence level, in percent: 95 by default. {p_end}

{p 0 4} {cmdab:conf}    The type of the confidence interval: "ts" (two-sided, the default), "lb" (lower bound) or "ub" (upper bound). {p_end}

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

{p 0 4}{cmd:Example 1:}  The net income, the tax and the transfers along the gross income.{p_end}

sysuse can6, clear
cnpe N T B, xvar(X) max(60000)

{txt}      ({stata "dasp_examples ex_cnpe_01"    :example 1: click to run in command window})
{txt}      ({stata "dasp_examples ex_cnpe_db_01" :example 1: click to run in dialog box})


{p 0 4}{cmd:Example 2:}  The derivatives of the tax and of the transfers.{p_end}

sysuse can6, clear
cnpe T B, xvar(X) max(60000) type(dnp)

{txt}      ({stata "dasp_examples ex_cnpe_02"    :example 2: click to run in command window})
{txt}      ({stata "dasp_examples ex_cnpe_db_02" :example 2: click to run in dialog box})


{p 0 4}{cmd:Example 3:}  The size of the household along the expenditure, by area, with confidence intervals.{p_end}

sysuse bkf94I, clear
cnpe size, xvar(exppc) hgroup(zone) max(200000) dci(yes)

{txt}      ({stata "dasp_examples ex_cnpe_03"    :example 3: click to run in command window})
{txt}      ({stata "dasp_examples ex_cnpe_db_03" :example 3: click to run in dialog box})


{p 0 4}{cmd:Example 4:}  The same, with an adaptive bandwidth and the points of the data.{p_end}

sysuse bkf94I, clear
cnpe size, xvar(exppc) hgroup(zone) max(200000) band(group) adapt(yes) scatter(yes)

{txt}      ({stata "dasp_examples ex_cnpe_04"    :example 4: click to run in command window})
{txt}      ({stata "dasp_examples ex_cnpe_db_04" :example 4: click to run in dialog box})


{p 0 4}{cmd:Example 5:}  The expected size of the household at 41,099 francs.{p_end}

sysuse bkf94I, clear
cnpe size, xvar(exppc) xval(41099) dci(yes)

{txt}      ({stata "dasp_examples ex_cnpe_05"    :example 5: click to run in command window})
{txt}      ({stata "dasp_examples ex_cnpe_db_05" :example 5: click to run in dialog box})

{title:References}
{p 4 8}Abramson, I. S. (1982), On bandwidth variation in kernel estimates: a square root law, {it:Annals of Statistics}, 10, 1217-1223.{p_end}
{p 4 8}Fan, J. and I. Gijbels (1992), Variable bandwidth and local linear regression smoothers, {it:Annals of Statistics}, 20, 2008-2036.{p_end}
{p 4 8}Fan, J. and I. Gijbels (1996), {it:Local Polynomial Modelling and Its Applications}, Chapman and Hall.{p_end}
{p 4 8}Haerdle, W. (1990), {it:Applied Nonparametric Regression}, Cambridge University Press.{p_end}


{title:Authors}
Abdelkrim Araar
Jean-Yves Duclos


{title:Contact}
If you note any problems, please contact {bf:Abdelkrim Araar:} {browse "mailto:aabd@ecn.ulaval.ca"}
