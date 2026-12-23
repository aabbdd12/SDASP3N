{smcl}
{* 22dec2026}{...}
{hline}
{hi:DASP 3.10: Distributive Analysis Stata Package}{right:{bf:PEP}}
help for {hi:datest}{right:Dialog box: {bf:{dialog datest}}}
{hline}

{title:Title}

{p2colset 5 12 14 2}{...}
{p2col:{bf:datest} {hline 2}}The test of an estimate, from its value and its standard error{p_end}
{p2colreset}{...}


{marker syntax}{...}
{title:Syntax}

{p 8 12 2}
{cmd:datest} [{it:#}]{cmd:,} {opt est(#)} {opt ste(#)} [{it:options}]

{p 4 4 2}
{it:#} is the value to test: is the true value different from it? The command needs no data.{p_end}

{synoptset 26 tabbed}{...}
{synopthdr}
{synoptline}
{syntab:The estimate}
{p2coldent:* {opt est(#)}}the estimate{p_end}
{p2coldent:* {opt ste(#)}}its standard error{p_end}

{syntab:The test}
{synopt:{opt slevel(#)}}the level of significance, in percent; default 5{p_end}
{synopt:{opt df(#)}}the degrees of freedom: the distribution of Student{p_end}
{synopt:{opt dist(norm|tstud)}}the normal distribution, the default, or Student{p_end}
{synopt:{opt conf(ts|lb|ub)}}a two-sided confidence interval, or one bound; default {cmd:ts}{p_end}

{syntab:The graph}
{synopt:{opt dgra(1)}}the graph{p_end}
{synopt:{opt sgra(filename)}}save the graph{p_end}
{synopt:{opt egra(filename)}}export the graph as an image{p_end}
{synoptline}
{p 4 6 2}* These options are required.{p_end}


{marker description}{...}
{title:Description}

{pstd}
A report gives an estimate and its standard error. Is the true value different from a target? {cmd:datest} needs only these two
numbers: the data are not necessary. The statistic is (estimate − #)/standard error. The three tests are shown, each one with its
probability: the estimate is not greater than #, it is equal to #, it is not lower than #. H0 is rejected when the probability is
lower than the level of significance.{p_end}

{pstd}
Section 13.12 of the {browse "https://aabbdd12.github.io/SDASP3N/manual/DASP_MANUAL_V310.pdf#page=320":DASP 3.10 manual} gives the method and the examples.{p_end}

{marker options}{...}
{title:Options}

{dlgtab:The estimate}

{phang}
{opt est(#)} is the estimate, and {opt ste(#)} its standard error, greater than 0. They are required.{p_end}

{dlgtab:The test}

{phang}
{opt slevel(#)} is the level of significance, in percent: 5 by default, between 0.01 and 50.{p_end}

{phang}
{opt df(#)} gives the degrees of freedom of the distribution of Student: with a survey, the number of primary sampling
units minus the number of strata. {opt dist(tstud)} chooses Student too, with 100 degrees of freedom without {cmd:df()}; by
default, the normal distribution.{p_end}

{phang}
{opt conf(ts|lb|ub)}: a two-sided confidence interval, the default, or one bound only.{p_end}

{dlgtab:The graph}

{phang}
{opt dgra(1)} draws the distribution of the estimate, the part outside the confidence interval, and the value tested.{p_end}

{phang}
{opt sgra(filename)} saves the graph in the format of Stata (*.gph); {opt egra(filename)} exports it, for example fig.png,
fig.pdf or fig.emf.{p_end}


{marker remarks}{...}
{title:Remarks}

{pstd}
With a survey, the distribution of Student with the degrees of freedom of the design is more precise than the normal
one. With many primary sampling units, the two give almost the same result.{p_end}


{marker results}{...}
{title:Stored results}

{pstd}
{cmd:datest} stores in {cmd:r()}: {cmd:r(est)}, {cmd:r(ste)}, the bounds {cmd:r(lb)} and {cmd:r(ub)}; with a value to test, {cmd:r(test)},
the statistic {cmd:r(z)}, or {cmd:r(t)} with Student, and the probabilities {cmd:r(p)}, {cmd:r(p_l)} and {cmd:r(p_u)}.{p_end}

{marker examples}{...}
{title:Examples}

{p 4 4 2}Each example runs by a click on the blue links under it: in the Command window, or in the dialog box filled with the same options.{p_end}

{p 0 4}{cmd:Example 1:}  Is the headcount equal to 0.40? A test from an estimate and its standard error.{p_end}

datest 0.40, est(0.4446) ste(0.0161)

{txt}      (Example 1: {stata "dasp_examples ex_datest_01":Run in Command Window} || {stata "dasp_examples ex_datest_db_01":Run in Dialog Box})


{p 0 4}{cmd:Example 2:}  The same with 429 degrees of freedom, with a graph.{p_end}

datest 0.40, est(0.4446) ste(0.0161) df(429) dgra(1)

{txt}      (Example 2: {stata "dasp_examples ex_datest_02":Run in Command Window} || {stata "dasp_examples ex_datest_db_02":Run in Dialog Box})


{marker authors}{...}
{title:Authors}

{pstd}
Abdelkrim Araar and Jean-Yves Duclos{p_end}

{pstd}
For a problem or a question, write to {browse "mailto:aabd@ecn.ulaval.ca":Abdelkrim Araar}.{p_end}
