
{smcl}
{* August 2021}{...}
{hline}
{hi:DASP 3.10 : Distributive Analysis Stata Package}{right:{bf:PEP}}
help for {hi:dtcpov }{right:Dialog box:  {bf:{dialog dtcpov}}}
{hline}

{title:Transient and chronic poverty} 

{title:Description}
{p 8 8} 
The module {cmd:dtcpov} decomposes the poverty of a panel (the same households, visited in several periods) into a
chronic part, the poverty that would remain if each household had its mean living standard of the periods, and a
transient part, the poverty that comes from the moves of the living standard from one period to the other.

{title:Syntax}

{p 8 10}{cmd:dtcpov}  {it:varlist} {cmd:,} {cmd:PLine(}{it:real}{cmd:)} {cmd:ALpha(}{it:real}{cmd:)}
[ 
{cmd:HSize(}{it:varname}{cmd:)}  
{cmd:APPRoach(}{it:jr|dag}{cmd:)}
{cmd:CBIas(}{it:anal|boot}{cmd:)} 
{cmd:NRep(}{it:int}{cmd:)} 
{cmd:Cens(}{it:yes|no}{cmd:)}
{cmd:DEC(}{it:int}{cmd:)}
]
 

{p}where {p_end}
{p 8 8} {cmd:varlist} is the living standard of each period (e.g., inc_1998 inc_2000 ...), one row per household: at least
two periods. The poverty line is the same for all the periods: the living standards should be in the prices of the same
period. {p_end}


{title:Version} 15.0 and higher.

{title:Remark}
 {p} Users should set their surveys' sampling design before using this module 
 (and save their data files). If the sampling design is not set, simple random sampling (SRS) will be automatically assigned 
by default.
{p_end}

{title:Options}

{p 0 4} {cmdab:hsize}   Household size. For example, if variable of interest is income per capita, one should weight observations by household size.{p_end}

{p 0 4} {cmdab:pline}   The poverty line (needed). {p_end}

{p 0 4} {cmdab:alpha}   The parameter alpha of the FGT index (needed). With alpha below 1, the transient part of the approach of
Jalan and Ravallion may be negative: the authors use alpha = 2. {p_end}

{p 0 4} {cmdab:approach} {cmd:jr} (by default): the approach of Jalan and Ravallion (1998). The total is the FGT index of all
the persons and periods; the chronic part is the FGT index of the mean living standards of the households; the transient part
is the difference. {cmd:dag}: the approach of Duclos, Araar and Giles (2010), with alpha of 1 or more. The total is the
equally distributed equivalent gap, the FGT index to the power 1/alpha; the transient part is the mean, over the persons, of
the gap between the mean of order alpha of their relative gaps over the periods and their simple mean; the chronic part is the
difference. The results also give Gamma_1, the mean relative gap, and C_alpha, the chronic part minus Gamma_1: what the
inequality of the gaps between the persons adds. {p_end}

{p 0 4} {cmdab:cbias}   If option "anal" is chosen, the bias correction is analytical. You can also choose "boot" for a bootstrap correction. The bias shown is the chronic poverty without correction
minus the chronic poverty with correction: it is positive when the few periods make chronic poverty look larger. {p_end}

{p 0 4} {cmdab:nrep}    The number of draws of each person, with cbias(boot) and more than 8 periods (100 by default). Up to 8 periods, all the possible draws of the periods are used, with their
probabilities: nothing is drawn at random, and the results are the same at each run. {p_end}

{p 0 4} {cmdab:cens}    With {cmd:cens(yes)}, a living standard above the line is set to the line before the mean of each
household is computed: a good period above the line no longer makes up for a bad one. All the results change, those
without the bias correction included. {p_end}

{p 0 4} {cmdab:dec}     The number of decimals (default 3). {p_end}

{title:Saved results}

{p 4 4}{cmd:r(tfgt)}, {cmd:r(cfgt)} and {cmd:r(trfgt)}: the total, the chronic and the transient parts. With {cmd:cbias()}:
{cmd:r(bias)} and the corrected parts ({cmd:r(bcfgt)}, {cmd:r(btrfgt)}; with {cmd:approach(dag)}, {cmd:r(ccfgt)},
{cmd:r(ctrfgt)}). With {cmd:approach(dag)}: {cmd:r(gaanal)} (Gamma_1) and {cmd:r(calpha)} (C_alpha). {p_end}

{title:Examples}

{p 4 4 2}Each example runs by a click on the blue links under it: in the Command window, or in the dialog box filled with the same options.{p_end}

{p 0 4}{cmd:Example 1:}  Chronic and transient poverty, four visits: the approach of Jalan and Ravallion.{p_end}

sysuse china_rur, clear
dtcpov pccon87 pccon89 pccon91 pccon93, pline(1.0) alpha(2.0) hsize(hs) dec(6)

{txt}      ({stata "dasp_examples ex_dtcpov_01"    :example 1: click to run in command window})
{txt}      ({stata "dasp_examples ex_dtcpov_db_01" :example 1: click to run in dialog box})


{p 0 4}{cmd:Example 2:}  The same, with the analytic correction of the bias of a few periods.{p_end}

sysuse china_rur, clear
dtcpov pccon87 pccon89 pccon91 pccon93, pline(1.0) alpha(2.0) hsize(hs) dec(6) cbias(anal)

{txt}      ({stata "dasp_examples ex_dtcpov_02"    :example 2: click to run in command window})
{txt}      ({stata "dasp_examples ex_dtcpov_db_02" :example 2: click to run in dialog box})


{p 0 4}{cmd:Example 3:}  The same, with censored incomes and the bootstrap correction.{p_end}

sysuse china_rur, clear
dtcpov pccon87 pccon89 pccon91 pccon93, pline(1.0) alpha(2.0) hsize(hs) dec(6) cbias(boot) cens(yes) nrep(100)

{txt}      ({stata "dasp_examples ex_dtcpov_03"    :example 3: click to run in command window})
{txt}      ({stata "dasp_examples ex_dtcpov_db_03" :example 3: click to run in dialog box})

{title:Reference(s)}
{p 4 8} Jalan, Jyotsna, and Martin Ravallion. (1998) "Transient Poverty in Postreform Rural China" Journal of Comparative Economics, 26(2), pp. 338-57{p_end}
{p 4 8} Jalan, Jyotsna and Martin Ravallion. (2000) "Is Transient Poverty Different? Evidence for Rural China," Journal of Development Studies, Vol. 36(6), August 2000, pp. 82-99{p_end}
{p 4 8} Duclos, Jean-Yves, Abdelkrim Araar, and John Giles (2010). "Chronic and Transient Poverty: Measurement and Estimation, with
Evidence from China." Journal of Development Economics, 91(2), 266-277.{p_end}
{p 4 8} Duclos Jean-Yves, Abdelkrim Araar, and John Giles (2006).
{browse "https://ideas.repec.org/p/lvl/lacicr/0611.html":Chronic and Transient Poverty: Measurement and Estimation, with evidence from China}, CIRPEE WP-11-06, Universite Laval.{p_end}


{title:Authors}
Abdelkrim Araar
Jean-Yves Duclos


{title:Contact}
If you note any problems, please contact {bf:Abdelkrim Araar:} {browse "mailto:aabd@ecn.ulaval.ca"}


