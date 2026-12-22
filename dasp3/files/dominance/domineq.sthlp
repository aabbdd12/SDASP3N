{smcl}
{* 22dec2026}{...}
{hline}
{hi:DASP 3.10: Distributive Analysis Stata Package}{right:{bf:PEP}}
help for {hi:domineq}{right:Dialog box: {bf:{dialog domineq}}}
{hline}

{title:Title}

{p2colset 5 13 15 2}{...}
{p2col:{bf:domineq} {hline 2}}Inequality dominance: the crossings of two Lorenz curves{p_end}
{p2colreset}{...}


{marker syntax}{...}
{title:Syntax}

{p 8 13 2}
{cmd:domineq} {it:var1} {it:var2} [{cmd:,} {it:options}]

{p 4 4 2}
{it:var1} is the variable of the first curve, {it:var2} the one of the second curve.{p_end}

{synoptset 26 tabbed}{...}
{synopthdr}
{synoptline}
{syntab:The two distributions}
{synopt:{opt file1(name)} {opt file2(name)}}the data of each distribution: a file, or an open frame; default: the data in memory{p_end}
{synopt:{opt hsize1(varname)} {opt hsize2(varname)}}size of the household; the results then count persons{p_end}
{synopt:{opt cond1(condition)} {opt cond2(condition)}}keep a part of the population, for example {cmd:cond1(zone==2)}{p_end}
{synopt:{opt rank1(varname)} {opt rank2(varname)}}the variable that ranks the households, for a concentration curve{p_end}

{syntab:The curves}
{synopt:{opt type(nor|gen|abs)}}Lorenz curves, generalised, or absolute; default {cmd:nor}{p_end}
{synopt:{opt ethic(balanced)}}the same rank for equal values of the ranking variable{p_end}
{synopt:{opt dec(#)}}the number of decimals; default 3{p_end}
{synoptline}
{p 4 6 2}The sampling weight comes from {help svyset}.{p_end}


{marker description}{...}
{title:Description}

{pstd}
Two indices of inequality can give opposite conclusions. {cmd:domineq} compares the Lorenz curves themselves, at all the
percentiles, and gives the percentiles at which they cross. If the Lorenz curve of distribution 1 is below the one of
distribution 2 for all the percentiles, distribution 1 is more unequal: all the usual indices agree.{p_end}

{pstd}
With {cmd:type(gen)}, the distribution with the higher generalised Lorenz curve has more welfare. With {cmd:rank1()} or {cmd:rank2()},
the curve is a concentration curve: for example, a tax is progressive when its concentration curve is below the Lorenz curve of
the gross income (see {help cprog}).{p_end}

{pstd}
Section 12.2 of the {browse "https://aabbdd12.github.io/SDASP3N/manual/DASP_MANUAL_V310.pdf#page=266":DASP 3.10 manual} gives the method and the examples.{p_end}

{marker options}{...}
{title:Options}

{dlgtab:The two distributions}

{phang}
{opt file1(name)} and {opt file2(name)} give the data of each distribution: a stored file, or the name of an open frame (Stata 16
or higher). By default, the data in memory, with the changes that are not saved.{p_end}

{phang}
{opt hsize1(varname)} and {opt hsize2(varname)} are the sizes of the households. The results then count persons, not
households.{p_end}

{phang}
{opt cond1(condition)} and {opt cond2(condition)} keep a part of the population of each distribution, for example
{cmd:cond1(zone==2)}.{p_end}

{phang}
{opt rank1(varname)} and {opt rank2(varname)} give the variable that ranks the households: the curve is then a concentration
curve. By default, the variable itself.{p_end}

{dlgtab:The curves}

{phang}
{opt type(nor|gen|abs)}: {cmd:nor}, the Lorenz curves, the default, for the relative indices; {cmd:gen}, the generalised
curves, for the welfare; {cmd:abs}, the absolute curves, for the absolute indices.{p_end}

{phang}
{opt ethic(balanced)}: the households with the same value of the ranking variable receive the same rank. By default, they
keep the order of the data.{p_end}

{phang}
{opt dec(#)} is the number of decimals: 3 by default.{p_end}


{marker formula}{...}
{title:How it is calculated}

{pstd}
The command calculates the two curves at all the percentiles of the two files. The Lorenz curve is a straight line between two
households. So the difference L₂(p) − L₁(p) is also a straight line between two percentiles, and the crossing is exact.{p_end}

{marker remarks}{...}
{title:Remarks}

{pstd}
Each distribution takes its sampling design from {help svyset}, in its own file: the weight, the strata and the primary
sampling units. Without {cmd:svyset}, each observation has the same weight.{p_end}

{pstd}
The result describes the samples. For the confidence interval of the difference, use {help diclorenz}.{p_end}

{pstd}
An observation with a missing value in a variable, a ranking variable or a size is left out, with a message that gives the number of observations
left out.{p_end}


{marker results}{...}
{title:Stored results}

{pstd}
{cmd:domineq} stores in {cmd:r()}: {cmd:r(n_inter)}, the number of intersections; {cmd:r(n_ranges)}, the number of ranges;
{cmd:r(ranges)}, the matrix of the ranges (from, to, and the lower curve: 1, 2, or 0 for the same curves).{p_end}

{marker examples}{...}
{title:Examples}

{p 4 4 2}Each example runs by a click on the blue links under it: in the Command window, or in the dialog box filled with the same options.{p_end}

{p 0 4}{cmd:Example 1:}  Inequality dominance between 1994 and 1998: the Lorenz curves.{p_end}

sysuse bkf94I, clear
save file_1994, replace
sysuse bkf98I, clear
save file_1998, replace
domineq exppc exppcz, file1(file_1994) hsize1(size) file2(file_1998) hsize2(size)

{txt}      (Example 1: {stata "dasp_examples ex_domineq_01":Run in Command Window} || {stata "dasp_examples ex_domineq_db_01":Run in Dialog Box})


{p 0 4}{cmd:Example 2:}  The same with the generalised Lorenz curves.{p_end}

sysuse bkf94I, clear
save file_1994, replace
sysuse bkf98I, clear
save file_1998, replace
domineq exppc exppcz, file1(file_1994) hsize1(size) file2(file_1998) hsize2(size) type(gen)

{txt}      (Example 2: {stata "dasp_examples ex_domineq_02":Run in Command Window} || {stata "dasp_examples ex_domineq_db_02":Run in Dialog Box})


{p 0 4}{cmd:Example 3:}  Gross and net incomes in Canada.{p_end}

sysuse can6, clear
domineq X N

{txt}      (Example 3: {stata "dasp_examples ex_domineq_03":Run in Command Window} || {stata "dasp_examples ex_domineq_db_03":Run in Dialog Box})


{p 0 4}{cmd:Example 4:}  The concentration curve of the tax against the Lorenz curve of the gross income.{p_end}

sysuse can6, clear
domineq T X, rank1(X)

{txt}      (Example 4: {stata "dasp_examples ex_domineq_04":Run in Command Window} || {stata "dasp_examples ex_domineq_db_04":Run in Dialog Box})


{marker references}{...}
{title:References}

{phang}
Araar, A. (2006). "Poverty, Inequality and Stochastic Dominance, Theory and Practice: Illustration with Burkina Faso Surveys". CIRPEE Working Paper 06-34, Université Laval.{p_end}


{marker authors}{...}
{title:Authors}

{pstd}
Abdelkrim Araar and Jean-Yves Duclos{p_end}

{pstd}
For a problem or a question, write to {browse "mailto:aabd@ecn.ulaval.ca":Abdelkrim Araar}.{p_end}
