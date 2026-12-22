{smcl}
{* 22dec2026}{...}
{hline}
{hi:DASP 3.10: Distributive Analysis Stata Package}{right:{bf:PEP}}
help for {hi:povsp}{right:Dialog box: {bf:{dialog povsp}}}
{hline}

{title:Title}

{p2colset 5 14 16 2}{...}
{p2col:{bf:povsp} {hline 2}}Poverty over time, counted by periods: the spells approach{p_end}
{p2colreset}{...}


{marker syntax}{...}
{title:Syntax}

{p 8 14 2}
{cmd:povsp} {varlist}{cmd:,} {opt pl:ine(#)} [{it:options}]

{p 4 4 2}
{it:varlist} is the living standard of each period, in the order of the periods (for example, inc87 inc89 inc91...), one row
for each household. At least two periods are needed.{p_end}

{synoptset 24 tabbed}{...}
{synopthdr}
{synoptline}
{syntab:The variables}
{synopt:{opth hs:ize(varname)}}size of the household, to count persons{p_end}
{synopt:{opth hg:roup(varname)}}a variable of groups: Table 3, by group{p_end}

{syntab:The results}
{p2coldent:* {opt pl:ine(#)}}the poverty line{p_end}
{synopt:{opt rule(count #|spell #)}}the rule of chronic poverty; default: {cmd:count}, more than half of the periods{p_end}
{synopt:{opt haz:ard}}Tables 4 and 5: the chances to leave and to enter poverty{p_end}
{synopt:{opt tr:ans(# #)}}Tables 6 and 7: the moves between two periods{p_end}
{synopt:{opt nq(#)}}the number of quantile groups of Table 7; default {cmd:nq(4)}{p_end}
{synopt:{opt gr:aph(numlist)}}the graphs 1 to 4{p_end}
{synopt:{opt dec(#)}}the number of decimals; default 4{p_end}
{synoptline}
{p 4 6 2}* This option is required.{p_end}
{p 4 6 2}The sampling weight comes from {help svyset}.{p_end}


{marker description}{...}
{title:Description}

{pstd}
With a panel, the same households are visited several times. {cmd:povsp} looks at the periods one by one: a person is poor in a
period when the living standard is below the line. It counts the periods that each person spends in poverty: how many persons
are never poor, sometimes poor, or always poor; which part of poverty is chronic by a rule; the chances to leave and to enter
poverty, by duration and from one visit to the next; and the moves between two visits.{p_end}

{pstd}
Section 6.2 of the {browse "https://aabbdd12.github.io/SDASP3N/manual/DASP_MANUAL_V310.pdf#page=102":DASP 3.10 manual} gives
the method and the examples. {help dtcpov} splits poverty into its chronic and transient parts from the mean living standard of
each household; {help povul} estimates the vulnerability to poverty from one survey.{p_end}


{marker options}{...}
{title:Options}

{dlgtab:The variables}

{phang}
{opth hsize(varname)} is the size of the household: the results are then those of the persons, not of the households.{p_end}

{phang}
{opth hgroup(varname)} is a numeric variable of groups, for example the region. Table 3 gives, for each group, the shares never,
sometimes and always poor, the poverty rate and the chronic share, with their standard errors. The groups are domains of the
whole survey design.{p_end}

{dlgtab:The results}

{phang}
{opt pline(#)} is the poverty line. The living standards should be in the prices of the same period (deflated), so that one
line serves all the periods. It is required.{p_end}

{phang}
{opt rule(count #|spell #)} says which poverty is chronic. With {cmd:rule(count 5)}, a person is chronically poor when poor in 5
periods or more. With {cmd:rule(spell 3)}, a poverty period is chronic when it belongs to a spell of 3 periods in a row or more.
By default, {cmd:rule(count #)} with # more than half of the periods: 5 of 8, 4 of 6. Table 2 gives the share of the persons
who are chronically poor, and the share of the poverty periods that are chronic.{p_end}

{phang}
{opt hazard} adds Table 4: among the persons poor for d visits in a row, the share no longer poor at the next visit (leave);
among the persons not poor for d visits in a row, the share poor at the next visit (enter). The visits in a row are counted from
the first visit: a spell under way at the first visit may have started earlier. It also gives the chance to fall back into
poverty one visit after leaving it, and Table 5: for each pair of consecutive visits, the poverty rate, the share of the poor
who leave and the share of the non-poor who enter.{p_end}

{phang}
{opt trans(# #)} compares two periods, given by their place in {it:varlist}: {cmd:trans(3 5)} compares the third and the fifth.
Table 6: poor and not poor at each of the two visits, as shares of all the persons and of the row. Table 7: the quantile groups
of the two visits.{p_end}

{phang}
{opt nq(#)} is the number of quantile groups of Table 7: 4 by default. These groups are ranks: there are always 25% of the
persons in each quarter, even if everyone gets richer. Their limits are estimated from the sample: Table 7 gives no standard
error.{p_end}

{phang}
{opt graph(numlist)} draws one or more of the graphs 1 to 4, named povsp_1 to povsp_4.{p_end}
{phang2}{cmd:graph(1)}: how many times poor: the proportion, in %, of the persons (or of the households without
{cmd:hsize()}) for 1 to T periods in poverty; the share of the never poor is given in a note.{p_end}
{phang2}{cmd:graph(2)}: the longest spell in poverty: the proportion for a maximum of 1 to T successive periods in poverty.{p_end}
{phang2}{cmd:graph(3)}: the chances to leave and to enter poverty by duration; it also gives Tables 4 and 5.{p_end}
{phang2}{cmd:graph(4)}: the poverty rate at each visit, with its 95% confidence interval.{p_end}

{phang}
{opt dec(#)} is the number of decimals: 4 by default.{p_end}


{marker remarks}{...}
{title:Remarks}

{pstd}
The sampling design comes from {help svyset}: the weight, the strata and the primary sampling units. Without {cmd:svyset},
each observation has the same weight and the sample is a simple random sample. The standard errors take the design into account
(linearization).{p_end}

{pstd}
Every period is needed: an observation with a missing value in a period, in the size, in the group or in a variable of the
design is left out, with a message that gives the number of observations left out.{p_end}


{marker examples}{...}
{title:Examples}

{p 4 10 2}
NOTE: All the examples can be run by clicking on the blue hyperlinks.

{p 0 4} {cmd:Example 1:} How many times poor, from 1987 to 2001: rural China, eight visits. {p_end}

sysuse china_rur, clear
povsp pccon87 pccon89 pccon91 pccon93 pccon95 pccon97 pccon99 pccon01, pline(1) hsize(hs)

{txt}      (Example 1: {stata "dasp_examples ex_povsp_01":Run in Command Window} || {stata "dasp_examples ex_povsp_db_01":Run in Dialog Box})

{p 0 4} {cmd:Example 2:} Chronic poverty by a spell rule: three visits in a row or more. {p_end}

sysuse china_rur, clear
povsp pccon87 pccon89 pccon91 pccon93 pccon95 pccon97 pccon99 pccon01, pline(1) hsize(hs) rule(spell 3)

{txt}      (Example 2: {stata "dasp_examples ex_povsp_02":Run in Command Window})

{p 0 4} {cmd:Example 3:} The chances to leave and to enter poverty, by duration and from one visit to the next, with their graph. {p_end}

sysuse china_rur, clear
povsp pccon87 pccon89 pccon91 pccon93 pccon95 pccon97 pccon99 pccon01, pline(1) hsize(hs) hazard graph(3)

{txt}      (Example 3: {stata "dasp_examples ex_povsp_03":Run in Command Window})

{p 0 4} {cmd:Example 4:} The moves between 1991 and 1995, the third and the fifth visit. {p_end}

sysuse china_rur, clear
povsp pccon87 pccon89 pccon91 pccon93 pccon95 pccon97 pccon99 pccon01, pline(1) hsize(hs) trans(3 5)

{txt}      (Example 4: {stata "dasp_examples ex_povsp_04":Run in Command Window})


{marker results}{...}
{title:Stored results}

{pstd}
{cmd:povsp} stores in {cmd:r()}:{p_end}

{synoptset 16 tabbed}{...}
{p2col 5 16 20 2: Scalars}{p_end}
{synopt:{cmd:r(N)}}the number of observations{p_end}
{synopt:{cmd:r(T)}}the number of periods{p_end}
{synopt:{cmd:r(pline)}}the poverty line{p_end}
{synopt:{cmd:r(df_r)}}the degrees of freedom of the design{p_end}

{p2col 5 16 20 2: Matrices}{p_end}
{synopt:{cmd:r(times)}}the shares 0 to T times poor, never, sometimes, always, and the poverty rate, with their standard
errors{p_end}
{synopt:{cmd:r(chronic)}}the chronic shares of Table 2{p_end}
{synopt:{cmd:r(groups)}}Table 3, with {cmd:hgroup()}{p_end}
{synopt:{cmd:r(hazard)}, {cmd:r(pairs)}, {cmd:r(back)}}Tables 4 and 5, with {cmd:hazard}{p_end}
{synopt:{cmd:r(moves)}, {cmd:r(quantiles)}}Tables 6 and 7, with {cmd:trans()}{p_end}

{pstd}
{cmd:povsp} stores in {cmd:e()} the estimates of its tables, in their order: {cmd:e(b)} and {cmd:e(se)}, the estimates and their standard errors, and {cmd:e(table)}, with the rows b, se, t, pvalue, ll, ul, df and crit, as the {cmd:r(table)} of Stata. The names come from the tables: the row, after the column as an equation when a table has several columns of estimates. After Example 1, the first one is {cmd:times:k0}: {cmd:display _b[times:k0]} gives the estimate, {cmd:display _se[times:k0]} its standard error. Also {cmd:e(df_r)}, {cmd:e(level)}, {cmd:e(conf)}, {cmd:e(cmd)}, {cmd:e(cmdline)} and {cmd:e(title)}. The estimates of the user (a regression, for example) are put aside while {cmd:povsp} runs: they come back when it leaves no table of estimates.{p_end}


{marker references}{...}
{title:References}

{phang}
Bane, M. J. and Ellwood, D. T. (1986). "Slipping into and out of Poverty: The Dynamics of Spells".
{it:Journal of Human Resources}, 21(1), 1-23.{p_end}

{phang}
Baulch, B. and Hoddinott, J. (2000). "Economic Mobility and Poverty Dynamics in Developing Countries".
{it:Journal of Development Studies}, 36(6), 1-24.{p_end}


{marker authors}{...}
{title:Authors}

{pstd}
Abdelkrim Araar and Jean-Yves Duclos{p_end}

{pstd}
For a problem or a question, write to {browse "mailto:aabd@ecn.ulaval.ca":Abdelkrim Araar}.{p_end}
