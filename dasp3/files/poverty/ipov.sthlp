{smcl}
{* August 2021}{...}
{hline}
{hi:DASP 3.10 : Distributive Analysis Stata Package}{right:{bf:PEP}}
help for {hi:ipov }{right:Dialog box:  {bf:{dialog ipov}}}
{hline}
{title: Poverty Indices} 
{p 8 10}{cmd:ipov}  {it:varlist}  {cmd:,} 
[ 
{cmd:HSize(}{it:varname}{cmd:)} 
{cmd:HGroup(}{it:varlist}{cmd:)} 
{cmd:PLine(}{it:real}{cmd:)}  
{cmd:OPL(}{it:string}{cmd:)} 
{cmd:PROP(}{it:real}{cmd:)}
{cmd:PERC(}{it:real}{cmd:)}
{cmd:ALpha(}{it:real}{cmd:)} 
{cmd:TYPE(}{it:string}{cmd:)} 
{cmd:INDex(}{it:string}{cmd:)} 
{cmd:LEVEL(}{it:real}{cmd:)}
{cmd:CONF(}{it:string}{cmd:)} 
{cmd:REL(}{it:string}{cmd:)} 
{cmd:DEC(}{it:integer}{cmd:)} 
{cmd:dec1(}{it:integer}{cmd:)} 
{cmd:dec2(}{it:integer}{cmd:)} 
{cmd:XFIL(}{it:string}{cmd:)} 
{cmd:XSHE(}{it:string}{cmd:)} 
{cmd:MODREP(}{it:string}{cmd:)} 
{cmd:INISAVE(}{it:string}{cmd:)}
 {cmd:DGRA(}{it:int}{cmd:)} {cmd:SRES(}{it:string}{cmd:)} {cmd:SGRA(}{it:string}{cmd:)} {cmd:EGRA(}{it:string}{cmd:)} {cmd:GCOL(}{it:string}{cmd:)} {cmd:INTErval} {cmd:KEEPorder} {cmd:noVALues}
]
 


{p}where {p_end}
{p 8 8} {cmd:varlist} is a list of variables. {p_end}


{title:Version} 15.0 and higher.

{title:Description}
 {p}{cmd:Poverty indices}  Users should set their surveys' sampling design before using this module 
 (and save their data files). If the sampling design is not set, simple random sampling (SRS) will be automatically assigned 
by default. With {cmd:ipov}, the following poverty indices and their standard errors {p_end} will be estimated:

{p 4 8}{inp:- FGT index.}{p_end}
{p 4 8}{inp:- Normalised FGT index.}{p_end}
{p 4 8}{inp:- EDE-FGT indices.}{p_end}
{p 4 8}{inp:- Normalised EDE-FGT index.}{p_end}
{p 4 8}{inp:- Watts poverty index.}{p_end}
{p 4 8}{inp:- Sen-Shorrocks-Thon poverty indices.}{p_end}
 


{title:Common options:}

{p 0 4} {cmdab:hsize}    Household size. For example, to compute poverty at the individual level, one will want to weight household-level observations by household size (in addition to sampling weights, best set in survey design). {p_end}

{p 0 4} {cmdab:hgroup}   Variable(s) that captures a socio-demographic group. For example, this variable could equal 1 for rural households and 2 for urban ones. When this option is used, the
associated varlist should contain only one variable. 
                         Note that one can indicate more than one group variable. For instance: hgroup(gse sex zone).  {p_end}

{p 0 4} {cmdab:alpha}    To set the FGT parameter (alpha). By default, alpha=0.   {p_end}

{p 0 4} {cmdab:pline}    To set the poverty line: a value, or a variable when the line is not the same for everyone (one line for each region, for example). With a variable, each gap is divided by the
line of its own household, and the column P.Line shows the mean line of the group. {p_end}

{p 0 4} {cmdab:level}   To set the confidence level of the confidence interval to be produced. {p_end}

{p 0 4} {cmdab:conf}     To set the type of confidence interval desired: "ts" for two-sided, "lb" for lower-bounded and "ub" for upper-bounded.{p_end}

{p 0 4} {cmdab:dec}    To set the number of decimals used in the display of results (4 by default); dec1() is for the estimates and their confidence intervals, dec2() for the standard errors. {p_end}

{p 0 4} {cmdab:xfil}    To save the table in this Excel file (*.xlsx); xshe() gives the name of the sheet (Table 01 by default), and modrep(modify) adds a sheet to an existing file, when
modrep(replace), the default, writes a new file. {p_end}

{p 0 4} {cmdab:inisave} To save the information of the dialog box in this file. In another session, open the dialog box and use its button Load to find the information again. {p_end}

{p 0 4} {cmdab:index}  To indicate the desired poverty index (by default, index(fgt)): {p_end}

