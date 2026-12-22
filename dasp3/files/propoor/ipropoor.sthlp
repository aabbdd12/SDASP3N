{smcl}
{* 22dec2026}{...}
{hline}
{hi:DASP 3.10: Distributive Analysis Stata Package}{right:{bf:PEP}}
help for {hi:ipropoor}{right:Dialog box: {bf:{dialog ipropoor}}}
{hline}

{title:Title}

{p2colset 5 14 16 2}{...}
{p2col:{bf:ipropoor} {hline 2}}Indices of pro-poor growth{p_end}
{p2colreset}{...}


{marker syntax}{...}
{title:Syntax}

{p 8 14 2}
{cmd:ipropoor} {it:var1} {it:var2}{cmd:,} {opt pline(#)} [{it:options}]

{p 4 4 2}
{it:var1} is the variable of welfare of the first distribution (the first year), {it:var2} the one of the second distribution.{p_end}

{synoptset 26 tabbed}{...}
{synopthdr}
{synoptline}
{syntab:The two distributions}
{synopt:{opt file1(name)} {opt file2(name)}}the data of each distribution: a file, or an open frame; default: the data in memory{p_end}
{synopt:{opt hsize1(varname)} {opt hsize2(varname)}}size of the household; the results then count persons{p_end}
{synopt:{opt cond1(condition)} {opt cond2(condition)}}keep a part of the population, for example {cmd:cond1(zone==2)}{p_end}

{syntab:The indices}
{p2coldent:* {opt pline(#)}}the poverty line{p_end}
{synopt:{opt al:pha(#)}}the parameter of the FGT index, for the indices of Kakwani and Pernia and the PEGR; default 0{p_end}

{syntab:The results}
{synopt:{opt level(#)}}the level of confidence; default 95{p_end}
{synopt:{opt conf(ts|lb|ub)}}a two-sided interval, or one bound; default {cmd:ts}{p_end}
{synopt:{opt dec(#)}}the number of decimals; default 6{p_end}
{synoptline}
{p 4 6 2}* This option is required.{p_end}
{p 4 6 2}The sampling weight comes from {help svyset}.{p_end}


{marker description}{...}
{title:Description}

{pstd}
An index of pro-poor growth gives one number for one poverty line. {cmd:ipropoor} estimates three of them at once, with their
standard errors: the growth rate of the poor of Ravallion and Chen, the index of Kakwani and Pernia, and the poverty equivalent
growth rate (PEGR) of Kakwani, Khandker and Son. Each one compares the gain of the poor with the growth rate of the mean.{p_end}

{pstd}
Section 14.1 of the {browse "https://aabbdd12.github.io/SDASP3N/manual/DASP_MANUAL_V310.pdf#page=329":DASP 3.10 manual} gives the method and the examples.{p_end}

{marker options}{...}
{title:Options}

{dlgtab:The two distributions}

{phang}
{opt file1(name)} and {opt file2(name)} give the data of each distribution, for example two years: a stored file, or the
name of an open frame (Stata 16 or higher). By default, the data in memory, with the changes that are not saved.{p_end}

{phang}
{opt hsize1(varname)} and {opt hsize2(varname)} are the sizes of the households. The results then count persons, not
households.{p_end}

{phang}
{opt cond1(condition)} and {opt cond2(condition)} keep a part of the population of each distribution, for example
{cmd:cond1(zone==2)}.{p_end}

{dlgtab:The indices}

{phang}
{opt pline(#)} is the poverty line. It is required.{p_end}

{phang}
{opt alpha(#)} is the parameter of the FGT index, for the index of Kakwani and Pernia and the PEGR: 0 by default.{p_end}

{dlgtab:The results}

{phang}
{opt level(#)} is the level of confidence, 95 by default, and {opt conf(ts|lb|ub)} the interval: two-sided, the default,
or one bound only.{p_end}

{phang}
{opt dec(#)} is the number of decimals: 6 by default.{p_end}


{marker remarks}{...}
{title:Remarks}

{pstd}
Each distribution takes its sampling design from {help svyset}, in its own file: the weight, the strata and the primary
sampling units. Without {cmd:svyset}, each observation has the same weight. When the two distributions come from the same
file, the covariance of the two estimates enters the standard errors.{p_end}

{pstd}
An observation with a missing value in a variable or a size is left out, with a message that gives the number of observations
left out.{p_end}


{marker results}{...}
{title:Stored results}

{pstd}
{cmd:ipropoor} stores in {cmd:e()} the estimates of its tables, in their order: {cmd:e(b)} and {cmd:e(se)}, the estimates and their standard errors, and {cmd:e(table)}, with the rows b, se, t, pvalue,
ll, ul, df and crit, as the {cmd:r(table)} of Stata. The names come from the tables: the row, after the column as an equation when a table has several columns of estimates. After Example 1, the first
one is {cmd:Growth_rate_G}: {cmd:display _b[Growth_rate_G]} gives the estimate, {cmd:display _se[Growth_rate_G]} its standard error. Also {cmd:e(df_r)}, {cmd:e(level)}, {cmd:e(conf)}, {cmd:e(cmd)},
{cmd:e(cmdline)} and {cmd:e(title)}. The estimates of the user (a regression, for example) are put aside while {cmd:ipropoor} runs: they come back when it leaves no table of estimates.{p_end}

{marker examples}{...}
{title:Examples}

{p 4 4 2}Each example runs by a click on the blue links under it: in the Command window, or in the dialog box filled with the same options.{p_end}

{p 0 4}{cmd:Example 1:}  The pro-poor indices of the headcount between 1994 and 1998.{p_end}

sysuse bkf94I, clear
save file_1994, replace
sysuse bkf98I, clear
save file_1998, replace
ipropoor exppc exppcz, file1(file_1994) hsize1(size) file2(file_1998) hsize2(size) pline(41099)

{txt}      (Example 1: {stata "dasp_examples ex_ipropoor_01":Run in Command Window} || {stata "dasp_examples ex_ipropoor_db_01":Run in Dialog Box})


{p 0 4}{cmd:Example 2:}  The same with the poverty gap.{p_end}

sysuse bkf94I, clear
save file_1994, replace
sysuse bkf98I, clear
save file_1998, replace
ipropoor exppc exppcz, file1(file_1994) hsize1(size) file2(file_1998) hsize2(size) pline(41099) alpha(1)

{txt}      (Example 2: {stata "dasp_examples ex_ipropoor_02":Run in Command Window} || {stata "dasp_examples ex_ipropoor_db_02":Run in Dialog Box})


{marker references}{...}
{title:References}

{phang}
Ravallion, M. and S. Chen (2003). "Measuring Pro-poor Growth". {it:Economics Letters}, 78(1), 93-99.{p_end}

{phang}
Kakwani, N. and E. Pernia (2000). "What is Pro-poor Growth?". {it:Asian Development Review}, 18(1), 1-16.{p_end}

{phang}
Kakwani, N., S. Khandker and H. Son (2003). "Poverty Equivalent Growth Rate: with Applications to Korea and Thailand". Economic Commission for Africa.{p_end}


{marker authors}{...}
{title:Authors}

{pstd}
Abdelkrim Araar and Jean-Yves Duclos{p_end}

{pstd}
For a problem or a question, write to {browse "mailto:aabd@ecn.ulaval.ca":Abdelkrim Araar}.{p_end}
