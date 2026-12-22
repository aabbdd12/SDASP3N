{smcl}
{* 22dec2026}{...}
{hline}
{hi:DASP 3.10: Distributive Analysis Stata Package}{right:{bf:PEP}}
help for {hi:cdomc2d}{right:Dialog box: {bf:{dialog cdomc2d}}}
{hline}

{title:Title}

{p2colset 5 13 15 2}{...}
{p2col:{bf:cdomc2d} {hline 2}}Comparing the consumption dominance curves of two goods{p_end}
{p2colreset}{...}


{marker syntax}{...}
{title:Syntax}

{p 8 13 2}
{cmd:cdomc2d} {it:good1} {it:good2}{cmd:,} {opth inc(varname)} [{it:options}]

{p 4 4 2}
{it:good1} and {it:good2} are the expenditures on the two goods, per person or per household, in the same unit as the variable
of welfare.{p_end}

{synoptset 26 tabbed}{...}
{synopthdr}
{synoptline}
{syntab:The households}
{p2coldent:* {opth inc(varname)}}the living standard, compared with the poverty line{p_end}
{synopt:{opth hs:ize(varname)}}size of the household; the results then count persons{p_end}
{synopt:{opth hg:roup(varname)}}one row or one curve for each group{p_end}
{synopt:{opt pop(yes)}}with {cmd:hgroup()}: the curve of the population too{p_end}