{p 3 4} {cmdab:fgt:  }  The FGT poverty index. {p_end} 
{p 3 4} {cmdab:ede:  }  The equally-distributed-equivalent (EDE) index. {p_end} 
{p 3 4} {cmdab:watts:}  The Watts poverty index. {p_end} 
{p 3 4} {cmdab:sst:  }  The Sen-Shorrocks-Thon index. {p_end} 


{title:Options of the graph:}

{p 2 8} {cmd:dgra}   The type of the graph of the estimates: 1 for a point and a line, the estimate and its confidence interval; 2 for horizontal bars; 3 for vertical bars. With groups, the population is apart. By default, no graph. {p_end}

{p 2 8} {cmd:interval}   With dgra(2) or dgra(3), the confidence intervals are drawn on the bars too. {p_end}

{p 2 8} {cmd:sres}   To keep the estimates in a Stata file, indicate its name. The command {help indgraph} compares several of these files in one graph, for example two years. {p_end}

{p 2 8} {cmd:sgra}   To save the graph in Stata format (*.gph), indicate the name of the file. {p_end}

{p 2 8} {cmd:egra}   To export the graph (*.png, *.pdf, *.eps...), indicate the name of the file. {p_end}

{p 2 8} {cmd:gcol}   The colours: gcol(soft), by default; gcol(vivid); or gcol(gray), for printing. A number from 1 to 100 is their intensity, and 100 the full colour: gcol(soft 60), or gcol(60) for the vivid colours. {p_end}

{p 2 8} {cmd:keeporder}   The groups in the order of their codes. By default, the largest estimate comes first. {p_end}

{p 2 8} {cmd:novalues}   Without the numbers at the right of the intervals. {p_end}

{p 2 4} With a graph, the options of {help twoway} are accepted, for example title() or ytitle(). {p_end}

{title:Options of the indices fgt and ede:}
{p 2 4} {cmdab:opl}     To set the poverty line as a proportion of the mean "mean", the median "median" or the quantile "quantile". {p_end}

{p 2 4} {cmdab:prop}    To set the value to be used as the proportion of the mean or quantile. {p_end}

{p 2 4} {cmdab:perc}    To set the percentile to be used if the option "quantile" is selected in option "opl". {p_end}

{p 2 4} {cmdab:type}   To estimate non-normalised FGT (not normalised by the poverty line), select the option "not".  {p_end}

{p 2 4} {cmdab:rel}    With opl() and hgroup(): rel(popul), the default, uses the line of the whole population for every group; rel(group) uses for each group a share of its own mean or quantile. {p_end}





{p 4 10 2}
NOTE: All the examples illustrated in the present and in the following sections
      can be run by clicking on the blue hyperlinks.


{p 0 4}   {cmd:Example 1:}  Estimating the FGT0 indices across the socio-professional groups. {p_end}

sysuse bkf98I, replace
ipov exppc, alpha(0) hsize(size) hgroup(gse) index(fgt) pline(pline) inisave(example1)

{txt}      ({stata "dasp_examples ex_ipov_01"    :example 1: click to run in command window})
{txt}      ({stata "dasp_examples ex_ipov_db_01 ":example 1: click to run in dialog box})



{p 0 4}  {cmd:Example 2:}  Estimating the FGT1 indices across the socio-professional groups,  and where the poverty line is 50% of the average per capita expenditures of the population. {p_end}

sysuse bkf98I, replace
ipov exppc, alpha(1) hsize(size) hgroup(gse) index(fgt) dec(4) opl(mean) prop(50) inisave(example2)

{txt}      ({stata "dasp_examples ex_ipov_02"    :example 2: click to run in command window})
{txt}      ({stata "dasp_examples ex_ipov_db_02 ":example 2: click to run in dialog box})


{p 0 4}  {cmd:Example 3:}  Estimating the FGT1 indices across the socio-professional groups,  and where the poverty line is 50% of the average per capita expenditures of the group. {p_end}

sysuse bkf98I, replace
ipov exppc, alpha(1) hsize(size) hgroup(gse) index(fgt) opl(mean) prop(50) rel(group) inisave(example3)

{txt}      ({stata "dasp_examples ex_ipov_03"    :example 3: click to run in command window})
{txt}      ({stata "dasp_examples ex_ipov_db_03 ":example 3: click to run in dialog box})


{p 0 4}  {cmd:With a graph:}  The results of the groups, in a graph. {p_end}

sysuse bkf94I, clear
ipov exppc, hsize(size) hgroup(gse) alpha(0) pline(41099) dgra(1)


{title:Authors}
Abdelkrim Araar
Jean-Yves Duclos


{title:Contact}
If you note any problems, please contact {bf:Abdelkrim Araar:} {browse "mailto:aabd@ecn.ulaval.ca"}
