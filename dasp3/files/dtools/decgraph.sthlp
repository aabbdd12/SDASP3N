{smcl}
{* 22dec2026}{...}
{hline}
{hi:DASP 3.10: Distributive Analysis Stata Package}{right:{bf:PEP}}
help for {hi:decgraph}
{hline}

{title:Title}

{p2colset 5 14 16 2}{...}
{p2col:{bf:decgraph} {hline 2}}The parts of a total, in a graph{p_end}
{p2colreset}{...}


{marker syntax}{...}
{title:Syntax}

{p 8 14 2}
{cmd:decgraph} {it:type} {varlist} {ifin}{cmd:,} {opth nam:es(varname)} [{it:options}]

{p 4 4 2}
{it:type} is {cmd:hist}, {cmd:square}, {cmd:pie}, {cmd:ring}, {cmd:waterfall}, {cmd:area} or {cmd:bars}. {it:varlist} gives the
values of the parts: one observation is one part of the graph.{p_end}

{synoptset 26 tabbed}{...}
{synopthdr}
{synoptline}
{syntab:The parts}
{p2coldent:* {opth nam:es(varname)}}the names of the parts{p_end}
{synopt:{opt gval(legend|graph)}}where the shares are written{p_end}
{synopt:{opt keep:order}}histogram: the parts in the order of the data{p_end}
{synopt:{opt center("a" "b")}}ring: the text in the middle{p_end}
{synopt:{opt start(#)}}waterfall: the first total; default 0{p_end}
{synopt:{opt first(text)} {opt last(text)}}waterfall: the names of the two totals{p_end}
{synopt:{opt sort}}waterfall: the largest part first{p_end}
{synopt:{opth sha:res(varname)}}rectangles: the share of each group in the population{p_end}

{syntab:The graph}
{synopt:{opt gcol(soft|vivid|gray #)}}the colours, and their intensity from 1 to 100; default {cmd:soft}{p_end}
{synopt:{opt sgra(filename)}}save the graph{p_end}
{synopt:{opt egra(filename)}}export the graph as an image{p_end}
{synoptline}
{p 4 6 2}* This option is required.{p_end}


{marker description}{...}
{title:Description}

{pstd}
The decompositions of DASP draw their results with the option {cmd:dgra()}. {cmd:decgraph} draws yours in the same way: the spending
of seven groups, a budget, the results of another command, or numbers that you type. You can use it in your own programs.{p_end}

{pstd}
Section 13.13 of the {browse "https://aabbdd12.github.io/SDASP3N/manual/DASP_MANUAL_V310.pdf#page=321":DASP 3.10 manual} gives the examples.{p_end}

{marker options}{...}
{title:Options}

{dlgtab:The types}

{phang}
{cmd:hist}: one horizontal bar for each part, the largest first. A part can be negative. With two to four variables, their
bars are side by side: the graph of a comparison.{p_end}

{phang}
{cmd:square}: one rectangle for each part; its area is the share. {cmd:pie}: a pie. {cmd:ring}: a ring; with several
variables, one ring for each; after 10 parts, the smallest ones are joined.{p_end}

{phang}
{cmd:waterfall}: from a first total to a last one; the parts can be negative. {cmd:area}: one rectangle for each group,
with its width, its height and its area. {cmd:bars}: one bar of 100% for each variable.{p_end}

{dlgtab:The parts}

{phang}
{opth names(varname)} gives the names of the parts: a string variable, or a variable with value labels. It is
required.{p_end}

{phang}
{opt gval(legend|graph)} says where the shares are written: in the legend, or on the graph. By default, on the graph with
{cmd:square}, and in the legend with the others.{p_end}

{phang}
{opt keeporder}: with {cmd:hist}, the parts in the order of the data, for example quintiles, in the place of the largest
first.{p_end}

{phang}
{opt center("a" "b")}: with {cmd:ring}, the text in the middle, one or two lines.{p_end}

{phang}
{opt start(#)}, {opt first(text)}, {opt last(text)} and {opt sort}: with {cmd:waterfall}, the first total (the last one is
calculated), the names of the two totals ({it:Start} and {it:Total} by default), and the largest part first.{p_end}

{phang}
{opth shares(varname)}: with {cmd:area}, the share of each group in the population. It is required with {cmd:area}.{p_end}

{dlgtab:The graph}

{phang}
{opt gcol(soft|vivid|gray #)} gives the colours: {cmd:soft}, the default; {cmd:vivid}; or {cmd:gray}, for printing. A number from
1 to 100 is their intensity: {cmd:gcol(soft 60)}; alone, it is for the vivid colours.{p_end}

{phang}
{opt sgra(filename)} saves the graph in the Stata format (*.gph); {opt egra(filename)} exports it (*.png, *.pdf, *.eps...).{p_end}

{phang}
The options of {help twoway_options} are accepted, for example {cmd:title()}, {cmd:xtitle()} or {cmd:ytitle()}.{p_end}


{marker remarks}{...}
{title:Remarks}

{pstd}
The values are amounts, or shares: the command calculates the shares. To draw the parts of the households of a survey, add them up
by group first, with {help collapse}.{p_end}


{marker results}{...}
{title:Stored results}

{pstd}
{cmd:decgraph} stores in {cmd:r()}: {cmd:r(N)}, the number of parts; {cmd:r(end)}, with {cmd:waterfall}, the last total;
{cmd:r(mean)}, with {cmd:area}, the mean of the population.{p_end}

{marker examples}{...}
{title:Examples}

{p 4 4 2}Each example runs by a click on the blue links under it: in the Command window, or in the dialog box filled with the same options.{p_end}

{p 0 4}{cmd:Example 1:}  The expenditures of the socio-economic groups, in a ring.{p_end}

sysuse bkf94I, clear
collapse (sum) totexp [pw=weight], by(gse)
decgraph ring totexp, names(gse) center("Expenditures" "Burkina Faso, 1994")

{txt}      (Example 1: {stata "dasp_examples ex_decgraph_01":Run in Command Window})


{p 0 4}{cmd:Example 2:}  The changes of a headcount, in a waterfall.{p_end}

clear
set obs 3
gen str12 source = word("Wages Farming Prices", _n)
matrix C = (-15, -9.5, 4)
gen change = C[1,_n]
decgraph waterfall change, names(source) start(60) first("1994") last("1998") ytitle("Headcount (%)")

{txt}      (Example 2: {stata "dasp_examples ex_decgraph_02":Run in Command Window})


{p 0 4}{cmd:Example 3:}  Two series, side by side: the shares of the population and of the expenditures.{p_end}

sysuse bkf94I, clear
gen persons = weight*size
gen income = persons*exppc
collapse (sum) persons income, by(gse)
egen tp = total(persons)
egen ti = total(income)
replace persons = 100*persons/tp
replace income = 100*income/ti
label var persons "Share of the population"
label var income "Share of the expenditures"
decgraph hist persons income, names(gse) xtitle("%")

{txt}      (Example 3: {stata "dasp_examples ex_decgraph_03":Run in Command Window})


{marker authors}{...}
{title:Authors}

{pstd}
Abdelkrim Araar{p_end}

{pstd}
For a problem or a question, write to {browse "mailto:aabd@ecn.ulaval.ca":Abdelkrim Araar}.{p_end}
