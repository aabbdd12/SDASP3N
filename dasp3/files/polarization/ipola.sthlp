{smcl}
{* August 2021}{...}
{hline}
{hi:DASP 3.10 : Distributive Analysis Stata Package}{right:{bf:PEP}}
help for {hi:ipola }{right:Dialog box:  {bf:{dialog ipola}}}
{hline}
{title: Polarization Indices} 
{p 8 10}{cmd:ipola}  {it:varlist}  {cmd:,}
[ 
{cmd:ALpha(}{it:real}{cmd:)}  
{cmd:FAST(}{it:int}{cmd:)} 
{cmd:BAND(}{it:real}{cmd:)} 
{cmd:NG(}{it:int}{cmd:)} 
{cmd:Beta(}{it:real}{cmd:)}  
{cmd:NITR(}{it:int}{cmd:)}  
{cmd:PRCS(}{it:real}{cmd:)}   
{cmd:GNumber(}{it:int}{cmd:)} 
{cmd:HSize(}{it:varname}{cmd:)} 
{cmd:HGroup(}{it:varname}{cmd:)} 
{cmd:INDEX(}{it:string}{cmd:)} 
{cmd:LEVEL(}{it:real}{cmd:)}
{cmd:CONF(}{it:string}{cmd:)} 
{cmd:DEC(}{it:int}{cmd:)} 
{cmd:INISAVE(}{it:string}{cmd:)}
 {cmd:DGRA(}{it:int}{cmd:)} {cmd:SRES(}{it:string}{cmd:)} {cmd:SGRA(}{it:string}{cmd:)} {cmd:EGRA(}{it:string}{cmd:)} {cmd:GCOL(}{it:string}{cmd:)} {cmd:INTErval} {cmd:KEEPorder} {cmd:noVALues}
]
 

{p}where {p_end}
{p 8 8} {cmd:varlist} is a list of variables. With hgroup(), and with the indices egr and ip, write one variable. {p_end}


{title:Version} 15.0 and higher.

{title:Description}
 {p}{cmd:Polarization indices}  Users should set their surveys' sampling design before using this module 
 (and save their data files). If the sampling design is not set, simple random sampling (SRS) will be automatically assigned 
by default. With {cmd:ipola}, the following polarization indices will be estimated, with their standard errors (except for the index of Esteban, Gradin and Ray): {p_end}

{p 4 8}{inp:- Duclos, Esteban and Ray index of polarization (2004).}{p_end}
{p 4 8}{inp:- Foster and Wolfson (1992).}{p_end}
{p 4 8}{inp:- Esteban, Gradin and Ray (1999).}{p_end}
{p 4 8}{inp:- Permanyer (2008): social polarization.}{p_end}
  
{title:Common options:}

{p 0 4} {cmdab:hsize}   Household size. For example, to compute polarization at the individual level, one will want to weight household-level observations by household size (in addition to sampling
weights, best set in survey design). {p_end}

{p 0 4} {cmdab:hgroup}  Variable that captures a socio-demographic group. For example, this variable could equal 1 for rural households and 2 for urban ones. When this option is used, the associated
varlist should contain only one variable. With the index egr, the index of every group is estimated, then that of the population. {p_end}

{p 0 4} {cmdab:level}   To set the confidence level of the confidence interval to be produced. {p_end}

{p 0 4} {cmdab:conf}     To set the type of confidence interval desired: "ts" for two-sided, "lb" for lower-bounded and "ub" for upper-bounded.{p_end}

{p 0 4} {cmdab:dec}    To set the number of decimals used in the display of results. {p_end}


{p 0 4} {cmdab:index}  To indicate the desired polarization index. By default, der. {p_end}

{p 3 4}  {cmdab:der:}  Duclos, Esteban and Ray index of polarization (2004).{p_end}
{p 3 4}  {cmdab:fw:}  Foster and Wolfson (1992).{p_end}
{p 3 4}  {cmdab:egr:}  Esteban, Gradin and Ray (1999).{p_end}
{p 3 4}  {cmdab:ip:}  Permanyer (2008), social polarization between the groups of hgroup(), which is required. {p_end}

{p 0 4} {cmdab:inisave} To save the information of the dialog box in this file. In another session, open the dialog box and use its button Load to find the information again. {p_end}

{title:Options of the graph:}

{p 2 8} {cmd:dgra}   The type of the graph of the estimates: 1 for a point and a line, the estimate and its confidence interval; 2 for horizontal bars; 3 for vertical bars. With groups, the population
is apart. For index(der) and index(fw). By default, no graph. {p_end}

{p 2 8} {cmd:interval}   With dgra(2) or dgra(3), the confidence intervals are drawn on the bars too. {p_end}

{p 2 8} {cmd:sres}   To keep the estimates in a Stata file, indicate its name. The command {help indgraph} compares several of these files in one graph, for example two years. {p_end}

{p 2 8} {cmd:sgra}   To save the graph in Stata format (*.gph), indicate the name of the file. {p_end}

{p 2 8} {cmd:egra}   To export the graph (*.png, *.pdf, *.eps...), indicate the name of the file. {p_end}

{p 2 8} {cmd:gcol}   The colours: gcol(soft), by default; gcol(vivid); or gcol(gray), for printing. A number from 1 to 100 is their intensity, and 100 the full colour: gcol(soft 60), or gcol(60) for the vivid colours. {p_end}