{syntab:The comparison}
{synopt:{opt est(dif|rat)}}the curve of good 2 minus the one of good 1, or over it; default {cmd:dif}{p_end}
{synopt:{opt cnor(yes)}}divide each curve by the mean of the good{p_end}
{synopt:{opt order(#)}}1: the headcount; 2: the poverty gap; 3: the squared gap; default 1{p_end}
{synopt:{opt prc(#)}}the change of the price, in percent, for the difference; default 1{p_end}
{synopt:{opt fnor(no)}}the poverty index not divided by the line{p_end}

{syntab:The poverty line}
{synopt:{opt pline(#)}}one poverty line: the results are in a table{p_end}
{synopt:{opt min(#)} {opt max(#)}}a range of lines: the results are curves; default 0 to the 95th percentile{p_end}

{syntab:The results}
{synopt:{opt dec(#)}}the number of decimals; default: automatic{p_end}

{syntab:The curves}
{synopt:{opt dci(yes)}}the curves with their confidence intervals{p_end}
{synopt:{opt level(#)}}the level of confidence; default 95{p_end}
{synopt:{opt conf(ts|lb|ub)}}a two-sided interval, or one bound; default {cmd:ts}{p_end}
{synopt:{opt partition(#)}}the number of intervals of the curves; default 100{p_end}
{synopt:{opt lres(1)}}list the points of the curves{p_end}
{synopt:{opt sres(filename)}}save the points in a file{p_end}
{synopt:{opt dgra(0)}}without the graph{p_end}
{synopt:{opt sgra(filename)}}save the graph{p_end}
{synopt:{opt egra(filename)}}export the graph as an image{p_end}
{synoptline}
{p 4 6 2}* This option is required.{p_end}
{p 4 6 2}The sampling weight comes from {help svyset}.{p_end}


{marker description}{...}
{title:Description}

{pstd}
A government wants to reduce poverty, but it cannot lose revenue. It can reduce the tax on one good, and increase the tax on
another one. Which two goods? {cmd:cdomc2d} compares the consumption dominance curves of two goods (see {help cdomc}): their
difference CD₂(z) − CD₁(z), or their ratio CD₂(z)/CD₁(z), with the confidence interval.{p_end}

{pstd}
With a very low line, there are only a few poor persons in the sample, and the ratio can take any value: choose {cmd:min()} so that
the headcount is at least some percent.{p_end}

{pstd}
Section 12.5 of the {browse "https://aabbdd12.github.io/SDASP3N/manual/DASP_MANUAL_V310.pdf#page=280":DASP 3.10 manual} gives the method and the examples.{p_end}

{marker options}{...}
{title:Options}

{dlgtab:The households}

{phang}
{opth inc(varname)} is the living standard, compared with the poverty line. It is required.{p_end}

{phang}
{opth hsize(varname)} is the size of the household. The results then count persons, not households.{p_end}

{phang}
{opth hgroup(varname)} gives one row, or one curve, for each group. The table always has the row of the population;
{opt pop(yes)} adds its curve.{p_end}

{dlgtab:The comparison}

{phang}
{opt est(dif|rat)}: {cmd:dif}, the curve of good 2 minus the one of good 1, the default; {cmd:rat}, the curve of good 2 over
the one of good 1.{p_end}

{phang}
{opt cnor(yes)} divides each curve by the mean of the good: use it for a tax reform, where the State takes and gives the
same amount.{p_end}

{phang}
{opt order(#)} is the order: {cmd:1}, the headcount, the default; {cmd:2}, the poverty gap; {cmd:3}, the squared gap.
{opt prc(#)} is the change of the price, in percent, for the difference: 1 by default. {opt fnor(no)}: the poverty index is not
divided by the line.{p_end}

{dlgtab:The poverty line}

{phang}
{opt pline(#)} is one poverty line: the results are then in a table, with their standard errors.{p_end}

{phang}
{opt min(#)} and {opt max(#)} give a range of poverty lines: the results are then curves. Without {cmd:pline()} and
{cmd:max()}, the range goes from 0 to the 95th percentile of the welfare of the persons, a round number (271,290 gives
300,000).{p_end}

{dlgtab:The results}

{phang}
{opt dec(#)} is the number of decimals of the table: by default, four digits for the smallest estimate.{p_end}

{dlgtab:The curves}

{phang}
{opt dci(yes)} draws the curves with their confidence intervals, at the level {opt level(#)} (95 by default);
{opt conf(ts|lb|ub)} gives a two-sided interval, the default, or one bound. A table always has its standard errors.{p_end}

{phang}
{opt partition(#)} is the number of intervals of the curves: 100 by default, so 101 points from {cmd:min()} to
{cmd:max()}.{p_end}

{phang}
{opt lres(1)} lists the points of the curves, and {opt sres(filename)} saves them in a Stata file. {opt dgra(0)} gives the
points without the graph.{p_end}

{phang}
{opt sgra(filename)} saves the graph in the Stata format (*.gph); {opt egra(filename)} exports it (*.png, *.pdf, *.emf...).
The options of {help twoway_options} are accepted, for example {cmd:title()}, and the colours of the lines in the order of the
legend, {cmd:lcolor()}, {cmd:lpattern()} and {cmd:lwidth()}.{p_end}


{marker formula}{...}
{title:How it is calculated}

{pstd}
The reform changes the prices of the two goods, and the revenue stays the same. The poverty index P(z; α) falls when{p_end}

      CD₂(z; α)/μ₂
      ────────────  >  γ
      CD₁(z; α)/μ₁

{pstd}
γ is the revenue lost when the consumers of good 2 gain 1, over the revenue obtained when the consumers of good 1 pay 1; it is 1
when the taxes do not change the behaviour of the consumers. If the condition is true for all the lines of a range, the reform
reduces poverty whatever the line of this range (Duclos, Makdissi and Wodon 2008). The two curves come from the same households:
the standard error of the difference and of the ratio takes it into account.{p_end}

{marker remarks}{...}
{title:Remarks}

{pstd}
The sampling design comes from {help svyset}: the weight, the strata and the primary sampling units. Without {cmd:svyset},
each observation has the same weight and the sample is a simple random sample.{p_end}

{pstd}
An observation with a missing value in a good, in {cmd:inc()}, in {cmd:hsize()} or in {cmd:hgroup()} is left out, with a message that gives the number of observations
left out.{p_end}


{marker results}{...}
{title:Stored results}

{pstd}
With {cmd:pline()}, {cmd:cdomc2d} stores in {cmd:r()}: {cmd:r(cd)}, the matrix of the table (the estimate, the standard error, the lower
and the upper bound); {cmd:r(cdomc)} and {cmd:r(scdomc)}, the estimate and its standard error; {cmd:r(pline)}. With the curves of the
ratio: {cmd:r(gamma)}, the lowest ratio over the range of lines, below which the reform reduces poverty whatever the line, and
{cmd:r(gamma_lb)}, the lowest lower bound; also {cmd:r(points)}, {cmd:r(min)} and {cmd:r(max)}.{p_end}

{marker examples}{...}
{title:Examples}

{p 4 4 2}Each example runs by a click on the blue links under it: in the Command window, or in the dialog box filled with the same options.{p_end}

{p 0 4}{cmd:Example 1:}  The difference between the curves of food and housing, at the line of 262 dollars.{p_end}

sysuse Namibia_2004, clear
cdomc2d hcons1 hcons3, inc(apci) hsize(hsize) order(2) pline(262) cnor(yes)

{txt}      (Example 1: {stata "dasp_examples ex_cdomc2d_01":Run in Command Window} || {stata "dasp_examples ex_cdomc2d_db_01":Run in Dialog Box})


{p 0 4}{cmd:Example 2:}  The ratio of the two curves, from 0 to 1,000 dollars.{p_end}

sysuse Namibia_2004, clear
cdomc2d hcons1 hcons3, inc(apci) hsize(hsize) order(2) min(0) max(1000) cnor(yes) est(rat)

{txt}      (Example 2: {stata "dasp_examples ex_cdomc2d_02":Run in Command Window} || {stata "dasp_examples ex_cdomc2d_db_02":Run in Dialog Box})


{p 0 4}{cmd:Example 3:}  The difference, with confidence intervals.{p_end}

sysuse Namibia_2004, clear
cdomc2d hcons1 hcons3, inc(apci) hsize(hsize) order(2) min(0) max(1000) cnor(yes) dci(yes)

{txt}      (Example 3: {stata "dasp_examples ex_cdomc2d_03":Run in Command Window} || {stata "dasp_examples ex_cdomc2d_db_03":Run in Dialog Box})


{marker references}{...}
{title:References}

{phang}
Duclos, J.-Y., P. Makdissi and Q. Wodon (2008). "Socially Improving Tax Reforms". {it:International Economic Review}, 49(4), 1505-1537.{p_end}

{phang}
Makdissi, P. and Q. Wodon (2002). "Consumption Dominance Curves: Testing for the Impact of Indirect Tax Reforms on Poverty". {it:Economics Letters}, 75(2), 227-235.{p_end}


{marker authors}{...}
{title:Authors}

{pstd}
Abdelkrim Araar and Jean-Yves Duclos{p_end}

{pstd}
For a problem or a question, write to {browse "mailto:aabd@ecn.ulaval.ca":Abdelkrim Araar}.{p_end}
