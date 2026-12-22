{smcl}
{* December 2026}{...}
{hline}
{hi:DASP 3.10 : Distributive Analysis Stata Package}{right:{bf:PEP}}
help for {hi:povsp }{right:Dialog box:  {bf:{dialog povsp}}}
{hline}

{title:Poverty over time, counted by periods (the spells approach)}

{title:Description}
{p 8 8}
With a panel, the same households are visited several times. The module {cmd:povsp} counts
the periods each person spends in poverty: how many persons are never poor, sometimes poor,
or always poor; which part of poverty is chronic by a rule; the chances to leave and to enter
poverty, by duration and from one visit to the next; and the moves between two visits.
{p_end}

{title:Syntax}

{p 8 10}{cmd:povsp}  {it:varlist} {cmd:,} {cmd:PLine(}{it:real}{cmd:)}
[
{cmd:HSize(}{it:varname}{cmd:)}
{cmd:HGroup(}{it:varname}{cmd:)}
{cmd:RULE(}{it:count #} | {it:spell #}{cmd:)}
{cmd:HAZard}
{cmd:TRans(}{it:# #}{cmd:)}
{cmd:NQ(}{it:int}{cmd:)}
{cmd:GRaph(}{it:numlist}{cmd:)}
{cmd:DEC(}{it:int}{cmd:)}
]

{p}where {p_end}
{p 8 8} {cmd:varlist} is the living standard of each period, in the order of the periods
(e.g., inc87 inc89 inc91 ...), one row per household. At least two periods are needed. {p_end}

{title:Version} 15.0 and higher.

{title:Remarks}
{p 4 4} Users should set their surveys' sampling design before using this module. If the
sampling design is not set, simple random sampling (SRS) is assumed. The standard errors
take the design into account (linearization). {p_end}
{p 4 4} A person is poor in a period when the living standard is below the poverty line.
Every period is needed: an observation with a missing value in a period, in the size, in the
group or in a variable of the design is left out, and the number left out is shown. {p_end}

{title:Options}

{p 0 4} {cmdab:pline}   The poverty line. Incomes should be in the prices of the same
period (deflated), so that one line serves all the periods. {p_end}

{p 0 4} {cmdab:hsize}   Household size. For example, if the variable of interest is income per
capita, one should weight observations by household size, to count persons. {p_end}

{p 0 4} {cmdab:hgroup}  A numeric group variable (e.g., region). Table 3 gives, for each group,
the shares never, sometimes and always poor, the poverty rate and the chronic share, with their
standard errors. The groups are domains of the whole survey design. {p_end}

{p 0 4} {cmdab:rule}    The rule that says which poverty is chronic. {cmd:rule(count 5)}: a person
is chronically poor when poor in 5 periods or more. {cmd:rule(spell 3)}: a poverty period is
chronic when it belongs to a spell of 3 periods in a row or more. By default, {cmd:rule(count #)}
with # = more than half of the periods (5 of 8, 4 of 6). Table 2 gives the share of the persons
who are chronically poor, and the share of the poverty periods that are chronic. {p_end}

{p 0 4} {cmdab:hazard}  Table 4: among the persons poor for d visits in a row, the share no
longer poor at the next visit (leave); among the persons not poor for d visits in a row, the
share poor at the next visit (enter). The visits in a row are counted from the first visit: a
spell under way at the first visit may have started earlier. Also the chance to fall back into
poverty one visit after leaving it, and Table 5: for each pair of consecutive visits, the
poverty rate, the share of the poor who leave and the share of the non-poor who enter. {p_end}

{p 0 4} {cmdab:trans}   Two periods, by their place in {it:varlist}: {cmd:trans(3 5)} compares the
third and the fifth. Table 6: poor and not poor at each of the two visits, as shares of all
persons and of the row. Table 7: the quantile groups of the two visits. {p_end}

{p 0 4} {cmdab:nq}      The number of quantile groups of Table 7 (default 4). These groups are
ranks: there are always 25% of the persons in each quarter, even if every one gets richer. Their
limits are estimated from the sample: Table 7 gives no standard error. {p_end}

{p 0 4} {cmdab:graph}   The graphs to draw, one or more of 1 2 3 4. {cmd:graph(1)}: how many times
poor, the proportion (in %) of the persons, or of the households without {cmd:hsize()}, for 1 to T periods
in poverty; the share of the never poor is given in a note. {cmd:graph(2)}: the longest spell in poverty, the proportion of the persons (or of the households)
for a maximum of 1 to T successive periods in poverty (the never poor are in the note of graph(1)). {cmd:graph(3)}: the chances to leave
and to enter poverty by duration (it also gives Tables 4 and 5). {cmd:graph(4)}: the poverty rate
at each visit, with its 95% confidence interval. The graphs are named povsp_1 to povsp_4. {p_end}

{p 0 4} {cmdab:dec}     The number of decimals (default 4). {p_end}

{title:Saved results}

{p 4 4}{cmd:r(times)}: the shares 0 to T times poor, never, sometimes, always, and the poverty
rate, with their standard errors. {cmd:r(chronic)}: the chronic shares of Table 2.
{cmd:r(groups)}, {cmd:r(hazard)}, {cmd:r(pairs)}, {cmd:r(back)}, {cmd:r(moves)} and
{cmd:r(quantiles)}: the other tables, when asked. {cmd:r(N)}, {cmd:r(T)}, {cmd:r(pline)}, and
{cmd:r(df_r)}, the degrees of freedom of the design. {p_end}

{title:Examples}

{p 4 10 2}
NOTE: All the examples can be run by clicking on the blue hyperlinks.

{p 0 4} {cmd:Example 1:} How many times poor, from 1987 to 2001: rural China, eight visits. {p_end}

sysuse china_rur, clear
povsp pccon87 pccon89 pccon91 pccon93 pccon95 pccon97 pccon99 pccon01, pline(1) hsize(hs)

{txt}      ({stata "dasp_examples ex_povsp_01"    :example 1: click to run in command window})
{txt}      ({stata "dasp_examples ex_povsp_db_01" :example 1: click to run in dialog box})

{p 0 4} {cmd:Example 2:} Chronic poverty by a spell rule: three visits in a row or more. {p_end}

sysuse china_rur, clear
povsp pccon87 pccon89 pccon91 pccon93 pccon95 pccon97 pccon99 pccon01, pline(1) hsize(hs) rule(spell 3)

{txt}      ({stata "dasp_examples ex_povsp_02"    :example 2: click to run in command window})

{p 0 4} {cmd:Example 3:} The chances to leave and to enter poverty, by duration and from one visit to the next, with their graph. {p_end}

sysuse china_rur, clear
povsp pccon87 pccon89 pccon91 pccon93 pccon95 pccon97 pccon99 pccon01, pline(1) hsize(hs) hazard graph(3)

{txt}      ({stata "dasp_examples ex_povsp_03"    :example 3: click to run in command window})

{p 0 4} {cmd:Example 4:} The moves between 1991 and 1995, the third and the fifth visit. {p_end}

sysuse china_rur, clear
povsp pccon87 pccon89 pccon91 pccon93 pccon95 pccon97 pccon99 pccon01, pline(1) hsize(hs) trans(3 5)

{txt}      ({stata "dasp_examples ex_povsp_04"    :example 4: click to run in command window})

{title:Reference(s)}
{p 4 8} Bane, Mary Jo, and David T. Ellwood (1986). "Slipping into and out of Poverty: The
Dynamics of Spells", Journal of Human Resources, 21(1), pp. 1-23.{p_end}
{p 4 8} Baulch, Bob, and John Hoddinott (2000). "Economic Mobility and Poverty Dynamics in
Developing Countries", Journal of Development Studies, 36(6), pp. 1-24.{p_end}

{title:See also}
{p 4 8} {help dtcpov}: chronic and transient poverty, measured by the average income.
{help povul}: vulnerability to poverty, from one survey.{p_end}

{title:Authors}
Abdelkrim Araar

{title:Contact}
If you note any problems, please contact {bf:Abdelkrim Araar:} {browse "mailto:aabd@ecn.ulaval.ca"}
