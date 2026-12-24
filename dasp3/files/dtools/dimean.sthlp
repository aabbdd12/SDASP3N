{smcl}
{* 22dec2026}{...}
{hline}
{hi:DASP 3.10: Distributive Analysis Stata Package}{right:{bf:PEP}}
help for {hi:dimean}{right:Dialog box: {bf:{dialog dimean}}}
{hline}

{title:Title}

{p2colset 5 12 14 2}{...}
{p2col:{bf:dimean} {hline 2}}The difference between two means{p_end}
{p2colreset}{...}


{marker syntax}{...}
{title:Syntax}

{p 8 12 2}
{cmd:dimean} {it:var1} {it:var2} [{cmd:,} {it:options}]

{p 4 4 2}
{it:var1} is the variable of the first distribution, {it:var2} the one of the second distribution.{p_end}

{synoptset 26 tabbed}{...}
{synopthdr}
{synoptline}
{syntab:The two distributions}
{synopt:{opt file1(name)} {opt file2(name)}}the data of each distribution: a file, or an open frame; default: the data in memory{p_end}
{synopt:{opt hsize1(varname)} {opt hsize2(varname)}}size of the household; the results then count persons{p_end}
{synopt:{opt cond1(condition)} {opt cond2(condition)}}keep a part of the population, for example {cmd:cond1(zone==2)}{p_end}

