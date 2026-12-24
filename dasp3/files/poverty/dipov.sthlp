{smcl}
{* 22dec2026}{...}
{hline}
{hi:DASP 3.10: Distributive Analysis Stata Package}{right:{bf:PEP}}
help for {hi:dipov}{right:Dialog box: {bf:{dialog dipov}}}
{hline}

{title:Title}

{p2colset 5 14 16 2}{...}
{p2col:{bf:dipov} {hline 2}}The difference between the poverty indices of two distributions{p_end}
{p2colreset}{...}


{marker syntax}{...}
{title:Syntax}

{p 8 14 2}
{cmd:dipov} {it:var1} {it:var2} [{cmd:,} {it:options}]

{p 4 4 2}
{it:var1} is the living standard of the first distribution, {it:var2} that of the second one.{p_end}

{synoptset 30 tabbed}{...}
{synopthdr}
{synoptline}
{syntab:The two distributions}
{synopt:{opt file1(name)}}the first distribution: a Stata file or an open frame; default: the data in memory{p_end}
{synopt:{opt file2(name)}}the second distribution, in the same way{p_end}
{synopt:{opt hs:ize1(varname)}}the size of the household, in the first distribution{p_end}
{synopt:{opt hs:ize2(varname)}}the size of the household, in the second distribution{p_end}
{synopt:{opt cond1(exp)}}only the households of the first distribution for which the condition is true{p_end}
{synopt:{opt cond2(exp)}}the same for the second distribution{p_end}
{synopt:{opt hg:roup(varlist)}}one or several variables of groups, common to the two distributions{p_end}

