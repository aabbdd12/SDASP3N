{smcl}
{* 22dec2026}{...}
{hline}
{hi:DASP 3.10: Distributive Analysis Stata Package}{right:{bf:PEP}}
help for {hi:indgraph}
{hline}

{title:Title}

{p2colset 5 14 16 2}{...}
{p2col:{bf:indgraph} {hline 2}}An index across groups, in a graph{p_end}
{p2colreset}{...}


{marker syntax}{...}
{title:Syntax}

{p 8 14 2}
{cmd:indgraph} {it:type} {cmd:using} {it:file} [{it:file} ...] [{cmd:,} {it:options}]

{p 8 18 2}
{cmd:indgraph} {it:type} {varlist} {ifin}{cmd:,} {opth nam:es(varname)} [{it:options}]

{p 4 4 2}
{it:type} is {cmd:ci} (the estimate and its confidence interval), {cmd:hbar} (horizontal bars) or {cmd:bar} (vertical bars). With
{cmd:using}, one to four files made by the option {cmd:sres()} of a command. With a {it:varlist}, one observation is one line of the
graph: with {cmd:ci}, three variables for each series, the estimate, the lower bound and the upper bound; with the bars, one
variable for each series.{p_end}

{synoptset 26 tabbed}{...}
{synopthdr}
{synoptline}
{syntab:The data}
{p2coldent:* {opth nam:es(varname)}}the names of the groups, with a {it:varlist}{p_end}
{synopt:{opt tot:al(name)}}the line of the population{p_end}
{synopt:{opt ser:ies("a" "b")}}the names of the series in the legend{p_end}
{synopt:{opth bou:nds(varlist)}}with the bars: the lower and the upper bound of each series{p_end}
{synopt:{opt iname(text)}}the name of the index, on the axis{p_end}

