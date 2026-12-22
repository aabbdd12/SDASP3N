{smcl}
{* 22dec2026}{...}
{hline}
{hi:DASP 3.10: Distributive Analysis Stata Package}{right:{bf:PEP}}
help for {hi:cnpe}{right:Dialog box: {bf:{dialog cnpe}}}
{hline}

{title:Title}

{p2colset 5 11 13 2}{...}
{p2col:{bf:cnpe} {hline 2}}Nonparametric regression curves, and their derivatives{p_end}
{p2colreset}{...}


{marker syntax}{...}
{title:Syntax}

{p 8 16 2}
{cmd:cnpe} {varlist}{cmd:,} {opth xvar(varname)} [{cmd:,} {it:options}]

{p 4 4 2}
{it:varlist} is one or several variables Y, for example a tax and a transfer: one curve E[Y|X] for each one. With
{cmd:hgroup()}, give one variable only.{p_end}

{synoptset 24 tabbed}{...}
{synopthdr}
{synoptline}
{syntab:The curves}
{synopt:* {opth xvar(varname)}}the variable X of the horizontal axis{p_end}
{synopt:{opth hs:ize(varname)}}size of the household; the results then count persons{p_end}
{synopt:{opth hg:roup(varname)}}one curve for each group{p_end}
{synopt:{opt pop(yes)}}with {cmd:hgroup()}, the curve of the population too{p_end}
{synopt:{opt type(dnp|ksd)}}the derivative, or the standard deviation of Y at each level of X{p_end}
{synopt:{opt app:roach(nw)}}the approach of Nadaraya and Watson; by default, local linear{p_end}
{synopt:{opt rtype(prc)}}the percentiles of X on the horizontal axis{p_end}
{synopt:{opt min(#)} {opt max(#)}}the range of the horizontal axis{p_end}
{synopt:{opt part:ition(#|all)}}the points where the curves are computed{p_end}
{synopt:{opt dif(c1)}}each curve minus the first one{p_end}

{syntab:The bandwidth}
{synopt:{opt band(#|group)}}the bandwidth, or one for each group; by default, the rule of Silverman{p_end}
{synopt:{opt adapt(yes|#)}}the adaptive bandwidth; {cmd:yes} is 0.5{p_end}
{synopt:{opt fast(0|1)}}the way to add the local weights; the results are the same{p_end}

{syntab:Confidence interval}
{synopt:{opt dci(yes)}}draw the confidence intervals{p_end}
{synopt:{opt level(#)}}the confidence level; default {cmd:level(95)}{p_end}
{synopt:{opt conf(ts|lb|ub)}}two-sided, the default, lower bound or upper bound{p_end}

{syntab:Values at given points}
{synopt:{opt xval(numlist)}}the curves at these values of X, in a table, with their standard errors{p_end}

{syntab:Other results}
{synopt:{opt scatter(yes|all|#)}}the points of the households behind the curves{p_end}
{synopt:{opt dotsize(text)}}the size of these points{p_end}
{synopt:{opt vgen(yes)}}new variables: the predicted value of each household{p_end}

{syntab:Results}
{synopt:{opt lres(1)}}show the points of the curves in a table{p_end}
{synopt:{opt dec(#)}}the decimals of that table{p_end}
{synopt:{opt sres(filename)}}save the points of the curves in a Stata file{p_end}

{syntab:Graph}
{synopt:{opt dgra(0)}}no graph; by default, the graph is drawn{p_end}
{synopt:{opt sgra(filename)}}save the graph in the format of Stata (*.gph){p_end}
{synopt:{opt egra(filename)}}export the graph: fig.png, fig.pdf, fig.emf...{p_end}
{synopt:{opt gcol(colours)}}the colours: vivid, the default, soft or gray{p_end}
{synopt:{it:twoway_options}}any option of {help twoway_options}{p_end}
{synoptline}
{p 4 6 2}* {cmd:xvar()} is required. The sampling weight comes from {help svyset}.{p_end}

{marker description}{...}
{title:Description}

{pstd}
{cmd:cnpe} draws the nonparametric regression of Y on X: the expected value of Y at each level of X, E[Y|X = x], without a
form chosen in advance. The households close to x count more. With {cmd:type(dnp)}, the derivative: the effect of one more unit
of X on the mean of Y, for example a marginal rate of tax.{p_end}

{pstd}
The curve shows a mean at each level of X. It does not say that X is the cause.{p_end}

{pstd}
Section 13.9 of the {browse "https://aabbdd12.github.io/SDASP3N/manual/DASP_MANUAL_V310.pdf#page=308":DASP 3.10 manual} gives the method
and the examples.{p_end}


{marker options}{...}
{title:Options}

{dlgtab:The curves}

{phang}
{opth xvar(varname)} is the variable X of the horizontal axis, for example the gross income. It is required.{p_end}

{phang}
{opth hsize(varname)} is the size of the household. With it, each household counts as many times as it has members: the
curves are those of the persons, not of the households.{p_end}

{phang}
{opth hgroup(varname)} draws one curve for each group, for example rural and urban. With {cmd:hgroup()}, {it:varlist} has one
variable only. The labels of the values of the variable name the curves.{p_end}

{phang}
{opt pop(yes)}: with {cmd:hgroup()}, the curve of the population is drawn too, in black, with or without the confidence
intervals. By default, the curves of the groups only. With {cmd:dif(c1)}, each curve is then the difference with the population. In the dialog box, it is the first box of the tab Graphical Results.{p_end}

{phang}
{opt type(dnp|ksd)} gives the derivative of E[Y|X], with {cmd:dnp}, or the standard deviation of Y at each level of X, with
{cmd:ksd}. By default, the regression E[Y|X].{p_end}

{phang}
{opt approach(nw)} uses the approach of Nadaraya and Watson: a weighted mean. By default, the local linear approach, which
is better at the bounds of the data (Fan and Gijbels, 1996).{p_end}

{phang}
{opt rtype(prc)} puts the percentiles of X on the horizontal axis, between 0 and 1. By default, the values of X.{p_end}

{phang}
{opt min(#)} is the lowest value of the horizontal axis; by default 0, or the lowest value of X when it is negative.{p_end}

{phang}
{opt max(#)} is the highest value; by default, the 95th percentile of X, rounded.{p_end}

{phang}
{opt partition(#|all)} sets the points where the curves are computed. By default, {cmd:partition(100)}: 100 intervals of the same
width, so 101 points from {cmd:min()} to {cmd:max()}. With {cmd:partition(all)}, each value of the data is a point: the curve is
exact. {cmd:partition(all)} is for the curves without confidence intervals.{p_end}

{phang}
{opt dif(c1)} draws each curve minus the first one or, with {cmd:pop(yes)}, minus the population. It is for the curves
without confidence intervals.{p_end}

{dlgtab:The bandwidth}

{phang}
{opt band(#|group)} is the bandwidth h. By default, the rule of Silverman, the same for all the curves of a graph; with
{cmd:band(group)}, each group has its own. For a derivative, it is larger.{p_end}

{phang}
{opt adapt(yes|#)} gives each household its own bandwidth, larger where the households are rare (Fan and Gijbels, 1992),
as in {help cdensity}.{p_end}

{phang}
{opt fast(0|1)} is the way to add the local weights, as in {help cdensity}. The results are the same. In the dialog box: Sum of
the local weights.{p_end}

{dlgtab:Confidence interval}

{phang}
{opt dci(yes)} draws the confidence interval of each curve: of E[Y|X], or of its derivative with {cmd:type(dnp)}. Not with
{cmd:type(ksd)}: the standard deviation is drawn without it.{p_end}

{phang}
{opt level(#)} is the confidence level, in percent; by default 95.{p_end}

{phang}
{opt conf(ts|lb|ub)} is the kind of interval: two-sided, the default, or with a lower bound only, or with an upper bound only.{p_end}

{dlgtab:Values at given points}

{phang}
{opt xval(numlist)} gives the curves at these values of X, for example {cmd:xval(30000 41099)}: one table for each value, with the estimate, its standard error, t, P>|t| and the confidence interval of
{cmd:level()} and {cmd:conf()}. No graph is drawn. With {cmd:hgroup()} and {cmd:pop(yes)}, the last row of each table is the population, as the curve of the population. The options of the curves, {cmd:lres()}, {cmd:sres()}, {cmd:sgra()}, {cmd:egra()}, {cmd:vgen()} and {cmd:scatter()}, are not possible with {cmd:xval()}. With {cmd:rtype(prc)}, the values are percentiles. Not
with {cmd:dif()}. In the dialog box: Estimates, Values at given points (a table).{p_end}

{dlgtab:Other results}

{phang}
{opt scatter(yes|all|#)} draws the households behind the curves, one point for each one: 5,000 at most, chosen at random, with
{cmd:yes}; all of them with {cmd:all}; or another number. The curves always use all the households.{p_end}

{phang}
{opt dotsize(text)} is the size of these points, for example {cmd:tiny}.{p_end}

{phang}
{opt vgen(yes)} creates new variables: the predicted value of each household. Their names begin with {cmd:_npe_}.{p_end}

{dlgtab:Results}

{phang}
{opt lres(1)} shows the points of the curves in a table, with their confidence intervals when {cmd:dci(yes)} is given. For a
short table, use {cmd:partition()}, for example {cmd:partition(10)}.{p_end}

{phang}
{opt dec(#)} is the number of decimals of that table.{p_end}

{phang}
{opt sres(filename)} saves the points of the curves in a Stata file: one variable for the horizontal axis, then one variable
for each curve, each with its label.{p_end}

{dlgtab:Graph}

{phang}
{opt dgra(0)} gives no graph. By default, the graph is drawn.{p_end}

{phang}
{opt sgra(filename)} saves the graph in the format of Stata (*.gph).{p_end}

{phang}
{opt egra(filename)} exports the graph in the format of the extension of the file: fig.png, fig.pdf or fig.emf, for
example.{p_end}

{phang}
{opt gcol(colours)} sets the colours of the curves: {cmd:vivid}, the default, {cmd:soft} or {cmd:gray}, and an intensity from 1 to
100, for example {cmd:gcol(gray 80)}. The options of Stata {cmd:lcolor()}, {cmd:lpattern()} and {cmd:lwidth()} change the lines
one by one, in the order of the legend: {cmd:lcolor(gs9 navy red)}.{p_end}

{phang}
{it:twoway_options} are the options of {help twoway_options}: titles, axes, legend, and so on.{p_end}


{marker formula}{...}
{title:How it is calculated}

{pstd}
At the point x, a household with Xᵢ has the local weight Kᵢ(x) of {help cdensity}. The approach of Nadaraya and Watson is a
weighted mean (Härdle, 1990):{p_end}

                   Σᵢ wᵢ Kᵢ(x) Yᵢ
      E[Y|X = x] = ──────────────
                    Σᵢ wᵢ Kᵢ(x)

{pstd}
Its derivative is the derivative of this ratio in x. The standard errors of the two are those of a ratio of totals, with the
sampling design; the bandwidth is taken as known.{p_end}

{pstd}
The local linear approach, the default, makes a weighted regression around x:{p_end}

{p 8 8 2}min over b₀, b₁, b₂ of Σᵢ wᵢ Kᵢ(x) (Yᵢ − b₀ − b₁(Xᵢ − x) − b₂(Xᵢ − x)²/2)²{p_end}

{pstd}
The constant b₀ is the estimate at x, and b₁ the derivative. Their standard errors are those of {cmd:svy: regress} with the
weights wᵢ Kᵢ(x), with the strata and the primary sampling units of the design; the bandwidth is taken as known.{p_end}


{marker remarks}{...}
{title:Remarks}

{pstd}
The sampling design comes from {help svyset}: the weight, the strata and the primary sampling units. Without {cmd:svyset}, each
observation has the same weight and the sample is a simple random sample.{p_end}

{pstd}
An observation with a missing value in a variable of the command is left out, with a message that gives the number of observations
left out.{p_end}


{marker examples}{...}
{title:Examples}

{p 4 4 2}Each example runs by a click on the blue links under it: in the Command window, or in the dialog box filled with the same options.{p_end}

{p 0 4}{cmd:Example 1:}  The net income, the tax and the transfers along the gross income.{p_end}

sysuse can6, clear
cnpe N T B, xvar(X) max(60000)

{txt}      (Example 1: {stata "dasp_examples ex_cnpe_01":Run in Command Window} || {stata "dasp_examples ex_cnpe_db_01":Run in Dialog Box})


{p 0 4}{cmd:Example 2:}  The derivatives of the tax and of the transfers.{p_end}

sysuse can6, clear
cnpe T B, xvar(X) max(60000) type(dnp)

{txt}      (Example 2: {stata "dasp_examples ex_cnpe_02":Run in Command Window} || {stata "dasp_examples ex_cnpe_db_02":Run in Dialog Box})


{p 0 4}{cmd:Example 3:}  The size of the household along the expenditure, by area, with confidence intervals.{p_end}

sysuse bkf94I, clear
cnpe size, xvar(exppc) hgroup(zone) max(200000) dci(yes)

{txt}      (Example 3: {stata "dasp_examples ex_cnpe_03":Run in Command Window} || {stata "dasp_examples ex_cnpe_db_03":Run in Dialog Box})


{p 0 4}{cmd:Example 4:}  The same, with an adaptive bandwidth and the points of the data.{p_end}

sysuse bkf94I, clear
cnpe size, xvar(exppc) hgroup(zone) max(200000) band(group) adapt(yes) scatter(yes)

{txt}      (Example 4: {stata "dasp_examples ex_cnpe_04":Run in Command Window} || {stata "dasp_examples ex_cnpe_db_04":Run in Dialog Box})


{p 0 4}{cmd:Example 5:}  The expected size of the household at 41,099 francs.{p_end}

sysuse bkf94I, clear
cnpe size, xvar(exppc) xval(41099)

{txt}      (Example 5: {stata "dasp_examples ex_cnpe_05":Run in Command Window} || {stata "dasp_examples ex_cnpe_db_05":Run in Dialog Box})


{marker results}{...}
{title:Stored results}

{pstd}
{cmd:cnpe} stores in {cmd:r()}:{p_end}

{synoptset 14 tabbed}{...}
{p2col 5 14 18 2: Scalars}{p_end}
{synopt:{cmd:r(points)}}the number of points of the curves{p_end}
{synopt:{cmd:r(min)}}the lowest value of the horizontal axis{p_end}
{synopt:{cmd:r(max)}}the highest value of the horizontal axis{p_end}

{p2col 5 14 18 2: Matrices}{p_end}
{synopt:{cmd:r(est)}}with {cmd:xval()}: the estimates, one row for each curve, one column for each value{p_end}
{synopt:{cmd:r(se)}}their standard errors{p_end}
{synopt:{cmd:r(lb)}, {cmd:r(ub)}}the bounds of their confidence intervals{p_end}
{synopt:{cmd:r(band)}}the bandwidth of each curve{p_end}

{p2col 5 14 18 2: Macros}{p_end}
{synopt:{cmd:r(xval)}}with {cmd:xval()}: the values{p_end}

{pstd}
With {cmd:xval()} and the standard errors, {cmd:cnpe} also stores the estimates of its table in {cmd:e()}, as the indices do: {cmd:e(b)}, {cmd:e(se)} and {cmd:e(table)} (the rows b, se, t, pvalue, ll, ul, df and crit), one column for each curve and each value; with several values, each value is an equation, named by the value (p = 0.5 gives p_0_5:). Also {cmd:e(xval)}, the values, and {cmd:e(df_r)}, {cmd:e(level)}, {cmd:e(conf)}, {cmd:e(cmd)}, {cmd:e(title)}. Without {cmd:xval()}, {cmd:cnpe} leaves {cmd:e()} as it was: the estimates of a regression, for example, stay.{p_end}


{marker references}{...}
{title:References}

{phang}
Fan, J. and Gijbels, I. (1992). "Variable Bandwidth and Local Linear Regression Smoothers". {it:Annals of Statistics}, 20(4),
2008-2036.{p_end}

{phang}
Fan, J. and Gijbels, I. (1996). {it:Local Polynomial Modelling and Its Applications}. London: Chapman and Hall.{p_end}

{phang}
Härdle, W. (1990). {it:Applied Nonparametric Regression}. Cambridge: Cambridge University Press.{p_end}

{phang}
Silverman, B. W. (1986). {it:Density Estimation for Statistics and Data Analysis}. London: Chapman and Hall.{p_end}


{marker authors}{...}
{title:Authors}

{pstd}
Abdelkrim Araar and Jean-Yves Duclos{p_end}

{pstd}
For a problem or a question, write to {browse "mailto:aabd@ecn.ulaval.ca":Abdelkrim Araar}.{p_end}
