{smcl}
{* 22dec2026}{...}
{hline}
{hi:DASP 3.10: Distributive Analysis Stata Package}{right:{bf:PEP}}
help for {hi:dipola}{right:Dialog box: {bf:{dialog dipola}}}
{hline}

{title:Title}

{p2colset 5 14 16 2}{...}
{p2col:{bf:dipola} {hline 2}}The difference between the polarization indices of two distributions{p_end}
{p2colreset}{...}


{marker syntax}{...}
{title:Syntax}

{p 8 14 2}
{cmd:dipola} {it:var1} {it:var2} [{cmd:,} {it:options}]

{p 4 4 2}
{it:var1} is the variable of welfare of the first distribution, {it:var2} that of the second one.{p_end}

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

{syntab:The index}
{synopt:{opt index(der|fw)}}Duclos, Esteban and Ray, the default, or Foster and Wolfson{p_end}
{synopt:{opt al:pha(#)}}with {cmd:der}, the weight of the identification; default 0.5{p_end}
{synopt:{opt band(#)}}with {cmd:der}, the bandwidth, as a share of the mean; default: the rule{p_end}

{syntab:The confidence interval and the test}
{synopt:{opt level(#)}}the confidence level, in %; default {cmd:level(95)}{p_end}
{synopt:{opt conf(ts|lb|ub)}}two-sided, the default, lower bound only, or upper bound only{p_end}
{synopt:{opt test(#)}}test the difference against this value{p_end}
{synopt:{opt h1(!=|>|<)}}what the test must show, H1: a difference, higher, or lower; the same choice as {cmd:conf()}{p_end}

{syntab:The results}
{synopt:{opt dec(#)}}the number of decimals; default 6{p_end}
{synopt:{opt inisave(filename)}}save the dialog box in a file{p_end}
{synoptline}
{p 4 6 2}The sampling weight of each distribution comes from {help svyset}.{p_end}


{marker description}{...}
{title:Description}

{pstd}
Is the middle class smaller than five years ago? {cmd:dipola} estimates the polarization index of each of two distributions,
their difference, and the standard error and the confidence interval of this difference. It has two indices of {help ipola}: the
one of Duclos, Esteban and Ray, {cmd:der}, and the one of Foster and Wolfson, {cmd:fw}.{p_end}

{pstd}
{bf:Two samples or one?} When the two distributions come from two surveys, the errors of the two estimates are independent,
and their variances add up. When they come from the same households (their incomes before and after a policy, or two groups of
one survey), the two estimates move together from one sample to the next, and {cmd:dipola} takes their covariance into account.
The user does not choose: {cmd:dipola} looks at where the data come from.{p_end}

{pstd}
Section 8.2 of the {browse "https://aabbdd12.github.io/SDASP3N/manual/DASP_MANUAL_V310.pdf#page=141":DASP 3.10 manual} gives the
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

{dlgtab:The index}

{phang}
{opt index(der|fw)} is the index: {cmd:der}, the default, Duclos, Esteban and Ray (2004); {cmd:fw}, Foster and Wolfson. See
{help ipola}.{p_end}

{phang}
{opt alpha(#)} is the weight of the identification of {cmd:der}: 0.5 by default. The authors propose a value between 0.25 and 1;
with {cmd:alpha(0)}, the index is the Gini index.{p_end}

{phang}
{opt band(#)} is the bandwidth of the density of {cmd:der}, as a share of the mean income: {cmd:band(0.1)} is 10% of the mean. By
default, the rule that Duclos, Esteban and Ray (2004) propose for their index.{p_end}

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

{dlgtab:The results}

{phang}
{opt dec(#)} is the number of decimals: 6 by default.{p_end}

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

{p 0 4}   {cmd:Example 1:}  Estimating the difference between DER indices (1998 vs 1994), and testing whether the difference is significant. {p_end}

sysuse bkf94I, clear
save file_1994, replace
sysuse bkf98I, clear
save file_1998, replace
dipola exppc exppc, file1(file_1994) hsize1(size) file2(file_1998) hsize2(size) test(0) inisave(myexample) index(der)

{txt}      (Example 1: {stata "dasp_examples ex_dipola_01":Run in Command Window} || {stata "dasp_examples ex_dipola_db_01":Run in Dialog Box})



{p 0 4}  {cmd:Example 2:}  Estimating the difference between the Foster and Wolfson indices of male- and female-headed households (1998), and testing whether the difference is significant. {p_end}

sysuse bkf98I, clear
dipola exppc exppc, hsize1(size) cond1(sex==1) hsize2(size) cond2(sex==2)  test(0) inisave(myexample) index(fw)

{txt}      (Example 2: {stata "dasp_examples ex_dipola_02":Run in Command Window} || {stata "dasp_examples ex_dipola_db_02":Run in Dialog Box})


{p 4 4 2} 1_ Duclos, Esteban and Ray (2004)  {browse "https://ideas.repec.org/a/ecm/emetrp/v72y2004i6p1737-1772.html":Polarization: Concepts, Measurement, Estimation}, Econometrica 72(6), 1737-1772 (2004){p_end}


{marker references}{...}
{title:References}

{phang}
Duclos, J.-Y., Esteban, J. and Ray, D. (2004).
{browse "https://ideas.repec.org/a/ecm/emetrp/v72y2004i6p1737-1772.html":Polarization: Concepts, Measurement, Estimation}.
{it:Econometrica}, 72(6), 1737-1772.{p_end}

{phang}
Foster, J. and Wolfson, M. (2010). "Polarization and the Decline of the Middle Class: Canada and the U.S.".
{it:Journal of Economic Inequality}, 8(2), 247-273. First version: 1992.{p_end}


{marker authors}{...}
{title:Stored results}

{pstd}
{cmd:dipola} stores in {cmd:e()} the estimates of its table: the index of the population. Each one is three times in {cmd:e(b)}: the estimate of the first distribution in the equation {cmd:d1}, that of the second one in {cmd:d2}, and the difference in {cmd:diff}, as in {cmd:d1:Rural}, {cmd:d2:Rural} and {cmd:diff:Rural}.{p_end}

{synoptset 20 tabbed}{...}
{p2col 5 20 24 2: Scalars}{p_end}
{synopt:{cmd:e(df_r)}}the degrees of freedom of the difference{p_end}
{synopt:{cmd:e(level)}}the confidence level{p_end}
{synopt:{cmd:e(alpha)}}the parameter alpha, with {cmd:index(der)}{p_end}

{p2col 5 20 24 2: Macros}{p_end}
{synopt:{cmd:e(cmd)}}{cmd:dipola}{p_end}
{synopt:{cmd:e(cmdline)}}the command as typed{p_end}
{synopt:{cmd:e(title)}}the estimate{p_end}
{synopt:{cmd:e(index)}}the option {cmd:index()}{p_end}
{synopt:{cmd:e(conf)}}the type of interval: {cmd:ts}, {cmd:lb} or {cmd:ub}{p_end}

{p2col 5 20 24 2: Matrices}{p_end}
{synopt:{cmd:e(b)}}the estimates, one column for each{p_end}
{synopt:{cmd:e(se)}}their standard errors{p_end}
{synopt:{cmd:e(table)}}one column for each estimate; the rows {cmd:b}, {cmd:se}, {cmd:t}, {cmd:pvalue}, {cmd:ll}, {cmd:ul}, {cmd:df} and {cmd:crit}, as {cmd:r(table)} after an estimation command of Stata; each distribution with its degrees of freedom{p_end}
{synopt:{cmd:e(d1)}, {cmd:e(d2)}}the first distribution and the second one: estimate, standard error, bounds and degrees of freedom{p_end}

{pstd}
After the first example, {cmd:display _b[diff:Population]} gives the change of the polarization index.{p_end}

{title:Authors}

{pstd}
Abdelkrim Araar and Jean-Yves Duclos{p_end}

{pstd}
For a problem or a question, write to {browse "mailto:aabd@ecn.ulaval.ca":Abdelkrim Araar}.{p_end}
