{smcl}
{* December 2026}{...}
{hline}
{hi:DASP 3.10 : Distributive Analysis Stata Package}{right:{bf:PEP}}
help for {hi:indgraph}
{hline}

{title:An index across groups: confidence intervals or bars}

{p 8 10}{cmd:indgraph} {cmd:ci} {it:est lb ub} [{it:est lb ub ...}] [{it:if}] [{it:in}]{cmd:,} {cmd:NAMes(}{it:varname}{cmd:)} [ {cmd:TOTal(}{it:string}{cmd:)} {it:common options} ]{p_end}

{p 8 10}{cmd:indgraph} {cmd:hbar} {it:est} [{it:est2 ...}] [{it:if}] [{it:in}]{cmd:,} {cmd:NAMes(}{it:varname}{cmd:)} [ {cmd:TOTal(}{it:string}{cmd:)} {cmd:BOUnds(}{it:lb ub} [{it:lb2 ub2 ...}]{cmd:)} {it:common options} ]{p_end}

{p 8 10}{cmd:indgraph} {cmd:bar} {it:est} [{it:est2 ...}] [{it:if}] [{it:in}]{cmd:,} {it:the same options}{p_end}

{p 8 10}{cmd:indgraph} {cmd:ci}|{cmd:hbar}|{cmd:bar} {cmd:using} {it:file1} [{it:file2} {it:file3} {it:file4}] [{cmd:,} {it:common options} ]{p_end}

{title:Version} 15.0 and higher.

{title:Description}

{p}{cmd:indgraph} draws an index, or a difference between two indices, for each group. {p_end}

{p 4 8}{inp:. ci}      a point and a line: the estimate and its confidence interval.{p_end}
{p 4 8}{inp:. hbar}    horizontal bars. With negative values (a difference), the bars go to the left, in another colour.{p_end}
{p 4 8}{inp:. bar}     vertical bars.{p_end}

{p}{cmd:indgraph} {cmd:ci} draws one line for each group: a point for the estimate of the index, and a line for its confidence interval. It shows which groups are above the population, and how precise
each estimate is. With several series (two years, two indices), their lines are side by side. {p_end}

{p 4 8}{inp:. est lb ub}   The variables of the data in memory: the estimate, the lower bound and the upper bound. One observation is one group. Three more variables for each other series, up to four series.{p_end}
{p 4 8}{inp:. est est2}    With {cmd:hbar} and {cmd:bar}, one variable for each series, up to six: for example the share of each group in the population, and its headcount.{p_end}
{p 4 8}{inp:. using}       The files made by the option {cmd:sres()} of {help ipov}, {help ineq}, {help imean}, {help iprop}, {help ipola}, {help dipov} and {help dineq}. One file is one series. A
group is found again in the other files by its code.{p_end}

{p}The commands {help ipov}, {help ineq}, {help imean}, {help iprop}, {help ipola}, {help dipov} and {help dineq} also draw these graphs themselves: {cmd:dgra(1)} for {cmd:ci}, {cmd:dgra(2)} for
{cmd:hbar}, {cmd:dgra(3)} for {cmd:bar}. {p_end}

{p}A one-sided interval (option conf(lb) or conf(ub) of these commands, or a missing bound in the data) is an arrow: it begins at its only bound, goes through the estimate, and has no limit on the other side. {p_end}

{title:Options}

{p 2 8} {cmd:names}    The variable with the names of the groups: a string variable, or a numeric variable with value labels. {p_end}

{p 2 8} {cmd:total}    The name of the observation of the population, for example total("Population"). It is drawn apart, at the end. With {cmd:using}, it is found automatically. {p_end}

{p 2 8} {cmd:bounds}   With {cmd:hbar} and {cmd:bar}: the lower and the upper bound of each series. The confidence intervals are drawn on the bars. {p_end}

{p 2 4} {it:Common options:} {p_end}

{p 2 8} {cmd:interval}   With {cmd:hbar} and {cmd:bar}, and {cmd:using}: the confidence intervals of the files are drawn on the bars. {p_end}

{p 2 8} {cmd:series}   The names of the series in the legend: series("1994" "1998"). By default, the labels of the variables {it:est}, or the names of the files. {p_end}

