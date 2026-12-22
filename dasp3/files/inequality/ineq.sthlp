{smcl}
{* August 2021}{...}
{hline}
{hi:DASP 3.10 : Distributive Analysis Stata Package}{right:{bf:PEP}}
help for {hi:ineq }{right:Dialog box:  {bf:{dialog ineq}}}
{hline}
{title: Inequality Indices} 
{p 8 10}{cmd:ineq}  {it:varlist}  {cmd:,}
[ 
{cmd:INDEX(}{it:string}{cmd:)}  
{cmd:RANK(}{it:varname}{cmd:)}  
{cmd:EPSIlon(}{it:real}{cmd:)} 
{cmd:THETA(}{it:real}{cmd:)} 
{cmd:P1(}{it:real}{cmd:)} 
{cmd:P2(}{it:real}{cmd:)} 
{cmd:P3(}{it:real}{cmd:)} 
{cmd:P4(}{it:real}{cmd:)} 
{cmd:HSize(}{it:varname}{cmd:)} 
{cmd:HGroup(}{it:varlist}{cmd:)} 
{cmd:LEVEL(}{it:real}{cmd:)}
{cmd:CONF(}{it:string}{cmd:)} 
{cmd:DEC(}{it:int}{cmd:)} 
{cmd:TYPE(}{it:string}{cmd:)} 
{cmd:INISAVE(}{it:string}{cmd:)} 
{cmd:ETHIC(}{it:string}{cmd:)}
 {cmd:DGRA(}{it:int}{cmd:)} {cmd:SRES(}{it:string}{cmd:)} {cmd:SGRA(}{it:string}{cmd:)} {cmd:EGRA(}{it:string}{cmd:)} {cmd:GCOL(}{it:string}{cmd:)} {cmd:INTErval} {cmd:KEEPorder} {cmd:noVALues}
]
 

{p}where {p_end}
{p 8 8} {cmd:varlist} is a list of variables. {p_end}


{title:Version} 15.0 and higher.

{title:Description}
 {p}{cmd:Inequality indices}  Users should set their surveys' sampling design before using this module 
 (and save their data files). If the sampling design is not set, simple random sampling (SRS) will be automatically assigned 
by default. With {cmd:ineq}, the following inequality indices and their standard errors  will be estimated: {p_end}

{p 4 8}{inp:- Gini index.}{p_end}
{p 4 8}{inp:- Absolute Gini index.}{p_end}
{p 4 8}{inp:- Concentration index.}{p_end}
{p 4 8}{inp:- Absolute concentration index.}{p_end}
{p 4 8}{inp:- Atkinson index.}{p_end}
{p 4 8}{inp:- Generalised entropy index.}{p_end}
{p 4 8}{inp:- Coefficient of variation index.}{p_end}
{p 4 8}{inp:- Quantile ratio index.}{p_end}
{p 4 8}{inp:- Share ratio index.}{p_end}
  
{title:Common options:}

{p 0 4} {cmdab:hsize}   Household size. For example, to compute inequality at the individual level, one will want to weight household-level observations by household size (in addition to sampling weights, best set in survey design). {p_end}

{p 0 4} {cmdab:hgroup}   Variable(s) that capture a socio-demographic group. For example, this variable could equal 1 for rural households and 2 for urban ones. When this option is used, the
associated varlist should contain only one variable. 
                         Note that one can indicate more than one group variable. For instance: hgroup(gse sex zone).  {p_end}
{p 0 4} {cmdab:level}   To set the confidence level of the confidence interval to be produced. {p_end}

{p 0 4} {cmdab:conf}     To set the type of confidence interval desired: "ts" for two-sided, "lb" for lower-bounded and "ub" for upper-bounded.{p_end}

{p 0 4} {cmdab:dec}    To set the number of decimals used in the display of results. {p_end}

{p 0 4} {cmdab:ethic}    The households with the same value of the total, which ranks them. By default, they keep the order of the data. With ethic(balanced), they receive the same rank: the share of
the population with a lower value, plus half of the share of the population with this value. They share their ethical weights: the result does not depend on the order of the data. {p_end}


{p 0 4} {cmdab:index}  To indicate the desired inequality index (by default, index(gini)): {p_end}

{p 3 4}  {cmdab:gini:}  Gini index.{p_end}
{p 3 4}  {cmdab:agini:}  Absolute Gini index.{p_end}
{p 3 4}  {cmdab:conc:}  Concentration index.{p_end}
{p 3 4}  {cmdab:aconc:}  Absolute concentration index.{p_end}
{p 3 4}  {cmdab:atk:}  Atkinson index.{p_end}
{p 3 4}  {cmdab:entropy:}  Generalised entropy index.{p_end}
{p 3 4}  {cmdab:covar:}  Coefficient of variation index.{p_end}
{p 3 4}  {cmdab:qr:}  Quantile ratio index.{p_end}
{p 3 4}  {cmdab:sr:}  Share ratio index.{p_end}

