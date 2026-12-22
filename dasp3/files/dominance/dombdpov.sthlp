{smcl}
{* 22dec2026}{...}
{hline}
{hi:DASP 3.10: Distributive Analysis Stata Package}{right:{bf:PEP}}
help for {hi:dombdpov}{right:Dialog box: {bf:{dialog dombdpov}}}
{hline}

{title:Title}

{p2colset 5 14 16 2}{...}
{p2col:{bf:dombdpov} {hline 2}}Poverty dominance with two dimensions{p_end}
{p2colreset}{...}


{marker syntax}{...}
{title:Syntax}

{p 8 14 2}
{cmd:dombdpov} {it:var1_1} {it:var1_2} {it:var2_1} {it:var2_2} [{cmd:,} {it:options}]

{p 4 4 2}
{it:var1_1} and {it:var1_2} are the two dimensions of the first distribution, {it:var2_1} and {it:var2_2} the same two
dimensions of the second distribution.{p_end}

{synoptset 26 tabbed}{...}
{synopthdr}
{synoptline}
{syntab:The two distributions}
{synopt:{opt file1(name)} {opt file2(name)}}the data of each distribution: a file, or an open frame; default: the data in memory{p_end}
{synopt:{opt hsize1(varname)} {opt hsize2(varname)}}size of the household; the results then count persons{p_end}
{synopt:{opt cond1(condition)} {opt cond2(condition)}}keep a part of the population, for example {cmd:cond1(zone==2)}{p_end}

