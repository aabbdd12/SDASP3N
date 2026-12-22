{smcl}
{* December 2026}{...}
{hline}
{hi:DASP 3.10 : Distributive Analysis Stata Package}{right:{bf:PEP}}
help for {hi:decgraph}
{hline}

{title:The graphs of the decompositions, for your own results}

{p 8 10}{cmd:decgraph} {cmd:ring} {it:varlist} [{it:if}] [{it:in}]{cmd:,} {cmd:NAMes(}{it:varname}{cmd:)} [ {cmd:CENTER(}{it:"line 1" "line 2"}{cmd:)} {cmd:GVAL(}{it:string}{cmd:)} {it:common options} ]{p_end}

{p 8 10}{cmd:decgraph} {cmd:square} {it:varname} [{it:if}] [{it:in}]{cmd:,} {cmd:NAMes(}{it:varname}{cmd:)} [ {cmd:GVAL(}{it:string}{cmd:)} {it:common options} ]{p_end}

{p 8 10}{cmd:decgraph} {cmd:pie} {it:varlist} [{it:if}] [{it:in}]{cmd:,} {cmd:NAMes(}{it:varname}{cmd:)} [ {cmd:GVAL(}{it:string}{cmd:)} {it:common options} ]{p_end}

{p 8 10}{cmd:decgraph} {cmd:hist} {it:varlist} [{it:if}] [{it:in}]{cmd:,} {cmd:NAMes(}{it:varname}{cmd:)} [ {cmd:KEEPorder} {it:common options} ]{p_end}

{p 8 10}{cmd:decgraph} {cmd:waterfall} {it:varname} [{it:if}] [{it:in}]{cmd:,} {cmd:NAMes(}{it:varname}{cmd:)} [ {cmd:START(}{it:#}{cmd:)} {cmd:FIRST(}{it:string}{cmd:)} {cmd:LAST(}{it:string}{cmd:)} {cmd:SORT} {it:common options} ]{p_end}

{p 8 10}{cmd:decgraph} {cmd:area} {it:varname} [{it:if}] [{it:in}]{cmd:,} {cmd:NAMes(}{it:varname}{cmd:)} {cmd:SHAres(}{it:varname}{cmd:)} [ {cmd:GVAL(}{it:string}{cmd:)} {it:common options} ]{p_end}

{p 8 10}{cmd:decgraph} {cmd:bars} {it:varlist} [{it:if}] [{it:in}]{cmd:,} {cmd:NAMes(}{it:varname}{cmd:)} [ {it:common options} ]{p_end}

{title:Version} 15.0 and higher.

{title:Description}

{p}{cmd:decgraph} draws the numbers that are in the data, as the decompositions of DASP do with the option {cmd:dgra()}. One observation is one part of the graph: one group, one source of income, one
dimension. Use {help collapse} first if the data are the households. {p_end}

{p 4 8}{inp:. ring}        a ring. The parts go from the largest to the smallest, with their shares. With more than 10 parts, the smallest ones are joined. Several variables: one ring for each.{p_end}
{p 4 8}{inp:. pie}         the same, without the hole in the middle.{p_end}
{p 4 8}{inp:. hist}        one horizontal bar for each part, the largest first, with its value. A part can be negative. Two to four variables: their bars side by side, to compare them.{p_end}
{p 4 8}{inp:. square}      one rectangle for each part; its area is its share (a treemap). Useful with many parts.{p_end}
{p 4 8}{inp:. waterfall}   from a first total to a last one, one bar for each part. A part can be negative.{p_end}
{p 4 8}{inp:. area}        one rectangle for each group. Its width is the share of the population, its height the index, and its area the contribution.{p_end}
{p 4 8}{inp:. bars}        one bar of 100% for each variable, divided among the parts.{p_end}

{title:Options}

{p 2 8} {cmd:names}    The variable with the names of the parts: a string variable, or a numeric variable with value labels. {p_end}

{p 2 8} {cmd:center}   ring: the text in the middle of the ring, one or two lines between quotes. {p_end}

{p 2 8} {cmd:gval}     ring, pie, square, area: where the shares are written: gval(legend), in the legend; or gval(graph), on the graph. By default, on the graph with square, and in the legend with
the others. A part that is too small for its number keeps it in the legend. {p_end}

{p 2 8} {cmd:keeporder}   hist: the parts in the order of the data, for example quintiles. By default, the largest value of the first variable comes first. {p_end}

{p 2 8} {cmd:start}    waterfall: the first total. By default, 0. The last total is the first one plus all the parts. {p_end}

{p 2 8} {cmd:first}, {cmd:last}   waterfall: the names of the two totals. {p_end}

{p 2 8} {cmd:sort}     waterfall: the parts from the largest to the smallest. {p_end}

{p 2 8} {cmd:shares}   area: the variable with the share of each group in the population. {p_end}

{p 2 4} {it:Common options:} {p_end}

{p 2 8} {cmd:title}, {cmd:ytitle}, {cmd:xtitle}   The titles. {p_end}

{p 2 8} {cmd:gcol}     The colours: gcol(soft), by default; gcol(vivid); or gcol(gray), for printing. A number from 1 to 100 is their intensity, and 100 the full colour: gcol(soft 60), or gcol(60) for the vivid colours. {p_end}

{p 2 8} {cmd:sgra}     To save the graph in Stata format (*.gph), indicate the name of the file. {p_end}

{p 2 8} {cmd:egra}     To export the graph (*.png, *.pdf, *.eps...), indicate the name of the file. {p_end}

{p 2 8} The options of {help twoway} are accepted too. {p_end}

{title:Stored results}

{p 2 4} {cmd:r(N)}: the number of parts; {cmd:r(end)}: waterfall, the last total; {cmd:r(mean)}: area, the mean of the population. {p_end}

{title:Examples}

{p 4 4 2}Each example runs by a click on the blue links under it: in the Command window, or in the dialog box filled with the same options.{p_end}

{p 0 4}{cmd:Example 1:}  The expenditures of the socio-economic groups, in a ring.{p_end}

sysuse bkf94I, clear
collapse (sum) totexp [pw=weight], by(gse)
decgraph ring totexp, names(gse) center("Expenditures" "Burkina Faso, 1994")

{txt}      ({stata "dasp_examples ex_decgraph_01"    :example 1: click to run in command window})


{p 0 4}{cmd:Example 2:}  The changes of a headcount, in a waterfall.{p_end}

clear
set obs 3
gen str12 source = word("Wages Farming Prices", _n)
matrix C = (-15, -9.5, 4)
gen change = C[1,_n]
decgraph waterfall change, names(source) start(60) first("1994") last("1998") ytitle("Headcount (%)")

{txt}      ({stata "dasp_examples ex_decgraph_02"    :example 2: click to run in command window})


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

{txt}      ({stata "dasp_examples ex_decgraph_03"    :example 3: click to run in command window})

{title:Authors}
Abdelkrim Araar

{title:Contact}
If you note any problems, please contact {bf:Abdelkrim Araar:} {browse "mailto:aabd@ecn.ulaval.ca"}