{syntab:The graph}
{synopt:{opt keep:order}}the groups in the order of the data{p_end}
{synopt:{opt inte:rval}}with the bars: the confidence intervals too{p_end}
{synopt:{opt zero}}the estimates are differences{p_end}
{synopt:{opt pos:itive}}the index cannot be negative{p_end}
{synopt:{opt noval:ues}}without the numbers{p_end}
{synopt:{opt lev:el(#)}}the level written under the graph; default 95{p_end}
{synopt:{opt gcol(soft|vivid|gray #)}}the colours, and their intensity from 1 to 100; default {cmd:soft}{p_end}
{synopt:{opt sgra(filename)}}save the graph{p_end}
{synopt:{opt egra(filename)}}export the graph as an image{p_end}
{synoptline}
{p 4 6 2}* This option is required with a {it:varlist}.{p_end}


{marker description}{...}
{title:Description}

{pstd}
A table of indices raises two questions. Which groups are above the population? And how precise is each estimate?
{cmd:indgraph} answers them in one graph. It draws an index for each group, or the difference between two indices.{p_end}

{pstd}
Ten commands also draw these graphs themselves, with the option {cmd:dgra()}: {help ipov}, {help ineq}, {help ipola}, {help imean},
{help iprop} and {help quinsh} for an index, {help dipov}, {help dineq}, {help dimean} and {help diprop} for a difference. Use
{cmd:indgraph} to put several series in one graph, for example two years, or to draw your own numbers.{p_end}

{pstd}
This is not a box plot. The graph shows one number for each group, the index, and the precision of its estimate. A wide line does
not mean that the group is unequal: it means that the sample says little about this group.{p_end}

{pstd}
Section 13.14 of the {browse "https://aabbdd12.github.io/SDASP3N/manual/DASP_MANUAL_V310.pdf#page=324":DASP 3.10 manual} gives the examples.{p_end}

{marker options}{...}
{title:Options}

{dlgtab:The data}

{phang}
{opth names(varname)} gives the names of the groups: a string variable, or a variable with value labels. It is required
with a {it:varlist}, and not used with {cmd:using}.{p_end}

{phang}
{opt total(name)} gives the name of the line of the population, put apart with its dashed line. With {cmd:using}, it is
found in the files.{p_end}

{phang}
{opt series("a" "b")} gives the names of the series in the legend. By default, the labels of the variables, or the names
of the files.{p_end}

{phang}
{opth bounds(varlist)}: with {cmd:hbar} and {cmd:bar} and a {it:varlist}, the lower and the upper bound of each
series.{p_end}

{phang}
{opt iname(text)} is the name of the index, written on the axis. With {cmd:using}, it comes from the files.{p_end}

{dlgtab:The graph}

{phang}
{opt keeporder}: the groups in the order of the data, for example quintiles, in the place of the largest first.{p_end}

{phang}
{opt interval}: with the bars, the confidence intervals are drawn on them.{p_end}

{phang}
{opt zero}: the estimates are differences; a line marks zero. With {cmd:using}, the files say it.{p_end}

{phang}
{opt positive}: the index cannot be negative, such as a headcount or a Gini index; the axis does not go below 0, and an
interval that goes a little below is cut at 0. With {cmd:using}, the files say it.{p_end}

{phang}
{opt novalues}: the graph without the numbers.{p_end}

{phang}
{opt level(#)} is the level of the intervals, written under the graph: 95 by default. With {cmd:using}, it is the level of
the files.{p_end}

{phang}
{opt gcol(soft|vivid|gray #)} gives the colours: {cmd:soft}, the default; {cmd:vivid}; or {cmd:gray}, for printing. A number from
1 to 100 is their intensity: {cmd:gcol(soft 60)}; alone, it is for the vivid colours.{p_end}

{phang}
{opt sgra(filename)} saves the graph in the Stata format (*.gph); {opt egra(filename)} exports it (*.png, *.pdf, *.eps...).{p_end}

{phang}
The options of {help twoway_options} are accepted, for example {cmd:title()} or {cmd:xtitle()}.{p_end}


{marker remarks}{...}
{title:Remarks}

{pstd}
Two lines that do not overlap show a real difference between two surveys. Two lines that overlap leave the question open: the
difference can be significant or not. To answer, test it with {help dipov} or {help dineq}.{p_end}

{pstd}
With {cmd:conf(lb)} or {cmd:conf(ub)} in the command that made the file, an interval has only one bound. The graph shows an arrow: it
begins at this bound, goes through the estimate, and has no limit on the other side.{p_end}

{pstd}
With one series, each variable of groups has its colour, for its lines and for the names of its groups; the population is in
black. With several series, each series has its colour.{p_end}


{marker results}{...}
{title:Stored results}

{pstd}
{cmd:indgraph} stores in {cmd:r()}: {cmd:r(N)}, the number of lines of the graph.{p_end}

{marker examples}{...}
{title:Examples}

{p 4 4 2}Each example runs by a click on the blue links under it: in the Command window, or in the dialog box filled with the same options.{p_end}

{p 0 4}{cmd:Example 1:}  The headcounts of the groups in 1994 and 1998, with their confidence intervals.{p_end}

sysuse bkf94I, clear
ipov exppc, hsize(size) hgroup(gse) alpha(0) pline(41099) sres(y94)
sysuse bkf98I, clear
ipov exppcz, hsize(size) hgroup(gse) alpha(0) pline(41099) sres(y98)
indgraph ci using y94 y98, series("1994" "1998")

{txt}      (Example 1: {stata "dasp_examples ex_indgraph_01":Run in Command Window})


{p 0 4}{cmd:Example 2:}  The same, in horizontal bars.{p_end}

sysuse bkf94I, clear
ipov exppc, hsize(size) hgroup(gse) alpha(0) pline(41099) sres(y94)
sysuse bkf98I, clear
ipov exppcz, hsize(size) hgroup(gse) alpha(0) pline(41099) sres(y98)
indgraph hbar using y94 y98, series("1994" "1998")

{txt}      (Example 2: {stata "dasp_examples ex_indgraph_02":Run in Command Window})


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

{txt}      (Example 3: {stata "dasp_examples ex_indgraph_03":Run in Command Window})


{p 0 4}{cmd:Example 4:}  Three estimates and their confidence intervals, typed in.{p_end}

clear
set obs 3
gen str12 country = "Country " + word("A B C", _n)
matrix E = (35, 33, 37 \ 42, 40, 44 \ 48, 44, 52)
gen est = E[_n,1]
gen lb = E[_n,2]
gen ub = E[_n,3]
indgraph ci est lb ub, names(country) xtitle("Gini index (%)")

{txt}      (Example 4: {stata "dasp_examples ex_indgraph_04":Run in Command Window})


{marker authors}{...}
{title:Authors}

{pstd}
Abdelkrim Araar{p_end}

{pstd}
For a problem or a question, write to {browse "mailto:aabd@ecn.ulaval.ca":Abdelkrim Araar}.{p_end}
