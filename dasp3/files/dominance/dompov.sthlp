{smcl}
{* 22dec2026}{...}
{hline}
{hi:DASP 3.10: Distributive Analysis Stata Package}{right:{bf:PEP}}
help for {hi:dompov}{right:Dialog box: {bf:{dialog dompov}}}
{hline}

{title:Title}

{p2colset 5 12 14 2}{...}
{p2col:{bf:dompov} {hline 2}}Poverty dominance: the critical poverty lines of two distributions{p_end}
{p2colreset}{...}


{marker syntax}{...}
{title:Syntax}

{p 8 12 2}
{cmd:dompov} {it:var1} {it:var2} [{cmd:,} {it:options}]

{p 4 4 2}
{it:var1} is the variable of welfare of the first distribution, {it:var2} the one of the second distribution.{p_end}

{synoptset 26 tabbed}{...}
{synopthdr}
{synoptline}
{syntab:The two distributions}
{synopt:{opt file1(name)} {opt file2(name)}}the data of each distribution: a file, or an open frame; default: the data in memory{p_end}
{synopt:{opt hsize1(varname)} {opt hsize2(varname)}}size of the household; the results then count persons{p_end}
{synopt:{opt cond1(condition)} {opt cond2(condition)}}keep a part of the population, for example {cmd:cond1(zone==2)}{p_end}

{syntab:The comparison}
{synopt:{opt order(1|2|3)}}the order: the headcount, the poverty gap, the squared poverty gap; default 1{p_end}
{synopt:{opt zmin(#)}}the lowest poverty line; default 0{p_end}
{synopt:{opt zmax(#)}}the highest poverty line; default: the highest value{p_end}
{synopt:{opt dec(#)}}the number of decimals; default 3{p_end}
{synoptline}
{p 4 6 2}The sampling weight comes from {help svyset}.{p_end}


{marker description}{...}
{title:Description}

{pstd}
Has poverty increased between two surveys? The answer can depend on the poverty line. {cmd:dompov} looks at all the lines of a
range, and gives the lines at which the ranking of the two distributions changes: the {it:critical poverty lines}.{p_end}

{pstd}
Draw the poverty of each distribution for all the lines: these are the FGT curves of {help cfgt}. If one curve is always below the
other one, this distribution has less poverty, whatever the line. If the curves cross, the conclusion depends on the line, and the
crossing points say how. The table has one row for each range of lines with the same ranking.{p_end}

{pstd}
Section 12.1 of the {browse "https://aabbdd12.github.io/SDASP3N/manual/DASP_MANUAL_V310.pdf#page=261":DASP 3.10 manual} gives the method and the examples.{p_end}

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

{dlgtab:The comparison}

{phang}
{opt order(1|2|3)} is the order of dominance: {cmd:1}, the headcount, the default; {cmd:2}, the poverty gap; {cmd:3}, the squared
poverty gap. A dominance at one order is a dominance at the next orders too, for the ranges that start at 0.{p_end}

{phang}
{opt zmin(#)} and {opt zmax(#)} give the range of the poverty lines: from 0, by default, to the highest value of the two
distributions.{p_end}

{phang}
{opt dec(#)} is the number of decimals: 3 by default.{p_end}


{marker formula}{...}
{title:How it is calculated}

{pstd}
Distribution 1 dominates distribution 2 at the order α + 1, between two poverty lines a and b, when{p_end}

      P₁(z; α) < P₂(z; α)      for all the lines z from a to b

{pstd}
Between two incomes of the files, the set of the poor does not change. So the difference between the two indices, multiplied by
zᵅ, is a constant for the headcount, a straight line for the poverty gap, and a parabola for the squared gap. The command finds
where each piece is equal to 0: the critical lines are exact, not the points of a grid (Araar 2006).{p_end}

{marker remarks}{...}
{title:Remarks}

{pstd}
Each distribution takes its sampling design from {help svyset}, in its own file: the weight, the strata and the primary
sampling units. Without {cmd:svyset}, each observation has the same weight.{p_end}

{pstd}
The critical lines describe the two samples. For a test, draw the difference of the two curves with its confidence interval:
see {help dicfgt}.{p_end}

{pstd}
An observation with a missing value in a variable of welfare or a size is left out, with a message that gives the number of observations
left out.{p_end}


{marker results}{...}
{title:Stored results}

{pstd}
{cmd:dompov} stores in {cmd:r()}: {cmd:r(n_inter)}, the number of intersections; {cmd:r(n_ranges)}, the number of ranges;
{cmd:r(ranges)}, the matrix of the ranges (from, to, and the distribution with less poverty: 1, 2, or 0 for the same poverty);
{cmd:r(order)}, {cmd:r(zmin)} and {cmd:r(zmax)}.{p_end}

{marker examples}{...}
{title:Examples}

{p 4 4 2}Each example runs by a click on the blue links under it: in the Command window, or in the dialog box filled with the same options.{p_end}

{p 0 4}{cmd:Example 1:}  Poverty dominance of order 2 between 1994 and 1998.{p_end}

sysuse bkf94I, clear
save file_1994, replace
sysuse bkf98I, clear
save file_1998, replace
dompov exppc exppcz, file1(file_1994) hsize1(size) file2(file_1998) hsize2(size) order(2)

{txt}      (Example 1: {stata "dasp_examples ex_dompov_01":Run in Command Window} || {stata "dasp_examples ex_dompov_db_01":Run in Dialog Box})


{p 0 4}{cmd:Example 2:}  The same, for the lines from 0 to 100,000 francs.{p_end}

sysuse bkf94I, clear
save file_1994, replace
sysuse bkf98I, clear
save file_1998, replace
dompov exppc exppcz, file1(file_1994) hsize1(size) file2(file_1998) hsize2(size) order(2) zmin(0) zmax(100000)

{txt}      (Example 2: {stata "dasp_examples ex_dompov_02":Run in Command Window} || {stata "dasp_examples ex_dompov_db_02":Run in Dialog Box})


{p 0 4}{cmd:Example 3:}  The towns and the villages of one file.{p_end}

sysuse bkf94I, clear
dompov exppc exppc, hsize1(size) hsize2(size) cond1(zone==1) cond2(zone==2)

{txt}      (Example 3: {stata "dasp_examples ex_dompov_03":Run in Command Window} || {stata "dasp_examples ex_dompov_db_03":Run in Dialog Box})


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
