{smcl}
{* 22dec2026}{...}
{hline}
{hi:DASP 3.10: Distributive Analysis Stata Package}{right:{bf:PEP}}
help for {hi:sjdistrub}{right:Dialog box: {bf:{dialog sjdistrub}}}
{hline}

{title:Title}

{p2colset 5 15 17 2}{...}
{p2col:{bf:sjdistrub} {hline 2}}The joint distribution function of two variables{p_end}
{p2colreset}{...}


{marker syntax}{...}
{title:Syntax}

{p 8 15 2}
{cmd:sjdistrub} {it:var1} {it:var2} [{cmd:,} {it:options}]

{p 4 4 2}
{it:var1} and {it:var2} are the two variables, for example the gross and the net income.{p_end}

{synoptset 26 tabbed}{...}
{synopthdr}
{synoptline}
{syntab:The data}
{synopt:{opth hs:ize(varname)}}size of the household; the results then count persons{p_end}
{synopt:{opth hg:roup(varname)} {opt ngroup(#)}}one group only: its variable, and its code; default 1{p_end}

{syntab:The two variables}
{synopt:{opt min1(#)} {opt max1(#)}}the range of variable 1; default 0 and the 95th percentile{p_end}
{synopt:{opt min2(#)} {opt max2(#)}}the same for variable 2{p_end}
{synopt:{opt par1(#)} {opt par2(#)}}the number of intervals; default 50{p_end}
{synopt:{opt lab1(text)} {opt lab2(text)}}the names on the figure; default: the variables{p_end}
{synopt:{opt indep(1)}}the product of the two distribution functions{p_end}

{syntab:The figure and the files}
{synopt:{opt tgr(1|2)}}a surface, or a map; default 1{p_end}
{synopt:{opt cut(#)}}cut the surface at a level{p_end}
{synopt:{opt wire} {opt mesh}}the surface drawn with lines, or with its grid{p_end}
{synopt:{opt title(text)}}the title{p_end}
{synopt:{opt dgra(0)}}without the figure{p_end}
{synopt:{opt sgra(filename)}}save the page of the figure{p_end}
{synopt:{opt lres(1)}}list the points{p_end}
{synopt:{opt sres(filename)}}save the points in a Stata file{p_end}
{synopt:{opt sresg(filename)}}save the points in a text file{p_end}
{synopt:{opt dec(#)}}the decimals of the list{p_end}
{synoptline}
{p 4 6 2}The sampling weight comes from {help svyset}.{p_end}


{marker description}{...}
{title:Description}

{pstd}
With two variables, the distribution function F(x₁, x₂) is the share of the population with x₁ or less for the first one,
{it:and} x₂ or less for the second one. {cmd:sjdistrub} draws this surface.{p_end}

{pstd}
Suppose that the two variables are not linked. Then the share for the two conditions is the product of the two shares: this is
what {cmd:indep(1)} gives, the product of the two distribution functions of {help cdf}.{p_end}

{pstd}
Section 13.11 of the {browse "https://aabbdd12.github.io/SDASP3N/manual/DASP_MANUAL_V310.pdf#page=318":DASP 3.10 manual} gives the method and the examples.{p_end}

{marker options}{...}
{title:Options}

{dlgtab:The data}

{phang}
{opth hsize(varname)} is the size of the household. The results then count persons, not households.{p_end}

{phang}
{opth hgroup(varname)} and {opt ngroup(#)} keep one group only: its variable, and its code, 1 by default.{p_end}

{dlgtab:The two variables}

{phang}
{opt min1(#)} and {opt max1(#)} give the range of variable 1, and {opt min2(#)} and {opt max2(#)} that of variable 2: by
default, from 0 to the 95th percentile. {opt par1(#)} and {opt par2(#)} give the number of intervals of each range: 50 by
default.{p_end}

{phang}
{opt lab1(text)} and {opt lab2(text)} name the variables on the figure: by default, their names.{p_end}

{phang}
{opt indep(1)} gives the product of the two distribution functions: the joint distribution if the two variables were not
linked.{p_end}

{dlgtab:The figure and the files}

{phang}
{opt tgr(1|2)}: {cmd:1}, a surface in three dimensions, the default; {cmd:2}, a map seen from above. {opt cut(#)} cuts the
surface at a level. {opt wire} draws it with lines, {opt mesh} with its grid. {opt title(text)} is the title.{p_end}

{phang}
{opt dgra(0)} gives the points without the figure. {opt sgra(filename)} saves the page of the figure (*.html). The former
option {opt sgemf()} still works.{p_end}

{phang}
{opt lres(1)} lists the points, with {opt dec(#)} decimals; {opt sres(filename)} saves them in a Stata file, and
{opt sresg(filename)} in a text file.{p_end}


{marker remarks}{...}
{title:Remarks}

{pstd}
The sampling design comes from {help svyset}: the weight, the strata and the primary sampling units. Without {cmd:svyset},
each observation has the same weight and the sample is a simple random sample.{p_end}

{pstd}
An observation with a missing value in a variable, in {cmd:hsize()} or in {cmd:hgroup()} is left out, with a message that gives the number of observations
left out.{p_end}


{marker results}{...}
{title:Stored results}

{pstd}
{cmd:sjdistrub} stores in {cmd:r()}: {cmd:r(par1)} and {cmd:r(par2)}, the numbers of intervals; {cmd:r(max)}, the highest value of the
surface.{p_end}

{marker examples}{...}
{title:Examples}

{p 4 4 2}Each example runs by a click on the blue links under it: in the Command window, or in the dialog box filled with the same options.{p_end}

{p 0 4}{cmd:Example 1:}  The joint distribution function of the gross and of the net incomes.{p_end}

sysuse can6, clear
sjdistrub X N, min1(0) max1(60000) min2(0) max2(60000)

{txt}      (Example 1: {stata "dasp_examples ex_sjdistrub_01":Run in Command Window} || {stata "dasp_examples ex_sjdistrub_db_01":Run in Dialog Box})


{p 0 4}{cmd:Example 2:}  The same, compared with the one of two independent incomes.{p_end}

sysuse can6, clear
sjdistrub X N, min1(0) max1(60000) min2(0) max2(60000) indep(1)

{txt}      (Example 2: {stata "dasp_examples ex_sjdistrub_02":Run in Command Window} || {stata "dasp_examples ex_sjdistrub_db_02":Run in Dialog Box})


{marker authors}{...}
{title:Authors}

{pstd}
Abdelkrim Araar and Jean-Yves Duclos{p_end}

{pstd}
For a problem or a question, write to {browse "mailto:aabd@ecn.ulaval.ca":Abdelkrim Araar}.{p_end}
