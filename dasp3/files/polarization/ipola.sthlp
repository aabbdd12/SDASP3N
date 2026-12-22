{smcl}
{* 22dec2026}{...}
{hline}
{hi:DASP 3.10: Distributive Analysis Stata Package}{right:{bf:PEP}}
help for {hi:ipola}{right:Dialog box: {bf:{dialog ipola}}}
{hline}

{title:Title}

{p2colset 5 14 16 2}{...}
{p2col:{bf:ipola} {hline 2}}Polarization indices{p_end}
{p2colreset}{...}


{marker syntax}{...}
{title:Syntax}

{p 8 14 2}
{cmd:ipola} {varlist} [{cmd:,} {it:options}]

{p 4 4 2}
{it:varlist} is one or several variables of welfare, for example the expenditure per person. With {cmd:hgroup()}, give one
variable only.{p_end}

{synoptset 24 tabbed}{...}
{synopthdr}
{synoptline}
{syntab:The persons}
{synopt:{opth hs:ize(varname)}}size of the household; the index then counts persons{p_end}
{synopt:{opth hg:roup(varname)}}the variable of the groups; needed with {cmd:index(ip)}{p_end}

{syntab:The index}
{synopt:{opt index(der|fw|egr|ip)}}the index; default {cmd:index(der)}{p_end}
{synopt:{opt al:pha(#)}}the weight of the identification; default 0.5, or 1 with {cmd:index(egr)}{p_end}
{synopt:{opt band(#)}}with {cmd:der} and {cmd:ip}, the bandwidth, as a share of the mean; default: the rule{p_end}
{synopt:{opt ng(#)}}with {cmd:egr}, the number of groups; default 4{p_end}
{synopt:{opt b:eta(#)}}with {cmd:egr}, the weight of the error; default 1{p_end}
{synopt:{opt nitr(#)}}with {cmd:egr}, the largest number of iterations; default 16{p_end}
{synopt:{opt prcs(#)}}with {cmd:egr}, the precision that stops the iterations; default 0.000001{p_end}
{synopt:{opt gn:umber(#)}}with {cmd:egr} and {cmd:hgroup()}, the code of one group, to estimate this group only{p_end}

{syntab:The confidence interval}
{synopt:{opt level(#)}}the confidence level, in %; default 95{p_end}
{synopt:{opt conf(ts|lb|ub)}}two-sided, the default, lower bound only, upper bound only{p_end}

{syntab:The graph}
{synopt:{opt dgra(1|2|3)}}with {cmd:der} and {cmd:fw}, draw the estimates: points with their intervals, horizontal or vertical
bars{p_end}
{synopt:{opt inte:rval}}with the bars, the confidence intervals too{p_end}
{synopt:{opt sres(filename)}}keep the estimates in a Stata file, for {help indgraph}{p_end}
{synopt:{opt sgra(filename)}}save the graph{p_end}
{synopt:{opt egra(filename)}}export the graph as an image{p_end}
{synopt:{opt gcol(soft|vivid|gray #)}}the colours, and their intensity from 1 to 100; default {cmd:soft}{p_end}
{synopt:{opt keep:order}}the groups in the order of their codes; default: the largest first{p_end}
{synopt:{opt noval:ues}}without the numbers at the right of the intervals{p_end}

{syntab:The results}
{synopt:{opt dec(#)}}the number of decimals; default 6{p_end}
{synopt:{opt inisave(filename)}}save the dialog box; its button {it:Load} reads it again{p_end}
{synoptline}
{p 4 6 2}The sampling weight comes from {help svyset}.{p_end}


{marker description}{...}
{title:Description}

{pstd}
{cmd:ipola} gives four indices of polarization: the one of Duclos, Esteban and Ray, the one of Foster and Wolfson, the one of
Esteban, Gradín and Ray, and the index of social polarization of Permanyer. Polarization rests on two feelings:{p_end}

{phang2}
{bf:Identification.} A person feels close to those who have about the same income. The more they are, the stronger the
feeling.{p_end}

{phang2}
{bf:Alienation.} A person feels far from those who have another income. The larger the gap, the stronger the feeling.{p_end}

{pstd}
Polarization needs the two together: groups that are united inside, and far from each other. Inequality uses only the second one.
So a change can reduce inequality and increase polarization. Which index?{p_end}

{p2colset 8 46 48 2}{...}
{p2col:{bf:The question}}{bf:The index}{p_end}
{p2col:Is there a middle class?}{cmd:index(fw)}: two halves, around the median{p_end}
{p2col:Are there blocks in the distribution?}{cmd:index(der)}: the density finds them{p_end}
{p2col:How far are the poor, the middle and the rich?}{cmd:index(egr) ng(3)}: the number of groups is chosen{p_end}
{p2col:Do the groups of the society oppose each other?}{cmd:index(ip) hgroup()}: the groups are in the data{p_end}
{p2colreset}{...}

{pstd}
Section 8.1 of the {browse "https://aabbdd12.github.io/SDASP3N/manual/DASP_MANUAL_V310.pdf#page=133":DASP 3.10 manual} gives
the method and the examples. {help dipola} compares the index of two distributions.{p_end}


{marker options}{...}
{title:Options}

{dlgtab:The persons}

{phang}
{opth hsize(varname)} is the size of the household. The index then counts persons, not households.{p_end}

{phang}
{opth hgroup(varname)} is a numeric variable of groups, for example 1 for the rural households and 2 for the urban ones: one row
for each group, then the population. With {cmd:index(egr)}, the index of every group is estimated, then that of the population.
With {cmd:index(ip)}, it gives the groups of the society, and it is required. Give one welfare variable only.{p_end}

{dlgtab:The index}

{phang}
{opt index(der|fw|egr|ip)} is the index: {cmd:der}, the default, Duclos, Esteban and Ray (2004); {cmd:fw}, Foster and Wolfson;
{cmd:egr}, Esteban, Gradín and Ray; {cmd:ip}, Permanyer, the social polarization between the groups of {cmd:hgroup()}.{p_end}

{phang}
{opt alpha(#)} is the weight of the identification. With {cmd:der} and {cmd:ip}, 0.5 by default: the authors propose a value
between 0.25 and 1, and with {cmd:alpha(0)} the index is the Gini index. With {cmd:egr}, 1 by default: the authors propose a
value between 1 and 1.6.{p_end}

{phang}
{opt band(#)} is the bandwidth of the density, as a share of the mean income: {cmd:band(0.1)} is 10% of the mean. By default,
the rule that Duclos, Esteban and Ray (2004) propose for their index: the more observations, the smaller the bandwidth; for a
group, the number of observations of this group. A large bandwidth hides the blocks: change it only to check that a conclusion
does not depend on it.{p_end}

{phang}
{opt ng(#)} is the number of groups of {cmd:egr}: 4 by default. It changes the result: compare two years or two countries with
the same number.{p_end}

{phang}
{opt beta(#)} is the weight of the error of {cmd:egr}, the inequality inside the groups: 1 by default.{p_end}

{phang}
{opt nitr(#)} is the largest number of iterations of {cmd:egr} to find the best groups: 16 by default.{p_end}

{phang}
{opt prcs(#)} is the precision that stops these iterations: 0.000001 by default.{p_end}

{phang}
{opt gnumber(#)}: with {cmd:egr} and {cmd:hgroup()}, the code of one group, to estimate the index of this group only.{p_end}

{dlgtab:The confidence interval}

{phang}
{opt level(#)} is the confidence level, in %: 95 by default.{p_end}

{phang}
{opt conf(ts|lb|ub)} is the type of the confidence interval: {cmd:ts}, two-sided, the default; {cmd:lb}, a lower bound;
{cmd:ub}, an upper bound.{p_end}

{dlgtab:The graph}

{phang}
{opt dgra(1|2|3)} draws the estimates, with {cmd:der} and {cmd:fw}: {cmd:1}, a point and a line, the estimate and its
confidence interval; {cmd:2}, horizontal bars; {cmd:3}, vertical bars. With groups, the population is apart. By default, no
graph.{p_end}

{phang}
{opt interval}: with {cmd:dgra(2)} or {cmd:dgra(3)}, the confidence intervals are drawn on the bars too.{p_end}

{phang}
{opt sres(filename)} keeps the estimates in a Stata file. The command {help indgraph} compares several of these files in one
graph, for example two years.{p_end}

{phang}
{opt sgra(filename)} saves the graph in the Stata format (*.gph); {opt egra(filename)} exports it (*.png, *.pdf, *.eps...).{p_end}

{phang}
{opt gcol(soft|vivid|gray #)} gives the colours: {cmd:soft}, the default; {cmd:vivid}; or {cmd:gray}, for printing. A number
from 1 to 100 is their intensity: {cmd:gcol(soft 60)}.{p_end}

{phang}
{opt keeporder} draws the groups in the order of their codes. By default, the largest estimate comes first.{p_end}

{phang}
{opt novalues} draws the graph without the numbers at the right of the intervals.{p_end}

{phang}
With a graph, the options of {help twoway_options} are accepted, for example {cmd:title()} or {cmd:ytitle()}.{p_end}

{dlgtab:The results}

{phang}
{opt dec(#)} is the number of decimals: 6 by default.{p_end}

{phang}
{opt inisave(filename)} saves the information of the dialog box in this file. In another session, open the dialog box and use its
button {it:Load} to find the information again.{p_end}


{marker formulas}{...}
{title:Formulas of the indices}

{pstd}
The income of the household i is yᵢ, its weight wᵢ is the sampling weight times the size, μ is the mean income, f the density of
the incomes, I the Gini index, Q(p) the income at rank p and GL(p) the generalised Lorenz curve.{p_end}

{pstd}
{bf:Duclos, Esteban and Ray.} Let aᵢ be the mean gap between the income of the household i and all the incomes of the population:
its alienation. Its identification is f(yᵢ)ᵅ. The index is the mean of their product:{p_end}

              Σᵢ wᵢ f(yᵢ)ᵅ aᵢ
      D(α) = ─────────────────
               2 μ¹⁻ᵅ Σᵢ wᵢ

{pstd}
{bf:Foster and Wolfson.} Start from the mean, take away two times the incomes of the poorest half, then the absolute Gini index.
The gaps inside a half make it less united, so the Gini index comes with a minus sign:{p_end}

             2
      B = ──────── × [ μ − 2 GL(0.5) − μ I ]
           Q(0.5)

{pstd}
{bf:Esteban, Gradín and Ray.} The persons are put in {cmd:ng()} groups, the best ones for the index. With φₖ the share of the
group k in the population, μₖ its mean and Ī the Gini index between the groups:{p_end}

                  Σₖ Σₕ φₖ¹⁺ᵅ φₕ |μₖ − μₕ|
      EGR(α, β) = ─────────────────────────  −  β (I − Ī)
                             μ

{pstd}
{bf:Permanyer.} Each group of {cmd:hgroup()} adds a part inside the group and a part between the groups. Inside a group, the
distance between two persons is the gap between their incomes; between two groups, it is the {it:sum} of their incomes. So the
part between the groups is always large: use this index when the groups really oppose each other, and compare it only with the
same groups.{p_end}


{marker remarks}{...}
{title:Remarks}

{pstd}
The sampling design comes from {help svyset}: the weight, the strata and the primary sampling units. Without {cmd:svyset},
each observation has the same weight and the sample is a simple random sample.{p_end}

{pstd}
The standard errors are calculated by linearisation, with the sampling design. For the index of Foster and Wolfson, they take
into account that the median is estimated; for {cmd:der} and {cmd:ip}, that the density is estimated. The index of Esteban,
Gradín and Ray has no standard error.{p_end}

{pstd}
An observation with a missing value in a variable of the command is left out, with a message that gives the number of
observations left out.{p_end}


{marker results}{...}
{title:Stored results}

{pstd}
{cmd:ipola} stores in {cmd:e()} the estimates of its tables, in their order: {cmd:e(b)} and {cmd:e(se)}, the estimates and their standard errors, and {cmd:e(table)}, with the rows b, se, t, pvalue, ll, ul, df and crit, as the {cmd:r(table)} of Stata. The names come from the tables: the row, after the column as an equation when a table has several columns of estimates. After Example 1, the first one is {cmd:Rural}: {cmd:display _b[Rural]} gives the estimate, {cmd:display _se[Rural]} its standard error. Also {cmd:e(df_r)}, {cmd:e(level)}, {cmd:e(conf)}, {cmd:e(cmd)}, {cmd:e(cmdline)} and {cmd:e(title)}. The estimates of the user (a regression, for example) are put aside while {cmd:ipola} runs: they come back when it leaves no table of estimates.{p_end}


{marker examples}{...}
{title:Examples}

{p 4 4 2}Each example runs by a click on the blue links under it: in the Command window, or in the dialog box filled with the same options.{p_end}

{p 0 4}   {cmd:Example 1:}  Estimating the Duclos, Esteban and Ray index of polarization across the socio-professional groups. {p_end}

sysuse bkf98I, clear
ipola exppc, hsize(size) hgroup(gse) index(der) inisave(myexample)

{txt}      (Example 1: {stata "dasp_examples ex_ipola_01":Run in Command Window} || {stata "dasp_examples ex_ipola_db_01":Run in Dialog Box})



{p 0 4}  {cmd:Example 2:}  Estimating the Foster and Wolfson indices across the socio-professional groups.  {p_end}

sysuse bkf98I, clear
ipola exppc, hsize(size) hgroup(gse) index(fw) inisave(myexample)

{txt}      (Example 2: {stata "dasp_examples ex_ipola_02":Run in Command Window} || {stata "dasp_examples ex_ipola_db_02":Run in Dialog Box})


{p 0 4}  {cmd:With a graph:}  The results of the groups, in a graph. {p_end}

sysuse bkf94I, clear
ipola exppc, hsize(size) hgroup(zone) index(der) dgra(1)


{marker references}{...}
{title:References}

{phang}
Duclos, J.-Y., Esteban, J. and Ray, D. (2004).
{browse "https://ideas.repec.org/a/ecm/emetrp/v72y2004i6p1737-1772.html":Polarization: Concepts, Measurement, Estimation}.
{it:Econometrica}, 72(6), 1737-1772.{p_end}

{phang}
Esteban, J., Gradín, C. and Ray, D. (2007). "An Extension of a Measure of Polarization, with an Application to the Income
Distribution of Five OECD Countries". {it:Journal of Economic Inequality}, 5(1), 1-19.{p_end}

{phang}
Esteban, J. and Ray, D. (1994). "On the Measurement of Polarization". {it:Econometrica}, 62(4), 819-851.{p_end}

{phang}
Foster, J. and Wolfson, M. (2010). "Polarization and the Decline of the Middle Class: Canada and the U.S.".
{it:Journal of Economic Inequality}, 8(2), 247-273. First version: 1992.{p_end}

{phang}
Permanyer, I. (2012). "The Conceptualization and Measurement of Social Polarization". {it:Journal of Economic Inequality},
10(1), 45-74. First version: 2008.{p_end}


{marker authors}{...}
{title:Authors}

{pstd}
Abdelkrim Araar and Jean-Yves Duclos{p_end}

{pstd}
For a problem or a question, write to {browse "mailto:aabd@ecn.ulaval.ca":Abdelkrim Araar}.{p_end}
