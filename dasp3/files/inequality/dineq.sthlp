{smcl}
{* January 2007}{...}
{hline}
{hi:DASP 3.10 : Distributive Analysis Stata Package}{right:{bf:PEP}}
help for {hi:dineq }{right:Dialog box:  {bf:{dialog dineq}}}
{hline}
{title: Difference between inequality indices} 
{p 8 10}{cmd:dineq}  {it:varlist}  {cmd:,} [ 
{cmd:FILE1(}{it:string}{cmd:)}  
{cmd:FILE2(}{it:string}{cmd:)} 
{cmd:INDEX(}{it:string}{cmd:)}  
{cmd:RANK1(}{it:varname}{cmd:)}  
{cmd:RANK2(}{it:varname}{cmd:)} 
{cmd:HSIZE1(}{it:string}{cmd:)}  
{cmd:HSIZE2(}{it:string}{cmd:)} 
{cmd:COND1(}{it:string}{cmd:)}  
{cmd:COND2(}{it:string}{cmd:)}  
{cmd:HGroup(}{it:varlist}{cmd:)} 
{cmd:LEVEL(}{it:real}{cmd:)}
{cmd:CONF(}{it:string}{cmd:)}
{cmd:TEST(}{it:real}{cmd:)}
{cmd:DEC(}{it:int}{cmd:)}
{cmd:EPSIlon(}{it:real}{cmd:)}
{cmd:THETA(}{it:real}{cmd:)}
{cmd:P1(}{it:real}{cmd:)}
{cmd:P2(}{it:real}{cmd:)}
{cmd:P3(}{it:real}{cmd:)}
{cmd:P4(}{it:real}{cmd:)}
{cmd:ETHIC(}{it:string}{cmd:)}
 {cmd:DGRA(}{it:int}{cmd:)} {cmd:SRES(}{it:string}{cmd:)} {cmd:SGRA(}{it:string}{cmd:)} {cmd:EGRA(}{it:string}{cmd:)} {cmd:GCOL(}{it:string}{cmd:)} {cmd:INTErval} {cmd:KEEPorder} {cmd:noVALues}
]

{p}where {p_end}
{p 8 8} {cmd:varlist} is a list of two variables of welfare (variable of welfare of the first distribution followed by that of the second distribution).  {p_end}
{title:Version} 15.0 and higher.
{title:Description}
 {p}{cmd:dineq}: To estimate the difference between inequality indices: {p_end}
 
{p 4 8}{inp:- Gini index.}{p_end}
{p 4 8}{inp:- Absolute Gini index.}{p_end}
{p 4 8}{inp:- Concentration index.}{p_end}
{p 4 8}{inp:- Absolute concentration index.}{p_end}
{p 4 8}{inp:- Atkinson index.}{p_end}
{p 4 8}{inp:- Generalised entropy index.}{p_end}
{p 4 8}{inp:- Coefficient of variation index.}{p_end}
{p 4 8}{inp:- Quantile ratio index.}{p_end}
{p 4 8}{inp:- Share ratio index.}{p_end}

{title:Remark(s)}
{p 4 6}{inp:1- Difference between inequality indices}  Users should set their surveys' sampling design before using this module  (and save their data files). If the sampling design is not set, simple random sampling (SRS) will be automatically assigned  by default. {p_end}
{p 4 6}{inp:2- For each of the two distributions, users can use the data file currently in memory or a stored data file.} {p_end}

{title:Common options:}
{p 0 4} {cmdab:file1}    The data of the first distribution: a stored file, or the name of an open frame (Stata 16 or higher). By default, the data in memory are used as they are, with the changes that are not saved. {p_end}
{p 0 4} {cmdab:file2}    The data of the second distribution: a stored file, or the name of an open frame (Stata 16 or higher). By default, the data in memory are used as they are, with the changes that are not saved. {p_end}
{p 0 4} {cmdab:hsize1}    Household size for the first distribution. For example, to compute inequality at the individual level, one will want to weight household-level observations by household size (in addition to sampling weights, best set in survey design).{p_end}

{p 0 4} {cmdab:hsize2}    Household size for the second distribution. For example, to compute inequality at the individual level, one will want to weight household-level observations by household size (in addition to sampling weights, best set in survey design). {p_end}

