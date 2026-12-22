{smcl}
{* December 2026}{...}
{hline}
{hi:DASP 3.10 : Distributive Analysis Stata Package}{right:{bf:PEP}}
help for {hi:datest }{right:Dialog box:  {bf:{dialog datest}}}
{hline}

{title:Test of an estimate}

{p 8 12}{cmd:datest}  {it:#}{cmd:,} {cmd:EST(}{it:real}{cmd:)} {cmd:STE(}{it:real}{cmd:)} [ {cmd:SLEVEL(}{it:real}{cmd:)} {cmd:DIST(}{it:string}{cmd:)} {cmd:DF(}{it:int}{cmd:)}
{cmd:CONF(}{it:string}{cmd:)} {cmd:DGRA(}{it:int}{cmd:)} {cmd:SGRA(}{it:string}{cmd:)} {cmd:EGRA(}{it:string}{cmd:)} ] {p_end}

{title:Version} 15.0 and higher.

{title:Description}

{p}{cmd:datest} tests an estimate from two numbers: the estimate and its standard error, read in a table or in a report. {it:#} is the value to test. The command needs no data. {p_end}

{p}The statistic is (estimate - #)/standard error. The three tests are shown, each one with its probability: the estimate is not greater than #, it is equal to #, it is not lower than #. H0 is
rejected when the probability is lower than the level of significance. {p_end}

{p}The results are kept in r(): r(z) or r(t), r(p), r(p_l), r(p_u), r(lb) and r(ub). {p_end}


{title:Options}

{p 0 4} {cmdab:est}    The estimate. This option is required. {p_end}

{p 0 4} {cmdab:ste}    Its standard error. This option is required. {p_end}

{p 0 4} {cmdab:slevel}    The level of significance, in percent: 5 by default. {p_end}

{p 0 4} {cmdab:dist}    The distribution: "norm" (the default), the normal one; "tstud", Student. {p_end}

{p 0 4} {cmdab:df}    The degrees of freedom of Student. With this option, dist(tstud) is not needed. {p_end}

{p 0 4} {cmdab:conf}    The type of the confidence interval: "ts" (two-sided, the default), "lb" (lower bound) or "ub" (upper bound). {p_end}

{p 0 4} {cmdab:dgra}    If option "1" is selected, the graph: the distribution of the estimate, the part outside the confidence interval, and the value tested. {p_end}

{p 0 4} {cmdab:sgra}    To save the graph in the format of Stata (*.gph), give the name of the file. {p_end}

{p 0 4} {cmdab:egra}    To export the graph in another format, give the name of the file with its extension, for example fig.png, fig.pdf or fig.emf. {p_end}


{title:Examples}

{p 4 4 2}Each example runs by a click on the blue links under it: in the Command window, or in the dialog box filled with the same options.{p_end}

{p 0 4}{cmd:Example 1:}  Is the headcount equal to 0.40? A test from an estimate and its standard error.{p_end}

datest 0.40, est(0.4446) ste(0.0161)

{txt}      ({stata "dasp_examples ex_datest_01"    :example 1: click to run in command window})
{txt}      ({stata "dasp_examples ex_datest_db_01" :example 1: click to run in dialog box})


{p 0 4}{cmd:Example 2:}  The same with 429 degrees of freedom, with a graph.{p_end}

datest 0.40, est(0.4446) ste(0.0161) df(429) dgra(1)

{txt}      ({stata "dasp_examples ex_datest_02"    :example 2: click to run in command window})
{txt}      ({stata "dasp_examples ex_datest_db_02" :example 2: click to run in dialog box})

{title:Authors}
Abdelkrim Araar
Jean-Yves Duclos


{title:Contact}
If you note any problems, please contact {bf:Abdelkrim Araar:} {browse "mailto:aabd@ecn.ulaval.ca"}
