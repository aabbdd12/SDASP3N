{smcl}
{* December 2026}{...}
{hline}
{hi:DASP 3.10 : Distributive Analysis Stata Package}{right:{bf:PEP}}
help for {hi:domineq }{right:Dialog box:  {bf:{dialog domineq}}}
{hline}

{title:Inequality dominance}

{p 8 12}{cmd:domineq}  {it:var1 var2}{cmd:,} [ {cmd:FILE1(}{it:string}{cmd:)} {cmd:FILE2(}{it:string}{cmd:)} {cmd:HSize1(}{it:varname}{cmd:)} {cmd:HSize2(}{it:varname}{cmd:)}
{cmd:COND1(}{it:string}{cmd:)} {cmd:COND2(}{it:string}{cmd:)} {cmd:RANK1(}{it:varname}{cmd:)} {cmd:RANK2(}{it:varname}{cmd:)} {cmd:TYPE(}{it:string}{cmd:)} {cmd:ETHIC(}{it:string}{cmd:)}
{cmd:DEC(}{it:int}{cmd:)} ] {p_end}

{title:Version} 15.0 and higher.

{title:Description}

{p}{cmd:domineq} compares two Lorenz curves, or two concentration curves, for all the percentiles, and gives the percentiles at which they cross. {it:var1} is the variable of the first curve, {it:var2} that of the second one. {p_end}

{p}When the Lorenz curve of distribution 1 is below that of distribution 2 for all the percentiles, distribution 1 is more unequal: this is true for the Gini index and for all the usual indices of
inequality. With type(gen), the distribution with the higher generalised Lorenz curve has more welfare. {p_end}

{p}With rank1() or rank2(), the curve is a concentration curve: for example, the concentration curve of a tax below the Lorenz curve of the gross income shows a progressive tax. {p_end}

{p}The table has one row for each range of percentiles with the same ranking. The results are kept in r(): r(n_inter), the number of intersections, and r(ranges), the matrix of the ranges (from, to,
the lower curve: 1, 2, or 0 for the same curves). {p_end}


{title:Options}

{p 0 4} {cmdab:file1}    The data of the first distribution: a stored file, or the name of an open frame (Stata 16 or higher). By default, the data in memory are used as they are, with the changes that are not saved. {p_end}

{p 0 4} {cmdab:file2}    The data of the second distribution: a stored file, or the name of an open frame (Stata 16 or higher). By default, the data in memory are used as they are, with the changes that are not saved. {p_end}

{p 0 4} {cmdab:hsize1}    Household size for the first distribution, to count persons rather than households (the sampling weight comes from {help svyset}). {p_end}

{p 0 4} {cmdab:hsize2}    Household size for the second distribution, to count persons rather than households (the sampling weight comes from {help svyset}). {p_end}

{p 0 4} {cmdab:cond1}    A condition that selects a part of the first distribution, for example cond1(zone==1). {p_end}

{p 0 4} {cmdab:cond2}    A condition that selects a part of the second distribution, for example cond2(zone==2). {p_end}

{p 0 4} {cmdab:rank1}    The variable that ranks the households of the first distribution: its curve is then a concentration curve. {p_end}

{p 0 4} {cmdab:rank2}    The variable that ranks the households of the second distribution. {p_end}

{p 0 4} {cmdab:type}    The curves: "nor" (the default), the Lorenz curves; "gen", the generalised Lorenz curves (the Lorenz curve times the mean); "abs", the absolute Lorenz curves (the shares of the gaps to the mean). {p_end}

{p 0 4} {cmdab:ethic}    The households with the same value of the ranking variable. By default, they keep the order of the data. With ethic(balanced), they receive the same rank: the share of the
population with a lower value, plus half of the share of the population with this value. They share their ethical weights: the result does not depend on the order of the data. {p_end}

{p 0 4} {cmdab:dec}    The number of decimals in the table: 3 by default. {p_end}


{title:Examples}

{p 4 4 2}Each example runs by a click on the blue links under it: in the Command window, or in the dialog box filled with the same options.{p_end}

{p 0 4}{cmd:Example 1:}  Inequality dominance between 1994 and 1998: the Lorenz curves.{p_end}

sysuse bkf94I, clear
save file_1994, replace
sysuse bkf98I, clear
save file_1998, replace
domineq exppc exppcz, file1(file_1994) hsize1(size) file2(file_1998) hsize2(size)

{txt}      ({stata "dasp_examples ex_domineq_01"    :example 1: click to run in command window})
{txt}      ({stata "dasp_examples ex_domineq_db_01" :example 1: click to run in dialog box})


{p 0 4}{cmd:Example 2:}  The same with the generalised Lorenz curves.{p_end}

sysuse bkf94I, clear
save file_1994, replace
sysuse bkf98I, clear
save file_1998, replace
domineq exppc exppcz, file1(file_1994) hsize1(size) file2(file_1998) hsize2(size) type(gen)

{txt}      ({stata "dasp_examples ex_domineq_02"    :example 2: click to run in command window})
{txt}      ({stata "dasp_examples ex_domineq_db_02" :example 2: click to run in dialog box})


{p 0 4}{cmd:Example 3:}  Gross and net incomes in Canada.{p_end}

sysuse can6, clear
domineq X N

{txt}      ({stata "dasp_examples ex_domineq_03"    :example 3: click to run in command window})
{txt}      ({stata "dasp_examples ex_domineq_db_03" :example 3: click to run in dialog box})


{p 0 4}{cmd:Example 4:}  The concentration curve of the tax against the Lorenz curve of the gross income.{p_end}

sysuse can6, clear
domineq T X, rank1(X)

{txt}      ({stata "dasp_examples ex_domineq_04"    :example 4: click to run in command window})
{txt}      ({stata "dasp_examples ex_domineq_db_04" :example 4: click to run in dialog box})

{title:Reference}
{p 4 8}Araar, Abdelkrim (2006),
{browse "https://papers.ssrn.com/sol3/papers.cfm?abstract_id=938555":Poverty, Inequality and Stochastic Dominance, Theory and Practice: Illustration with Burkina Faso Surveys}, CIRPEE Working Paper
06-34, Universite Laval.{p_end}



{title:Authors}
Abdelkrim Araar
Jean-Yves Duclos


{title:Contact}
If you note any problems, please contact {bf:Abdelkrim Araar:} {browse "mailto:aabd@ecn.ulaval.ca"}