{syntab:The two dimensions}
{synopt:{opt min1(#)} {opt max1(#)}}the lowest and the highest line of dimension 1; default 0 and 10000{p_end}
{synopt:{opt min2(#)} {opt max2(#)}}the same for dimension 2{p_end}
{synopt:{opt par1(#)} {opt par2(#)}}the number of intervals between them; default 20{p_end}
{synopt:{opt alpha1(#)} {opt alpha2(#)}}the parameter of each dimension: 0 for the headcount; default 0{p_end}
{synopt:{opt lab1(text)} {opt lab2(text)}}the names of the dimensions on the graph{p_end}

{syntab:The confidence interval}
{synopt:{opt level(#)}}the level of confidence; default 95{p_end}
{synopt:{opt conf(ts|lb|ub)}}a two-sided interval, or one bound; default {cmd:ts}{p_end}

{syntab:The graph}
{synopt:{opt dif(0|1)} {opt lb(0|1)} {opt ub(0|1)}}the surfaces shown first: the difference, the lower and the upper bound; default 1, 0, 0{p_end}
{synopt:{opt tgr(1|2)}}a surface, or a map; default 1{p_end}
{synopt:{opt cut(#)}}cut the surface at a level, for example {cmd:cut(0)}{p_end}
{synopt:{opt wire} {opt mesh}}the surface drawn with lines{p_end}
{synopt:{opt title(text)}}the title{p_end}
{synopt:{opt dgra(0)}}without the graph{p_end}
{synopt:{opt sgra(filename)}}save the page of the graph{p_end}

{syntab:The points}
{synopt:{opt lres(1)}}list the points{p_end}
{synopt:{opt sres(filename)}}save the points in a Stata file{p_end}
{synopt:{opt sresg(filename)}}save the points in a text file{p_end}
{synoptline}
{p 4 6 2}The sampling weight comes from {help svyset}.{p_end}


{marker description}{...}
{title:Description}

{pstd}
Is the life of the children better in one country or in another one? {cmd:dombdpov} looks at two dimensions at the same time, for
example the height and the probability to survive. Each dimension has its own poverty line. The command compares the two
distributions for {it:all the pairs of lines} of a grid: the difference of their bi-dimensional poverty index, with its
confidence interval.{p_end}

{pstd}
Distribution 1 dominates when the difference P₂ − P₁ is positive for all the pairs of lines. The command counts the pairs where
each distribution has less poverty, and the pairs where the difference is significant.{p_end}

{pstd}
Section 12.3 of the {browse "https://aabbdd12.github.io/SDASP3N/manual/DASP_MANUAL_V310.pdf#page=270":DASP 3.10 manual} gives the method and the examples.{p_end}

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

{dlgtab:The two dimensions}

{phang}
{opt min1(#)} and {opt max1(#)} give the lowest and the highest poverty line of dimension 1, and {opt min2(#)} and
{opt max2(#)} those of dimension 2: 0 and 10000 by default. {opt par1(#)} and {opt par2(#)} give the number of intervals between
them: 20 by default, so 21 × 21 pairs of lines.{p_end}

{phang}
{opt alpha1(#)} and {opt alpha2(#)} are the parameters of the gaps of each dimension: 0 by default. With 0 and 0, the index is
the share of the persons who are poor in the two dimensions.{p_end}

{phang}
{opt lab1(text)} and {opt lab2(text)} name the dimensions on the graph: {it:Dimension 1} and {it:Dimension 2} by default.{p_end}

{dlgtab:The confidence interval}

{phang}
{opt level(#)} is the level of confidence, 95 by default, and {opt conf(ts|lb|ub)} the interval: two-sided, the default, or
one bound only.{p_end}

{dlgtab:The graph}

{phang}
{opt dif(0|1)}, {opt lb(0|1)} and {opt ub(0|1)} say which surfaces are shown first: the difference, the default, the lower
bound and the upper bound of the interval. The page of the graph has the three; the others are in its legend.{p_end}

{phang}
{opt tgr(1|2)}: {cmd:1}, a surface in three dimensions, the default; {cmd:2}, a map seen from above. {opt cut(#)} cuts the
surface at a level, for example {cmd:cut(0)}: the colours then show where each distribution has less poverty.{p_end}

{phang}
{opt wire} or {opt mesh} draws the surface with lines, in the place of a solid surface. {opt title(text)} is the title of the graph.{p_end}

{phang}
{opt dgra(0)} gives the table without the graph. {opt sgra(filename)} saves the page of the graph (*.html).
The former option {opt sgemf()} still works.{p_end}

{dlgtab:The points}

{phang}
{opt lres(1)} lists the points: the two lines, the difference and its bounds. {opt sres(filename)} saves them in a Stata
file, and {opt sresg(filename)} in a text file.{p_end}


{marker formula}{...}
{title:How it is calculated}

{pstd}
With two dimensions, the index is the mean of a product (see {help imdpov}, index 3):{p_end}

                   Σᵢ wᵢ rᵢ₁^α₁ rᵢ₂^α₂
      P(z₁, z₂) = ────────────────────
                        Σᵢ wᵢ

{pstd}
The gap rᵢₖ is 0 when the person i is not poor in the dimension k. With α₁ = α₂ = 0, the product is 1 for a person who is poor
in the two dimensions, and 0 for the others: the index is a headcount. The command calculates P₂ − P₁ for each pair of lines,
with its standard error. The condition of dominance is that this difference is positive for all the pairs (Duclos, Sahn and
Younger 2006).{p_end}

{pstd}
When a line is negative, as a height measured in standard deviations, the gap of this dimension is not divided by the line. This
does not change the ranking of the two distributions.{p_end}

{marker remarks}{...}
{title:Remarks}

{pstd}
Each distribution takes its sampling design from {help svyset}, in its own file: the weight, the strata and the primary
sampling units. Without {cmd:svyset}, each observation has the same weight.{p_end}

{pstd}
An observation with a missing value in a dimension or a size is left out, with a message that gives the number of observations
left out.{p_end}


{marker results}{...}
{title:Stored results}

{pstd}
{cmd:dombdpov} stores in {cmd:r()} the numbers of pairs of lines: {cmd:r(n_grid)}, all the pairs; {cmd:r(n_pos)} and {cmd:r(n_neg)}, the
pairs where the difference P₂ − P₁ is positive and negative; {cmd:r(n_lb)} and {cmd:r(n_ub)}, the pairs where it is significantly
positive and negative; {cmd:r(n_nil)}, the pairs where it is 0.{p_end}

{marker examples}{...}
{title:Examples}

{p 4 4 2}Each example runs by a click on the blue links under it: in the Command window, or in the dialog box filled with the same options.{p_end}

{p 0 4}{cmd:Example 1:}  Poverty dominance with two dimensions: Burkina Faso, 1994 and 1998.{p_end}

sysuse bkf94I, clear
save file_1994, replace
sysuse bkf98I, clear
save file_1998, replace
dombdpov exppc gse exppcz gse, alpha1(0) alpha2(0) max1(100000) max2(4) file1(file_1994.dta) hsize1(size) file2(file_1998.dta) hsize2(size)

{txt}      (Example 1: {stata "dasp_examples ex_dombdpov_01":Run in Command Window} || {stata "dasp_examples ex_dombdpov_db_01":Run in Dialog Box})


{marker references}{...}
{title:References}

{phang}
Duclos, J.-Y., D. Sahn and S. Younger (2006). "Robust Multidimensional Poverty Comparisons". {it:Economic Journal}, 116(514), 943-968.{p_end}


{marker authors}{...}
{title:Authors}

{pstd}
Abdelkrim Araar and Jean-Yves Duclos{p_end}

{pstd}
For a problem or a question, write to {browse "mailto:aabd@ecn.ulaval.ca":Abdelkrim Araar}.{p_end}