{p 0 4} {cmdab:inisave} To save the information of the dialog box in this file. In another session, open the dialog box and use its button Load to find the information again. {p_end}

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

{title:Specific options of indices:}
{p 0 4} {cmdab:Concentration and absolute concentration indices} {p_end}
{p 2 4} {cmdab:rank}       The variable that ranks the households. It is required with index(conc) and index(aconc). With index(gini) or index(agini), concentration indices are estimated instead of Gini indices if it is given. {p_end}

{p 0 4} {cmdab:Atkinson index} {p_end}
{p 2 4} {cmdab:epsilon}     The aversion to inequality, 0 or more (see the users' manual for more details). By default, this parameter is set to 0.5. With epsilon(1) or more, the index is not defined
for an income of 0: these observations are left out, with a warning. {p_end}

{p 0 4} {cmdab:Generalised entropy index} {p_end}
{p 2 4} {cmdab:theta}     The value of the parameter theta (see the users' manual for more details). By default, this parameter is set to 1: the Theil index. theta(0) is the mean logarithmic
deviation. With theta(0) or less, the index is not defined for an income of 0: these observations are left out, with a warning. {p_end}

{p 0 4} {cmdab:Quantile ratio index and share ratio index (the percentiles)} {p_end}
{p 2 4} The meaning of p2() and its default value are not the same in the two indices: {p_end}

{col 5}{hline 72}
{col 5}Option{col 15}With {cmd:index(qr)}{col 33}Default{col 45}With {cmd:index(sr)}{col 70}Default
{col 5}{hline 72}
{col 5}{cmd:p1()}{col 15}lower rank{col 33}{bf:0.1}{col 45}start of lower part{col 70}{bf:0.1}
{col 5}{cmd:p2()}{col 15}upper rank{col 33}{bf:0.9}{col 45}end of lower part{col 70}{bf:0.2}
{col 5}{cmd:p3()}{col 15}not used{col 33}-{col 45}start of upper part{col 70}{bf:0.8}
{col 5}{cmd:p4()}{col 15}not used{col 33}-{col 45}end of upper part{col 70}{bf:0.9}
{col 5}{hline 72}

{p 4 4} index(sr) divides two shares of the total. A percentile often falls inside a household: only the part of this household that is below the percentile is counted. {p_end}

{p 2 4} When p2() is not typed, it is therefore 0.9 with index(qr), and 0.2 with index(sr). A value that is typed is always used. {p_end}
{p 2 4} Quantile ratio: Q(p1)/Q(p2).  Share ratio: [GL(p2) - GL(p1)]/[GL(p4) - GL(p3)]. {p_end}

{title:Detailed description:}

Quantile ratio
==============
Denote Q(p1) and Q(p2) the quantiles at percentiles p1 and p2 (by default p1=0.1, p2=0.9).

The quantile ratio is defined as:
                        
                             Q(p1)              
                    QR  =   ------   
                             Q(p2)  

Share ratio
==============
Let GL(p1), GL(p2), GL(p3) and GL(p4) be the Generalised Lorenz curve at percentiles p1, p2, p3 and p4 respectively (by default p1=0.1, p2=0.2, p3=0.8, p4=0.9).

The share ratio is defined as:
                        
                             GL(p2) - GL(p1)              
                    SR  =   -----------------   
                             GL(p4) - GL(p3)              



 

{p 4 10 2}
NOTE: All the examples illustrated in the present and in the following sections
      can be run by clicking on the blue hyperlinks.


{p 0 4}   {cmd:Example 1:}  Estimating the Gini indices across the socio-professional groups. {p_end}

sysuse bkf98I, replace
ineq exppc, hsize(size) hgroup(gse sex) index(gini) inisave(myexample)

{txt}      ({stata "dasp_examples ex_ineq_01"    :example 1: click to run in command window})
{txt}      ({stata "dasp_examples ex_ineq_db_01 ":example 1: click to run in dialog box})



{p 0 4}  {cmd:Example 2:}  Estimating the Atkinson indices across the socio-professional groups. {p_end}

sysuse bkf98I, replace
ineq exppc, hsize(size) hgroup(gse) index(atk) inisave(myexample)

{txt}      ({stata "dasp_examples ex_ineq_02"    :example 2: click to run in command window})
{txt}      ({stata "dasp_examples ex_ineq_db_02 ":example 2: click to run in dialog box})


{p 0 4}  {cmd:With a graph:}  The results of the groups, in a graph. {p_end}

sysuse bkf94I, clear
ineq exppc, hsize(size) hgroup(gse) index(gini) dgra(1)


{title:Authors}
Abdelkrim Araar
Jean-Yves Duclos


{title:Contact}
If you note any problems, please contact {bf:Abdelkrim Araar:} {browse "mailto:aabd@ecn.ulaval.ca"}
