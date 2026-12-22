{smcl}
{* December 2026}{...}
{hline}
{hi:DASP 3.10 : Distributive Analysis Stata Package}{right:{bf:PEP}}
help for {hi:iprog }{right:Dialog box:  {bf:{dialog iprog}}}
{hline}

{title:Progressivity indices (Kakwani and Reynolds-Smolensky)}

{p 8 12}{cmd:iprog}  {it:varlist}{cmd:,} {cmd:GINC(}{it:varname}{cmd:)} [ {cmd:TYPE(}{it:string}{cmd:)} {cmd:INDEX(}{it:string}{cmd:)} {cmd:HSize(}{it:varname}{cmd:)} {cmd:HGroup(}{it:varname}{cmd:)}
{cmd:ETHIC(}{it:string}{cmd:)} {cmd:LEVEL(}{it:real}{cmd:)} {cmd:CONF(}{it:string}{cmd:)} {cmd:DEC(}{it:int}{cmd:)} ] {p_end}

{title:Version} 15.0 and higher.

{title:Description}

{p}{cmd:iprog} estimates the progressivity of taxes or of transfers. {it:varlist} is the list of the taxes, or of the transfers. {p_end}

{p}X is the gross income, T a tax and B a transfer; G is the Gini index and C the concentration index, with the ranks of X. A positive index: the tax, or the transfer, is progressive. {p_end}

{p}Index of Kakwani: is the burden of the tax more concentrated among the rich than the income is? {p_end}

{p 4 8}{inp:tax:        K = C(T) - G(X)}{p_end}
{p 4 8}{inp:transfer:   K = G(X) - C(B)}{p_end}

{p}Index of Reynolds-Smolensky: by how much does the tax, or the transfer, reduce inequality, the ranks of the households being those of X? {p_end}

{p 4 8}{inp:tax:        RS = G(X) - C(X-T)}{p_end}
{p 4 8}{inp:transfer:   RS = G(X) - C(X+B)}{p_end}

{p}The two are linked by the average rate t (the tax over the income): RS = K t/(1-t). For a transfer of average rate b, RS = K b/(1+b). {p_end}


{title:Options}

{p 0 4} {cmdab:ginc}    The gross income (X), which ranks the households. This option is required. {p_end}

{p 0 4} {cmdab:type}    By default, "t": the components are taxes. Select "b" for transfers (benefits). {p_end}

{p 0 4} {cmdab:index}    By default, "ka": the index of Kakwani. Select "rs" for the index of Reynolds-Smolensky. {p_end}

{p 0 4} {cmdab:hsize}    Household size. For example, to compute inequality at the individual level, one will want to weight household-level observations by household size (in addition to sampling
weights, best set in survey design). {p_end}

{p 0 4} {cmdab:hgroup}    A variable of groups: one row for each group, and the row of the population, for the first variable of the list. gobs() is the former name of this option. {p_end}

{p 0 4} {cmdab:ethic}    The households with the same value of the ranking variable. By default, they keep the order of the data. With ethic(balanced), they receive the same rank: the share of the
population with a lower value, plus half of the share of the population with this value. They share their ethical weights: the result does not depend on the order of the data. {p_end}

{p 0 4} {cmdab:level}    The confidence level, in percent: 95 by default. {p_end}

{p 0 4} {cmdab:conf}    The type of the confidence interval: "ts" (two-sided, the default), "lb" (lower bound) or "ub" (upper bound). {p_end}

{p 0 4} {cmdab:dec}    The number of decimals in the table: 6 by default. {p_end}


{title:Examples}

{p 4 4 2}Each example runs by a click on the blue links under it: in the Command window, or in the dialog box filled with the same options.{p_end}

{p 0 4}{cmd:Example 1:}  The progressivity indices of the tax.{p_end}

sysuse can6, clear
iprog T, ginc(X)

{txt}      ({stata "dasp_examples ex_iprog_01"    :example 1: click to run in command window})
{txt}      ({stata "dasp_examples ex_iprog_db_01" :example 1: click to run in dialog box})


{p 0 4}{cmd:Example 2:}  The progressivity indices of the three transfers.{p_end}

sysuse can6, clear
iprog B1 B2 B3, ginc(X) type(b)

{txt}      ({stata "dasp_examples ex_iprog_02"    :example 2: click to run in command window})
{txt}      ({stata "dasp_examples ex_iprog_db_02" :example 2: click to run in dialog box})


{p 0 4}{cmd:Example 3:}  The same, by the index of Reynolds and Smolensky.{p_end}

sysuse can6, clear
iprog B1 B2 B3, ginc(X) type(b) index(rs)

{txt}      ({stata "dasp_examples ex_iprog_03"    :example 3: click to run in command window})
{txt}      ({stata "dasp_examples ex_iprog_db_03" :example 3: click to run in dialog box})

{title:Authors}
Abdelkrim Araar
Jean-Yves Duclos


{title:Contact}
If you note any problems, please contact {bf:Abdelkrim Araar:} {browse "mailto:aabd@ecn.ulaval.ca"}