{syntab:The comparison}
{synopt:{opth hg:roup(varlist)}}one difference for each group{p_end}
{synopt:{opt test(#)}}test the difference against this value{p_end}
{synopt:{opt h1(!=|>|<)}}what the test must show, H1: a difference, higher, or lower; the same choice as {cmd:conf()}{p_end}
{synopt:{opt level(#)}}the level of confidence; default 95{p_end}
{synopt:{opt conf(ts|lb|ub)}}a two-sided interval, or one bound; default {cmd:ts}{p_end}
{synopt:{opt dec(#)}}the number of decimals; default: automatic{p_end}
{synopt:{opt dste(0|1)}}the standard errors, the default, or not{p_end}

{syntab:The graph}
{synopt:{opt dgra(1|2|3)}}points with their intervals, horizontal bars or vertical bars; default: no graph{p_end}
{synopt:{opt inte:rval}}with the bars, the confidence intervals too{p_end}
{synopt:{opt keep:order}}the groups in the order of their codes{p_end}
{synopt:{opt noval:ues}}without the numbers at the right of the intervals{p_end}
{synopt:{opt gcol(colours)}}the colours: soft, the default, vivid or gray, and their intensity{p_end}
{synopt:{opt sres(filename)}}keep the estimates in a Stata file, for {help indgraph}{p_end}
{synopt:{opt sgra(filename)}}save the graph (*.gph){p_end}
{synopt:{opt egra(filename)}}export the graph: fig.png, fig.pdf, fig.eps...{p_end}
{synoptline}
{p 4 6 2}The sampling weight comes from {help svyset}.{p_end}


{marker description}{...}
{title:Description}

{pstd}
Has the mean expenditure changed between two surveys? {cmd:dimean} estimates the two means, their difference, and its standard
error, with the confidence interval and the test that the difference is 0, or another value.{p_end}

{pstd}
Section 13.2 of the {browse "https://aabbdd12.github.io/SDASP3N/manual/DASP_MANUAL_V310.pdf#page=288":DASP 3.10 manual} gives the method and the examples.{p_end}

{marker options}{...}
{title:Options}

{dlgtab:The two distributions}

{phang}
{opt file1(name)} and {opt file2(name)} give the data of each distribution: a stored file, or the name of an open frame (Stata 16
or higher). By default, the data in memory, with the changes that are not saved. Section 1.6 of the manual explains how to give
the two distributions: two files, two frames, or two parts of the same file.{p_end}

{phang}
{opt hsize1(varname)} and {opt hsize2(varname)} are the sizes of the households. The results then count persons, not
households.{p_end}

{phang}
{opt cond1(condition)} and {opt cond2(condition)} keep a part of the population of each distribution, for example
{cmd:cond1(zone==2)}.{p_end}

{dlgtab:The comparison}

{phang}
{opth hgroup(varlist)} gives one difference for each group. The variable must have the same name and the same codes in
the two distributions.{p_end}

{phang}
{opt test(#)} tests the difference, for example {cmd:test(0)}. The difference is distribution 2 minus distribution 1. {bf:H1} is what you
want to show, and {opt conf()} or {opt h1()} chooses it:{p_end}

{col 9}{bf:You want to show (H1)}{col 43}{bf:You write}{col 66}{bf:Test}{col 81}{bf:Interval}
{col 9}{hline 84}
{col 9}the difference is not #{col 43}nothing, or conf(ts){col 66}Two-tailed{col 81}two-sided
{col 9}the difference is greater than #{col 43}conf(lb), or h1(>){col 66}Right-tailed{col 81}lower bound
{col 9}the difference is lower than #{col 43}conf(ub), or h1(<){col 66}Left-tailed{col 81}upper bound
{col 9}{hline 84}

{pmore}
Three tests are shown under the table. Yours is in blue, with its conclusion below: {bf:Reject H0}, and we keep H1, or {bf:Do not reject H0},
there is not enough evidence to keep H1. The help of {help datest##test:datest} explains it.{p_end}

{phang}
{opt h1(!=|>|<)} is the same choice as {opt conf()}, written with H1.{p_end}

{phang}
{opt level(#)} is the level of confidence, 95 by default, and {opt conf(ts|lb|ub)} the interval: two-sided, the default,
or one bound only.{p_end}

{phang}
{opt dec(#)} is the number of decimals. By default, it follows the size of the estimates.{p_end}

{phang}
{opt dste(0)}: without the standard errors.{p_end}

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
{opt sgra(filename)} saves the graph in the format of Stata (*.gph); {opt egra(filename)} exports it in the format of the
extension of the file: fig.png, fig.pdf or fig.eps, for example. The options of {help twoway_options} are accepted, for example
{cmd:title()}.{p_end}


{marker formula}{...}
{title:How it is calculated}

{pstd}
The variance of the difference is{p_end}

      Var(μ̂₂ − μ̂₁) = Var(μ̂₁) + Var(μ̂₂) − 2 Cov(μ̂₁, μ̂₂)

{pstd}
The covariance is 0 when the two distributions come from two different samples.{p_end}

{marker remarks}{...}
{title:Remarks}

{pstd}
Each distribution takes its sampling design from {help svyset}, in its own file: the weight, the strata and the primary
sampling units. Without {cmd:svyset}, each observation has the same weight. When the two distributions come from the same
file, the covariance of the two estimates enters the standard error of the difference.{p_end}

{pstd}
An observation with a missing value in a variable, a size or the variable of the groups is left out, with a message that gives the number of observations
left out.{p_end}


{marker results}{...}
{title:Stored results}

{pstd}
{cmd:dimean} stores in {cmd:e()} the estimates of its table: the groups of the variable of groups, then the population, or the population only. Each one is three times in {cmd:e(b)}: the estimate of
the first distribution in the equation {cmd:d1}, that of the second one in {cmd:d2}, and the difference in {cmd:diff}, as in {cmd:d1:Rural}, {cmd:d2:Rural} and {cmd:diff:Rural}.{p_end}

{synoptset 20 tabbed}{...}
{p2col 5 20 24 2: Scalars}{p_end}
{synopt:{cmd:e(df_r)}}the degrees of freedom of the difference{p_end}
{synopt:{cmd:e(level)}}the confidence level{p_end}
{synopt:{cmd:e(df)}}the degrees of freedom of the difference{p_end}

{p2col 5 20 24 2: Macros}{p_end}
{synopt:{cmd:e(cmd)}}{cmd:dimean}{p_end}
{synopt:{cmd:e(cmdline)}}the command as typed{p_end}
{synopt:{cmd:e(title)}}the estimate{p_end}
{synopt:{cmd:e(conf)}}the type of interval: {cmd:ts}, {cmd:lb} or {cmd:ub}{p_end}

{p2col 5 20 24 2: Matrices}{p_end}
{synopt:{cmd:e(b)}}the estimates, one column for each{p_end}
{synopt:{cmd:e(se)}}their standard errors{p_end}
{synopt:{cmd:e(table)}}one column for each estimate; the rows {cmd:b}, {cmd:se}, {cmd:t}, {cmd:pvalue}, {cmd:ll}, {cmd:ul}, {cmd:df} and {cmd:crit}, as {cmd:r(table)} after an estimation command of
Stata; each distribution with its degrees of freedom{p_end}
{synopt:{cmd:e(d1)}, {cmd:e(d2)}, {cmd:e(di)}}the first distribution, the second one and the difference: one row for each estimate; the columns est, std, lb and ub{p_end}

{pstd}
After {cmd:dimean exppc exppcz, file1(data94) hsize1(size) file2(data98) hsize2(size)}, {cmd:display _b[diff:Population]} gives the difference of the means.{p_end}

{marker examples}{...}
{title:Examples}

{p 4 4 2}Each example runs by a click on the blue links under it: in the Command window, or in the dialog box filled with the same options.{p_end}

{p 0 4}{cmd:Example 1:}  The difference between the mean expenditures of 1994 and 1998, and its test.{p_end}

sysuse bkf98I, clear
save data98, replace
sysuse bkf94I, clear
save data94, replace
dimean exppc exppcz, file1(data94) hsize1(size) file2(data98) hsize2(size) test(0)

{txt}      (Example 1: {stata "dasp_examples ex_dimean_01":Run in Command Window} || {stata "dasp_examples ex_dimean_db_01":Run in Dialog Box})


{p 0 4}{cmd:Example 2:}  The same, by area.{p_end}

sysuse bkf98I, clear
save data98, replace
sysuse bkf94I, clear
save data94, replace
dimean exppc exppcz, file1(data94) hsize1(size) file2(data98) hsize2(size) hgroup(zone)

{txt}      (Example 2: {stata "dasp_examples ex_dimean_02":Run in Command Window} || {stata "dasp_examples ex_dimean_db_02":Run in Dialog Box})


{p 0 4}{cmd:Example 3:}  The towns and the villages of one file.{p_end}

sysuse bkf98I, clear
save data98, replace
sysuse bkf94I, clear
save data94, replace
dimean exppc exppc, hsize1(size) hsize2(size) cond1(zone==1) cond2(zone==2)

{txt}      (Example 3: {stata "dasp_examples ex_dimean_03":Run in Command Window} || {stata "dasp_examples ex_dimean_db_03":Run in Dialog Box})


{marker authors}{...}
{title:Authors}

{pstd}
Abdelkrim Araar and Jean-Yves Duclos{p_end}

{pstd}
For a problem or a question, write to {browse "mailto:aabd@ecn.ulaval.ca":Abdelkrim Araar}.{p_end}
