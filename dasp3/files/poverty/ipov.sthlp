{smcl}
{* 22dec2026}{...}
{hline}
{hi:DASP 3.10: Distributive Analysis Stata Package}{right:{bf:PEP}}
help for {hi:ipov}{right:Dialog box: {bf:{dialog ipov}}}
{hline}

{title:Title}

{p2colset 5 13 15 2}{...}
{p2col:{bf:ipov} {hline 2}}Poverty indices: FGT, EDE-FGT, Watts and Sen-Shorrocks-Thon{p_end}
{p2colreset}{...}


{marker syntax}{...}
{title:Syntax}

{p 8 13 2}
{cmd:ipov} {varlist} [{cmd:,} {it:options}]

{synoptset 28 tabbed}{...}
{synopthdr}
{synoptline}
{syntab:The persons}
{synopt:{opth hs:ize(varname)}}size of the household; the index then counts persons{p_end}
{synopt:{opth hg:roup(varlist)}}one or several variables of groups{p_end}

{syntab:The index}
{synopt:{opt ind:ex(fgt|ede|watts|sst)}}the family of the index; default {cmd:index(fgt)}{p_end}
{synopt:{opt al:pha(#)}}the parameter of FGT and EDE; default {cmd:alpha(0)}{p_end}
{synopt:{opt type(nor|not)}}FGT and EDE: normalised by the line, the default, or not{p_end}

{syntab:The poverty line}
{synopt:{opt pl:ine(#|varname)}}a fixed line: a value, or a variable{p_end}
{synopt:{opt opl(mean|median|quantile)}}or a relative line, for FGT and EDE{p_end}
{synopt:{opt prop(#)}}the share of the mean or of the quantile, in %; default {cmd:prop(50)}{p_end}
{synopt:{opt perc(#)}}with {cmd:opl(quantile)}, the percentile; default {cmd:perc(0.4)}{p_end}
{synopt:{opt rel(popul|group)}}the mean or the quantile of the population, the default, or of each group{p_end}

{syntab:The confidence interval}
{synopt:{opt level(#)}}the confidence level, in %; default {cmd:level(95)}{p_end}
{synopt:{opt conf(ts|lb|ub)}}two-sided, the default, lower bound only, or upper bound only{p_end}

{syntab:The graph}
{synopt:{opt dgra(1|2|3)}}points with their intervals, horizontal bars or vertical bars; default: no graph{p_end}
{synopt:{opt inte:rval}}with the bars, the confidence intervals too{p_end}
{synopt:{opt keep:order}}the groups in the order of their codes{p_end}
{synopt:{opt noval:ues}}without the numbers at the right of the intervals{p_end}
{synopt:{opt gcol(colours)}}the colours: soft, the default, vivid or gray, and their intensity{p_end}
{synopt:{opt sres(filename)}}keep the estimates in a Stata file, for {help indgraph}{p_end}
{synopt:{opt sgra(filename)}}save the graph (*.gph){p_end}
{synopt:{opt egra(filename)}}export the graph: fig.png, fig.pdf, fig.eps...{p_end}

{syntab:The results}
{synopt:{opt dec(#)}}the decimals; default 4{p_end}
{synopt:{opt dec1(#)}}the decimals of the estimates and of their intervals{p_end}
{synopt:{opt dec2(#)}}the decimals of the standard errors{p_end}
{synopt:{opt xfil(filename)}}save the table in an Excel file{p_end}
{synopt:{opt xshe(name)}}the sheet of the Excel file; default {cmd:xshe(Table 01)}{p_end}
{synopt:{opt modrep(replace|modify)}}write a new Excel file, the default, or add a sheet{p_end}
{synopt:{opt inisave(filename)}}save the dialog box in a file{p_end}
{synoptline}
{p 4 6 2}The sampling weight comes from {help svyset}.{p_end}


{marker description}{...}
{title:Description}

{pstd}
{cmd:ipov} compares a living standard, such as the expenditure per person, with a poverty line z, and estimates an index of
poverty with its standard error and its confidence interval: for each variable of {it:varlist}, or for each group of
{cmd:hgroup()}, with a last row for the population. Four families of indices are offered.{p_end}

{phang2}
{bf:FGT} (Foster, Greer and Thorbecke 1984): the mean of the relative gaps (z - y)/z of the poor, raised to the power alpha.
With alpha = 0, the share of the poor; with alpha = 1, the poverty gap; with alpha = 2, the squared poverty gap.{p_end}

{phang2}
{bf:EDE-FGT}: the gap that, if everyone had it, would give the same FGT index: FGT^(1/alpha), for alpha greater than 0.{p_end}

{phang2}
{bf:Watts} (1968): the mean of ln(z/y) over the poor, divided by the whole population.{p_end}

{phang2}
{bf:Sen-Shorrocks-Thon}: the poverty gap multiplied by 1 plus the Gini index of the relative gaps of the whole population.{p_end}

{pstd}
Section 3.1 of the {browse "https://aabbdd12.github.io/SDASP3N/manual/DASP_MANUAL_V310.pdf#page=20":DASP 3.10 manual} gives the
formulas and the examples.{p_end}


{marker options}{...}
{title:Options}

{dlgtab:The persons}

{phang}
{opth hsize(varname)} is the size of the household. With it, each household counts as many times as it has members: the index
is that of the persons, not of the households.{p_end}

{phang}
{opth hgroup(varlist)} gives one row for each group, and a last row for the population. Several variables give the groups of
each one in turn, for example {cmd:hgroup(gse sex zone)}. With {cmd:hgroup()}, {it:varlist} has one variable only.{p_end}

{dlgtab:The index}

{phang}
{opt index(fgt|ede|watts|sst)} is the family of the index: {cmd:fgt}, the default, {cmd:ede}, {cmd:watts} or {cmd:sst}.{p_end}

{phang}
{opt alpha(#)} is the parameter of the FGT and EDE indices, 0 or more; 0 by default. With {cmd:index(ede)}, it must be greater
than 0.{p_end}

{phang}
{opt type(nor|not)}: with {cmd:nor}, the default, the gap of a poor person is divided by the line. With {cmd:not}, it is not:
the FGT index with alpha = 1 is then the average shortfall, in the unit of the living standard.{p_end}

{dlgtab:The poverty line}

{phang}
{opt pline(#|varname)} is the poverty line: a value, or a variable when the line is not the same for everyone (one line for
each region, for example). With a variable, each gap is divided by the line of its own household, and the column P.Line shows
the mean line of each group. With {cmd:index(watts)} or {cmd:index(sst)}, the line is given by {cmd:pline()}.{p_end}

{phang}
{opt opl(mean|median|quantile)} gives a relative line instead, for the FGT and EDE indices: a share {cmd:prop()} of the mean,
of the median or of a quantile. This line is estimated from the sample, and its sampling error enters the standard error of
the index.{p_end}

{phang}
{opt prop(#)} is that share, in percent: 50 by default.{p_end}

{phang}
{opt perc(#)} is the percentile of {cmd:opl(quantile)}, between 0 and 1: 0.4 by default.{p_end}

{phang}
{opt rel(popul|group)}: with {cmd:opl()} and {cmd:hgroup()}, {cmd:popul}, the default, uses the line of the whole population
for every group; {cmd:group} uses for each group a share of its own mean or quantile.{p_end}

{dlgtab:The confidence interval}

{phang}
{opt level(#)} is the confidence level, in percent: 95 by default.{p_end}

{phang}
{opt conf(ts|lb|ub)} is the kind of interval: two-sided, the default, with a lower bound only, or with an upper bound
only.{p_end}

{dlgtab:The graph}

{phang}
{opt dgra(1|2|3)} draws the estimates: 1, a point and a line, the estimate and its confidence interval; 2, horizontal bars;
3, vertical bars. With groups, the population is drawn apart. By default, no graph.{p_end}

{phang}
{opt interval} draws the confidence intervals on the bars too, with {cmd:dgra(2)} or {cmd:dgra(3)}.{p_end}

{phang}
{opt keeporder} draws the groups in the order of their codes. By default, the largest estimate comes first.{p_end}

{phang}
{opt novalues} draws the intervals without the numbers at their right.{p_end}

{phang}
{opt gcol(colours)} sets the colours: {cmd:soft}, the default, {cmd:vivid}, or {cmd:gray} for printing. A number from 1 to
100 is their intensity, 100 the full colour: {cmd:gcol(soft 60)}, or {cmd:gcol(60)} for the vivid colours.{p_end}

{phang}
{opt sres(filename)} keeps the estimates in a Stata file. The command {help indgraph} compares several of these files in one
graph, for example two years.{p_end}

{phang}
{opt sgra(filename)} saves the graph in the format of Stata (*.gph).{p_end}

{phang}
{opt egra(filename)} exports the graph in the format of the extension of the file: fig.png, fig.pdf or fig.eps, for
example.{p_end}

{pstd}
With a graph, the options of {help twoway} are accepted, for example {cmd:title()} or {cmd:ytitle()}.{p_end}

{dlgtab:The results}

{phang}
{opt dec(#)} sets the number of decimals of the table: 4 by default. {opt dec1(#)} sets those of the estimates and of their
confidence intervals, {opt dec2(#)} those of the standard errors.{p_end}

{phang}
{opt xfil(filename)} saves the table in an Excel file (*.xlsx), in the sheet {opt xshe(name)}: {cmd:Table 01} by
default.{p_end}

{phang}
{opt modrep(replace|modify)}: {cmd:replace}, the default, writes a new Excel file; {cmd:modify} adds the sheet to an existing
file.{p_end}

{phang}
{opt inisave(filename)} saves the information of the dialog box in this file. In another session, open the dialog box and use
its button {it:Load} to find the information again.{p_end}


{marker remarks}{...}
{title:Remarks}

{pstd}
The sampling design comes from {help svyset}: the weight, the strata and the primary sampling units. Without {cmd:svyset},
each observation has the same weight and the sample is a simple random sample.{p_end}

{pstd}
An observation with a missing value in a variable of the command is left out, with a message that gives the number of
observations left out.{p_end}

{pstd}
The logarithm of zero does not exist: with {cmd:index(watts)}, a household with a living standard of zero or less is left out,
although it is very poor. A note under the table gives their number.{p_end}


{marker examples}{...}
{title:Examples}

{p 4 4 2}Each example runs by a click on the blue links under it: in the Command window, or in the dialog box filled with the same options.{p_end}

{p 0 4}   {cmd:Example 1:}  Estimating the FGT0 indices across the socio-professional groups. {p_end}

sysuse bkf98I, clear
ipov exppc, alpha(0) hsize(size) hgroup(gse) index(fgt) pline(pline) inisave(example1)

{txt}      (Example 1: {stata "dasp_examples ex_ipov_01":Run in Command Window} || {stata "dasp_examples ex_ipov_db_01":Run in Dialog Box})



{p 0 4}  {cmd:Example 2:}  Estimating the FGT1 indices across the socio-professional groups,  and where the poverty line is 50% of the average per capita expenditures of the population. {p_end}

sysuse bkf98I, clear
ipov exppc, alpha(1) hsize(size) hgroup(gse) index(fgt) dec(4) opl(mean) prop(50) inisave(example2)

{txt}      (Example 2: {stata "dasp_examples ex_ipov_02":Run in Command Window} || {stata "dasp_examples ex_ipov_db_02":Run in Dialog Box})


{p 0 4}  {cmd:Example 3:}  Estimating the FGT1 indices across the socio-professional groups,  and where the poverty line is 50% of the average per capita expenditures of the group. {p_end}

sysuse bkf98I, clear
ipov exppc, alpha(1) hsize(size) hgroup(gse) index(fgt) opl(mean) prop(50) rel(group) inisave(example3)

{txt}      (Example 3: {stata "dasp_examples ex_ipov_03":Run in Command Window} || {stata "dasp_examples ex_ipov_db_03":Run in Dialog Box})


{p 0 4}  {cmd:With a graph:}  The results of the groups, in a graph. {p_end}

sysuse bkf94I, clear
ipov exppc, hsize(size) hgroup(gse) alpha(0) pline(41099) dgra(1)


{marker results}{...}
{title:Stored results}

{pstd}
{cmd:ipov} stores in {cmd:e()} the estimates of its table, in the same order: the groups of each variable of groups, then the population, or the variables. Their names are the labels of the groups made names ({cmd:Rural}, {cmd:Urban}...), {cmd:Population} and the names of the variables; with several variables of groups, each one is an equation, as in {cmd:zone:Rural}.{p_end}

{synoptset 20 tabbed}{...}
{p2col 5 20 24 2: Scalars}{p_end}
{synopt:{cmd:e(N)}}the number of observations{p_end}
{synopt:{cmd:e(df_r)}}the degrees of freedom: the primary sampling units minus the strata{p_end}
{synopt:{cmd:e(level)}}the confidence level{p_end}
{synopt:{cmd:e(alpha)}}the parameter alpha, with {cmd:index(fgt)} or {cmd:index(ede)}{p_end}

{p2col 5 20 24 2: Macros}{p_end}
{synopt:{cmd:e(cmd)}}{cmd:ipov}{p_end}
{synopt:{cmd:e(cmdline)}}the command as typed{p_end}
{synopt:{cmd:e(title)}}the estimate, for example {cmd:FGT index}{p_end}
{synopt:{cmd:e(index)}}the option {cmd:index()}{p_end}
{synopt:{cmd:e(conf)}}the type of interval: {cmd:ts}, {cmd:lb} or {cmd:ub}{p_end}

{p2col 5 20 24 2: Matrices}{p_end}
{synopt:{cmd:e(b)}}the estimates, one column for each{p_end}
{synopt:{cmd:e(se)}}their standard errors{p_end}
{synopt:{cmd:e(table)}}one column for each estimate; the rows {cmd:b}, {cmd:se}, {cmd:t}, {cmd:pvalue}, {cmd:ll}, {cmd:ul}, {cmd:df} and {cmd:crit}, as {cmd:r(table)} after an estimation command of Stata; {cmd:ll} and {cmd:ul} are the bounds of the table{p_end}
{synopt:{cmd:e(pline)}}the poverty line of each estimate{p_end}
{synopt:{cmd:e(est)}, {cmd:e(std)}}the estimates and their standard errors in one column{p_end}

{pstd}
After {cmd:ipov exppc, pline(41099) hsize(size) hgroup(zone)}, {cmd:display _b[Rural]} gives the headcount of the rural area, and {cmd:matrix list e(table)} the table with its bounds. The standard error of a difference between two groups needs their covariance: {help dipov} gives it.{p_end}

{marker references}{...}
{title:References}

{phang}
Foster, J., Greer, J. and Thorbecke, E. (1984). "A Class of Decomposable Poverty Measures". {it:Econometrica}, 52(3),
761-776.{p_end}

{phang}
Shorrocks, A. (1995). "Revisiting the Sen Poverty Index". {it:Econometrica}, 63(5), 1225-1230.{p_end}

{phang}
Thon, D. (1979). "On Measuring Poverty". {it:Review of Income and Wealth}, 25(4), 429-439.{p_end}

{phang}
Watts, H. (1968). "An Economic Definition of Poverty". In D. P. Moynihan (ed.), {it:On Understanding Poverty}. New York:
Basic Books.{p_end}


{marker authors}{...}
{title:Authors}

{pstd}
Abdelkrim Araar and Jean-Yves Duclos{p_end}

{pstd}
For a problem or a question, write to {browse "mailto:aabd@ecn.ulaval.ca":Abdelkrim Araar}.{p_end}