{syntab:The index}
{synopt:{opt index(fgt|ede|watts|sst)}}the family of the index; default {cmd:index(fgt)}{p_end}
{synopt:{opt al:pha(#)}}the parameter of FGT and EDE; default {cmd:alpha(0)}{p_end}
{synopt:{opt type(nor|not)}}FGT and EDE: normalised by the line, the default, or not{p_end}

{syntab:The poverty lines}
{synopt:{opt pline1(#|varname)}}the line of the first distribution: a value, or a variable{p_end}
{synopt:{opt pline2(#|varname)}}the line of the second distribution{p_end}
{synopt:{opt opl1(mean|median|quantile)}}or a relative line, for the first distribution{p_end}
{synopt:{opt opl2(mean|median|quantile)}}or a relative line, for the second distribution{p_end}
{synopt:{opt prop1(#)}, {opt prop2(#)}}the share of the mean or of the quantile, in %; default 50{p_end}
{synopt:{opt perc1(#)}, {opt perc2(#)}}the percentile of {cmd:opl(quantile)}; default 0.4{p_end}

{syntab:The confidence interval and the test}
{synopt:{opt level(#)}}the confidence level, in %; default {cmd:level(95)}{p_end}
{synopt:{opt conf(ts|lb|ub)}}two-sided, the default, lower bound only, or upper bound only{p_end}
{synopt:{opt test(#)}}test the difference against this value{p_end}
{synopt:{opt h1(!=|>|<)}}what the test must show, H1: a difference, higher, or lower; the same choice as {cmd:conf()}{p_end}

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
{p 4 6 2}The sampling weight of each distribution comes from {help svyset}.{p_end}


{marker description}{...}
{title:Description}

{pstd}
Has poverty fallen since the last survey? Is it higher in one region than in another? What would it be with a transfer? Each
question compares two distributions. {cmd:dipov} estimates the poverty index of each one, their difference, and the standard
error and the confidence interval of this difference. The indices are those of {help ipov}: FGT, EDE-FGT, Watts and
Sen-Shorrocks-Thon.{p_end}

{pstd}
{bf:Two samples or one?} When the two distributions come from two surveys, the errors of the two estimates are independent,
and their variances add up. When they come from the same households (their incomes before and after a policy, or two groups of
one survey), the two estimates move together from one sample to the next, and {cmd:dipov} takes their covariance into account.
The user does not choose: {cmd:dipov} looks at where the data come from.{p_end}

{pstd}
Section 3.2 of the {browse "https://aabbdd12.github.io/SDASP3N/manual/DASP_MANUAL_V310.pdf#page=29":DASP 3.10 manual} gives the
method and the examples.{p_end}


{marker options}{...}
{title:Options}

{dlgtab:The two distributions}

{phang}
{opt file1(name)} gives the data of the first distribution: a Stata file, or the name of an open frame.
By default, the data in memory, as they are, with the changes that are not saved.{p_end}

{phang}
{opt file2(name)} gives the data of the second distribution, in the same way.{p_end}

{phang}
{opt hsize1(varname)} and {opt hsize2(varname)} are the sizes of the households in each distribution: the indices are then
those of the persons.{p_end}

{phang}
{opt cond1(exp)} and {opt cond2(exp)} keep only the households for which the condition is true, for example {cmd:cond1(sex==1)}
and {cmd:cond2(sex==2)}: the two groups of one survey. See {help operator}.{p_end}

{phang}
{opt hgroup(varlist)} gives one row for each group, and a last row for the population. The variables must be in the data of the
two distributions, with the same codes. Several variables give the groups of each one in turn: {cmd:hgroup(sex zone)}.{p_end}

{dlgtab:The index}

{phang}
{opt index(fgt|ede|watts|sst)} is the family of the index: {cmd:fgt}, the default, {cmd:ede}, {cmd:watts} or {cmd:sst}.{p_end}

{phang}
{opt alpha(#)} is the parameter of the FGT and EDE indices, 0 or more; 0 by default. With {cmd:index(ede)}, it must be greater
than 0.{p_end}

{phang}
{opt type(nor|not)}: with {cmd:nor}, the default, the gap of a poor person is divided by the line; with {cmd:not}, it is
not.{p_end}

{dlgtab:The poverty lines}

{phang}
{opt pline1(#|varname)} and {opt pline2(#|varname)} are the poverty lines of the two distributions: a value, or a variable
when the line is not the same for everyone.{p_end}

{phang}
{opt opl1(mean|median|quantile)} and {opt opl2(mean|median|quantile)} give relative lines instead, for the FGT and EDE indices:
a share of the mean, of the median or of a quantile of the distribution. The sampling error of an estimated line enters the
standard error.{p_end}

{phang}
{opt prop1(#)} and {opt prop2(#)} are these shares, in percent: 50 by default.{p_end}

{phang}
{opt perc1(#)} and {opt perc2(#)} are the percentiles of {cmd:opl(quantile)}, between 0 and 1: 0.4 by default.{p_end}

{dlgtab:The confidence interval and the test}

{phang}
{opt level(#)} is the confidence level, in percent: 95 by default.{p_end}

{phang}
{opt conf(ts|lb|ub)} is the kind of interval: two-sided, the default, with a lower bound only, or with an upper bound
only.{p_end}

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

{dlgtab:The graph}

{phang}
{opt dgra(1|2|3)} draws the differences: 1, a point and a line, the difference and its confidence interval; 2, horizontal
bars; 3, vertical bars. With groups, the population is drawn apart. By default, no graph.{p_end}

{phang}
{opt interval} draws the confidence intervals on the bars too, with {cmd:dgra(2)} or {cmd:dgra(3)}.{p_end}

{phang}
{opt keeporder} draws the groups in the order of their codes. By default, the largest difference comes first.{p_end}

{phang}
{opt novalues} draws the intervals without the numbers at their right.{p_end}

{phang}
{opt gcol(colours)} sets the colours: {cmd:soft}, the default, {cmd:vivid}, or {cmd:gray} for printing, and their intensity
from 1 to 100: {cmd:gcol(soft 60)}.{p_end}

{phang}
{opt sres(filename)} keeps the estimates in a Stata file, for {help indgraph}.{p_end}

{phang}
{opt sgra(filename)} saves the graph in the format of Stata (*.gph); {opt egra(filename)} exports it in the format of the
extension of the file: fig.png, fig.pdf or fig.eps.{p_end}

{pstd}
With a graph, the options of {help twoway} are accepted, for example {cmd:title()}.{p_end}

{dlgtab:The results}

{phang}
{opt dec(#)} sets the number of decimals of the table: 4 by default. {opt dec1(#)} sets those of the estimates and of their
confidence intervals, {opt dec2(#)} those of the standard errors.{p_end}

{phang}
{opt xfil(filename)} saves the table in an Excel file (*.xlsx), in the sheet {opt xshe(name)}: {cmd:Table 01} by default.
{opt modrep(modify)} adds the sheet to an existing file; {cmd:modrep(replace)}, the default, writes a new file.{p_end}

{phang}
{opt inisave(filename)} saves the information of the dialog box in this file; its button {it:Load} reads it again.{p_end}


{marker remarks}{...}
{title:Remarks}

{pstd}
The sampling design of each distribution comes from {help svyset}, in its own data. Without {cmd:svyset}, each observation has
the same weight and the sample is a simple random sample. When only one of the two distributions has a sampling design, a
warning is given: type {cmd:svyset} in each file before the comparison.{p_end}

{pstd}
An observation with a missing value in a variable of the command is left out, with a message that gives the number of
observations left out.{p_end}


{marker examples}{...}
{title:Examples}

{p 4 4 2}Each example runs by a click on the blue links under it: in the Command window, or in the dialog box filled with the same options.{p_end}

{p 0 4}   {cmd:Example 1:}  Estimating the  difference in FGT0 indices between male- (sex=1) and female-headed households (sex=2). {p_end}

sysuse bkf98I, clear
dipov exppc exppc, hsize1(size) cond1(sex==1) hsize2(size) cond2(sex==2) pline1(60000) pline2(60000) alpha(0) inisave(myexample) index(fgt)

{txt}      (Example 1: {stata "dasp_examples ex_dipov_01":Run in Command Window} || {stata "dasp_examples ex_dipov_db_01":Run in Dialog Box})



{p 0 4}  {cmd:Example 2:}  Estimating the difference in FGT0 indices between 1994 and 1998, with a poverty line of 60,000 in 1994 and the variable pline in 1998. {p_end}

sysuse bkf98I.dta, clear
dipov exppc exppc, file1(https://aabbdd12.github.io/SDASP3N/dasp3/examples/data/bkf94I.dta) hsize1(size) hsize2(size) pline1(60000) pline2(pline) alpha(0) inisave(myexample) index(fgt)
{txt}      (Example 2: {stata "dasp_examples ex_dipov_02":Run in Command Window} || {stata "dasp_examples ex_dipov_db_02":Run in Dialog Box})


{p 0 4}  {cmd:With a graph:}  The results of the groups, in a graph. {p_end}

dipov exppc exppcz, file1(data94) file2(data98) hsize1(size) hsize2(size) pline1(41099) pline2(41099) hgroup(gse) dgra(2)


{marker results}{...}
{title:Stored results}

{pstd}
{cmd:dipov} stores in {cmd:e()} the estimates of its table: the groups of each variable of groups, then the population, or the population only. Each one is three times in {cmd:e(b)}: the estimate of the first distribution in the equation {cmd:d1}, that of the second one in {cmd:d2}, and the difference in {cmd:diff}, as in {cmd:d1:Rural}, {cmd:d2:Rural} and {cmd:diff:Rural}.{p_end}

{synoptset 20 tabbed}{...}
{p2col 5 20 24 2: Scalars}{p_end}
{synopt:{cmd:e(df_r)}}the degrees of freedom of the difference{p_end}
{synopt:{cmd:e(level)}}the confidence level{p_end}
{synopt:{cmd:e(alpha)}}the parameter alpha, with {cmd:index(fgt)} or {cmd:index(ede)}{p_end}

{p2col 5 20 24 2: Macros}{p_end}
{synopt:{cmd:e(cmd)}}{cmd:dipov}{p_end}
{synopt:{cmd:e(cmdline)}}the command as typed{p_end}
{synopt:{cmd:e(title)}}the estimate{p_end}
{synopt:{cmd:e(index)}}the option {cmd:index()}{p_end}
{synopt:{cmd:e(conf)}}the type of interval: {cmd:ts}, {cmd:lb} or {cmd:ub}{p_end}

{p2col 5 20 24 2: Matrices}{p_end}
{synopt:{cmd:e(b)}}the estimates, one column for each{p_end}
{synopt:{cmd:e(se)}}their standard errors{p_end}
{synopt:{cmd:e(table)}}one column for each estimate; the rows {cmd:b}, {cmd:se}, {cmd:t}, {cmd:pvalue}, {cmd:ll}, {cmd:ul}, {cmd:df} and {cmd:crit}, as {cmd:r(table)} after an estimation command of Stata; each distribution with its degrees of freedom{p_end}

{pstd}
After the first example, {cmd:display _b[diff:Population]} gives the change of the poverty headcount, and {cmd:matrix list e(table)} the table with its bounds.{p_end}

{marker references}{...}
{title:References}

{phang}
Duclos, J.-Y. and Araar, A. (2006). {it:Poverty and Equity: Measurement, Policy and Estimation with DAD}. New York: Springer;
Ottawa: International Development Research Centre.{p_end}

{phang}
Foster, J., Greer, J. and Thorbecke, E. (1984). "A Class of Decomposable Poverty Measures". {it:Econometrica}, 52(3),
761-776.{p_end}


{marker authors}{...}
{title:Authors}

{pstd}
Abdelkrim Araar and Jean-Yves Duclos{p_end}

{pstd}
For a problem or a question, write to {browse "mailto:aabd@ecn.ulaval.ca":Abdelkrim Araar}.{p_end}