{p 2 8} {cmd:keeporder}   The groups in the order of their codes. By default, the largest estimate comes first. {p_end}

{p 2 8} {cmd:novalues}   Without the numbers at the right of the intervals. {p_end}

{p 2 4} With a graph, the options of {help twoway} are accepted, for example title() or ytitle(). {p_end}

{title:Specific options of indices:}
{p 0 4} {cmdab:Duclos, Esteban and Ray index of polarization (2004)} {p_end}
{p 2 4} {cmdab:alpha}   The parameter alpha, the weight of the identification (default value 0.5). The authors propose a value between 0.25 and 1. With alpha(0), the index is the Gini index. {p_end}
{p 2 4} {cmdab:fast}    Kept for the programs written for earlier versions. The density at every observation is now computed exactly and quickly, even with large data sets: fast(1) and fast(0) give the same results. {p_end}
{p 2 4} {cmdab:band}    The bandwidth of the density, as a share of the mean income: band(0.1) is 10% of the mean. By default, it is the one that Duclos, Esteban and Ray (2004) propose for this index. {p_end}


{p 0 4} {cmdab:Esteban, Gradin and Ray (1999)} {p_end}
{p 2 4} {cmdab:alpha}   The parameter alpha (default value 1). The authors propose a value between 1 and 1.6. {p_end}
{p 2 4} {cmdab:beta}   The parameter beta (default value 1). {p_end}
{p 2 4} {cmdab:ng}   Number of groups for the partition. By default, it is equal to 4. {p_end}
{p 2 4} {cmdab:nitr}   Maximum number of iterations for convergence to the optimal partitioning of groups. By default, it is equal to 16. {p_end}
{p 2 4} {cmdab:gnumber}   With hgroup(): the code of one group, to estimate the index of this group only. {p_end}
{p 2 4} {cmdab:prcs}   Level of precision for convergence to the optimal partition of groups. By default, it is equal to 0.000001. {p_end}


{p 0 4} {cmdab:Permanyer (2008)} {p_end}

{p 2 4} {cmdab:alpha}   The parameter alpha, the weight of the identification (default value 0.5). The authors propose a value between 0.25 and 1. With alpha(0), the index is the Gini index. {p_end}
{p 2 4} {cmdab:fast}    Kept for the programs written for earlier versions. The density at every observation is now computed exactly and quickly, even with large data sets: fast(1) and fast(0) give the same results. {p_end}
{p 2 4} {cmdab:band}    The bandwidth of the density, as a share of the mean income: band(0.1) is 10% of the mean. By default, it is the one that Duclos, Esteban and Ray (2004) propose for this index. {p_end}



 

{p 4 10 2}
NOTE: All the examples illustrated in the present and in the following sections
      can be run by clicking on the blue hyperlinks.


{p 0 4}   {cmd:Example 1:}  Estimating the Duclos, Esteban and Ray index of polarization across the socio-professional groups. {p_end}

sysuse bkf98I, replace
ipola exppc, hsize(size) hgroup(gse) index(der) inisave(myexample)

{txt}      ({stata "dasp_examples ex_ipola_01"    :example 1: click to run in command window})
{txt}      ({stata "dasp_examples ex_ipola_db_01 ":example 1: click to run in dialog box})



{p 0 4}  {cmd:Example 2:}  Estimating the Foster and Wolfson indices across the socio-professional groups.  {p_end}

sysuse bkf98I, replace
ipola exppc, hsize(size) hgroup(gse) index(fw) inisave(myexample)

{txt}      ({stata "dasp_examples ex_ipola_02"    :example 2: click to run in command window})
{txt}      ({stata "dasp_examples ex_ipola_db_02 ":example 2: click to run in dialog box})


{p 0 4}  {cmd:With a graph:}  The results of the groups, in a graph. {p_end}

sysuse bkf94I, clear
ipola exppc, hsize(size) hgroup(zone) index(der) dgra(1)


{title:Authors}
Abdelkrim Araar
Jean-Yves Duclos


{title:References}  

{p 4 4 2} 1_ Duclos, J.-Y., J. Esteban and D. Ray (2004)  {browse "https://ideas.repec.org/a/ecm/emetrp/v72y2004i6p1737-1772.html":Polarization: Concepts, Measurement, Estimation}, Econometrica 72(6), 1737-1772. {p_end}
{p 4 4 2} 2_ Foster, J. and M. Wolfson (1992, published in 2010)  {browse "https://doi.org/10.1007/s10888-009-9122-7":Polarization and the decline of the middle class: Canada and the U.S.}, Journal of
Economic Inequality 8(2), 247-273. {p_end}
{p 4 4 2} 3_ Esteban, J., C. Gradin and D. Ray (1999, published in 2007) 
{browse "https://doi.org/10.1007/s10888-006-9032-x":An extension of a measure of polarization, with an application to the income distribution of five OECD countries}, Journal of Economic Inequality
5(1), 1-19. {p_end}
{p 4 4 2} 4_ Permanyer, I. (2008, published in 2012)  {browse "https://doi.org/10.1007/s10888-010-9143-2":The conceptualization and measurement of social polarization}, Journal of Economic Inequality 10(1), 45-74. {p_end}



{title:Contact}
If you note any problems, please contact {bf:Abdelkrim Araar:} {browse "mailto:aabd@ecn.ulaval.ca"}