{p 2 8} {cmd:positive}   The index cannot be negative: the axis does not go below 0, and an interval that goes a little below is cut at 0. With {cmd:using}, the files say it: this is the case of the
headcount and of the Gini index, not of a difference. {p_end}

{p 2 8} {cmd:keeporder}   The groups in the order of the data, for example quintiles. By default, the largest estimate of the first series comes first. {p_end}

{p 2 8} {cmd:novalues}   Without the numbers at the right of the intervals. {p_end}

{p 2 8} {cmd:level}    The level written in the note under the graph. By default, 95. With {cmd:using}, it is the level of the files. {p_end}

{p 2 8} {cmd:title}, {cmd:ytitle}, {cmd:xtitle}   The titles. {p_end}

{p 2 8} {cmd:gcol}     The colours: gcol(soft), by default; gcol(vivid); or gcol(gray), for printing. A number from 1 to 100 is their intensity, and 100 the full colour: gcol(soft 60), or gcol(60) for
the vivid colours. With one series, each variable of groups has its colour, and the population is in black; with several series, each series has its colour. {p_end}

{p 2 8} {cmd:sgra}     To save the graph in Stata format (*.gph), indicate the name of the file. {p_end}

{p 2 8} {cmd:egra}     To export the graph (*.png, *.pdf, *.eps...), indicate the name of the file. {p_end}

{p 2 8} The options of {help twoway} are accepted too. {p_end}

{title:Remark}

{p}Two intervals that overlap do not prove that the difference between two groups, or two years, is zero. To test a difference, use {help dipov} or {help dineq}. {p_end}

{title:Stored results}

{p 2 4} {cmd:r(N)}: the number of lines of the graph. {p_end}

{title:Examples}

{p 4 4 2}Each example runs by a click on the blue links under it: in the Command window, or in the dialog box filled with the same options.{p_end}

{p 0 4}{cmd:Example 1:}  The headcounts of the groups in 1994 and 1998, with their confidence intervals.{p_end}

sysuse bkf94I, clear
ipov exppc, hsize(size) hgroup(gse) alpha(0) pline(41099) sres(y94)
sysuse bkf98I, clear
ipov exppcz, hsize(size) hgroup(gse) alpha(0) pline(41099) sres(y98)
indgraph ci using y94 y98, series("1994" "1998")

{txt}      ({stata "dasp_examples ex_indgraph_01"    :example 1: click to run in command window})


{p 0 4}{cmd:Example 2:}  The same, in horizontal bars.{p_end}

sysuse bkf94I, clear
ipov exppc, hsize(size) hgroup(gse) alpha(0) pline(41099) sres(y94)
sysuse bkf98I, clear
ipov exppcz, hsize(size) hgroup(gse) alpha(0) pline(41099) sres(y98)
indgraph hbar using y94 y98, series("1994" "1998")

{txt}      ({stata "dasp_examples ex_indgraph_02"    :example 2: click to run in command window})


{p 0 4}{cmd:Example 3:}  The share of each group in the population, and its headcount.{p_end}

sysuse bkf94I, clear
gen persons = weight*size
gen poor = persons*(exppc<41099)
collapse (sum) persons poor, by(gse)
gen head = 100*poor/persons
egen total = total(persons)
gen share = 100*persons/total
label var share "Share of the population (%)"
label var head "Headcount (%)"
indgraph bar share head, names(gse) ytitle("%")

{txt}      ({stata "dasp_examples ex_indgraph_03"    :example 3: click to run in command window})


{p 0 4}{cmd:Example 4:}  Three estimates and their confidence intervals, typed in.{p_end}

clear
set obs 3
gen str12 country = "Country " + word("A B C", _n)
matrix E = (35, 33, 37 \ 42, 40, 44 \ 48, 44, 52)
gen est = E[_n,1]
gen lb = E[_n,2]
gen ub = E[_n,3]
indgraph ci est lb ub, names(country) xtitle("Gini index (%)")

{txt}      ({stata "dasp_examples ex_indgraph_04"    :example 4: click to run in command window})

{title:Authors}
Abdelkrim Araar

{title:Contact}
If you note any problems, please contact {bf:Abdelkrim Araar:} {browse "mailto:aabd@ecn.ulaval.ca"}