{p 0 4} {cmdab:cond1}    To set a logical expression that will capture a socio-demographic group for the first distribution (for example, zone==3). See the help for {help operator}. {p_end}
{p 0 4} {cmdab:cond2}    To set a logical expression that will capture a socio-demographic group for the second distribution (for example, zone==2 & education==5). See the help for {help operator}.{p_end}

{p 0 4} {cmdab:hgroup}   Variable(s) that capture a socio-demographic group. For example, this variable could equal 1 for rural households and 2 for urban ones. The variable must be in the data of the two distributions, with the same codes. 
                         Note that one can indicate more than one group variable. For instance: hgroup(gse sex zone).  {p_end}

{p 0 4} {cmdab:level}     To set the confidence level of the confidence interval to be produced.{p_end}
{p 0 4} {cmdab:conf}     To set the type of confidence interval desired: "ts" for two-sided, "lb" for lower-bounded and "ub" for upper-bounded.{p_end}
{p 0 4} {cmdab:test}   To test if the difference is equal to a given value. For instance, test(0.03). {p_end}
{p 0 4} {cmdab:dec}   To set the number of decimals used in the display of results. {p_end}

{p 0 4} {cmdab:ethic}    The households with the same value of the total, which ranks them. By default, they keep the order of the data. With ethic(balanced), they receive the same rank: the share of the population with a lower value, plus half of the share of the population with this value. They share their ethical weights: the result does not depend on the order of the data. {p_end}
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



{title:Options of the graph:}

{p 2 8} {cmd:dgra}   The type of the graph of the differences: 1 for a point and a line, the difference and its confidence interval; 2 for horizontal bars; 3 for vertical bars. With groups, the population is apart. By default, no graph. {p_end}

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
{p 2 4} {cmdab:rank1}    To set the ranking variable for the first distribution. {p_end}
{p 2 4} {cmdab:rank2}    To set the ranking variable for the second distribution.{p_end}
{p 0 4} {cmdab:Atkinson index} {p_end}
{p 2 4} {cmdab:epsilon}     The value of the parameter epsilon (see the users' manual for more details). By default, this parameter is set to 0.5. {p_end}


{p 0 4} {cmdab:Generalised entropy index} {p_end}
{p 2 4} {cmdab:theta}     The value of the parameter theta (see the users' manual for more details). By default, this parameter is set to 1. {p_end}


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

{p 0 4}   {cmd:Example 1:}  Estimating the difference between Gini indices by population groups (1998 vs 1994), and testing whether the difference at the population level is significant. {p_end}
sysuse bkf94I,  replace
save file_1994, replace
sysuse bkf98I,  replace
save file_1998, replace
dineq exppc exppc, file1(file_1994) hsize1(size) file2(file_1998) hsize2(size) test(0) inisave(myexample) index(gini) hgroup(gse sex)
{txt}      ({stata "dasp_examples ex_dineq_01"    :example 1: click to run in command window})
{txt}      ({stata "dasp_examples ex_dineq_db_01 ":example 1: click to run in dialog box})

{p 0 4}  {cmd:Example 2:}  Estimating the difference between generalised entropy indices (theta=0) of male- and female-headed households (1998), and testing whether the difference is significant. {p_end}
sysuse bkf98I, replace
dineq exppc exppc, hsize1(size) cond1(sex==1) hsize2(size) cond2(sex==2) theta(0) test(0) inisave(myexample) index(entropy)
{txt}      ({stata "dasp_examples ex_dineq_02"    :example 2: click to run in command window})
{txt}      ({stata "dasp_examples ex_dineq_db_02 ":example 2: click to run in dialog box})


{p 0 4}  {cmd:With a graph:}  The results of the groups, in a graph. {p_end}

dineq exppc exppcz, file1(data94) file2(data98) hsize1(size) hsize2(size) hgroup(gse) dgra(2)


{title:Authors}
Abdelkrim Araar
Jean-Yves Duclos

{title:Contact}
If you note any problems, please contact {bf:Abdelkrim Araar:} {browse "mailto:aabd@ecn.ulaval.ca"}
