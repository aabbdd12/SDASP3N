{smcl}
{* December 2026}{...}
{hline}
{hi:DASP 3.10 : Distributive Analysis Stata Package}{right:{bf:PEP}}
help for {hi:imdi }{right:Dialog box:  {bf:{dialog imdi}}}
{hline}

{title: Hybrid multidimensional inequality index (Araar, 2009)}

{p 8 10}{cmd:imdi}  {it:varlist}  {cmd:,} [
{cmd:HSize(}{it:varname}{cmd:)}
{cmd:HGroup(}{it:varname}{cmd:)}
{cmd:LAMBDA(}{it:real}{cmd:)}
{cmd:LAM1(}{it:real}{cmd:)} ... {cmd:LAM12(}{it:real}{cmd:)}
{cmd:ISHARE(}{it:string}{cmd:)}
{cmd:TYPE(}{it:string}{cmd:)}
{cmd:LEVEL(}{it:real}{cmd:)}
{cmd:CONF(}{it:string}{cmd:)}
{cmd:DEC(}{it:int}{cmd:)}
{cmd:ETHIC(}{it:string}{cmd:)}
]

{p}where {p_end}
{p 8 8} {cmd:varlist} is a list of variables, one for each dimension of welfare (12 at most). {p_end}


{title:Version} 15.0 and higher.

{title:Description}
{p 4 4}The command {cmd:imdi} estimates the hybrid multidimensional inequality index (MDI) of Araar (2009). For each dimension k, the index adds two parts: {p_end}

{col 8}MDI = SUM_k  w_k * [ lambda_k * I_k + (1 - lambda_k) * C_k ]

{p 4 4}where I_k is the Gini index of the dimension k, C_k its concentration index when the persons are ranked by the total of the dimensions, w_k the weight of the dimension and lambda_k a parameter between 0 and 1.
With lambda_k = 1, only the inequality of each dimension counts. With lambda_k = 0, a low level in one dimension can be compensated by a high level in another one. {p_end}
{p 4 4}The second table shows the contribution of each dimension, in percentage of the index. {p_end}

{title:Remark}
{p 4 4}Users should set their surveys' sampling design before using this module (and save their data files). The total of the dimensions has a meaning only if their units can be compared: divide each
variable by its mean, for example. {p_end}


{p 4 4}The standard errors take the survey design into account. The variables are taken as they are: if they are scores that were themselves estimated (by a multiple correspondence analysis, for
example), this first step is not in the standard errors. {p_end}


{title:Options}

{p 0 4} {cmdab:hsize}        Household size. For example, to compute inequality at the individual level, one will want to weight household-level observations by household size (in addition to sampling
weights, best set in survey design). {p_end}

{p 0 4} {cmdab:hgroup}   Variable that captures a socio-demographic group. For example, this variable could equal 1 for rural households and 2 for urban ones. The index is estimated for each group, then for the population. {p_end}

{p 0 4} {cmdab:lambda}     The parameter lambda of all the dimensions, between 0 and 1. By default, it is 0.5. {p_end}

{p 0 4} {cmdab:lam1}, {cmd:lam2}...    The parameter lambda of the dimension 1, 2... The dimensions without their own parameter take that of lambda(). {p_end}

{p 0 4} {cmdab:ishare}        The weights of the dimensions. By default, ishare(no): each dimension has the same weight, 1/K, where K is the number of dimensions. With ishare(yes), the weight of a
dimension is its share in the total; with hgroup(), its share in the total of the group. {p_end}

{p 0 4} {cmdab:type}         By default, type(rel): the relative index. With type(abs), the index is the absolute one. {p_end}

{p 0 4} {cmdab:level}        The confidence level, in %. By default, 95. {p_end}

{p 0 4} {cmdab:conf}         The confidence interval: ts (two-sided, by default), lb (lower bound) or ub (upper bound). {p_end}

{p 0 4} {cmdab:dec}          To set the number of decimals used in the display of results. {p_end}

{p 0 4} {cmdab:ethic}    The households with the same value of the total, which ranks them. By default, they keep the order of the data. With ethic(balanced), they receive the same rank: the share of
the population with a lower value, plus half of the share of the population with this value. They share their ethical weights: the result does not depend on the order of the data. {p_end}


{title:Saved results}
{p 4 4} {cmd:e(est)} and {cmd:e(std)}: the estimates and their standard errors, one row for each group, then the population; {cmd:e(contrib)}: the contributions of the dimensions, in %. {p_end}


{title:Examples}

{p 4 4 2}Each example runs by a click on the blue links under it: in the Command window, or in the dialog box filled with the same options.{p_end}

{p 0 4}{cmd:Example 1:}  Multidimensional inequality: housing, education and health in Cameroon.{p_end}

sysuse imdi_data, clear
imdi nsc_hab nsc_etu nsc_san, hsize(size)

{txt}      ({stata "dasp_examples ex_imdi_01"    :example 1: click to run in command window})
{txt}      ({stata "dasp_examples ex_imdi_db_01" :example 1: click to run in dialog box})


{p 0 4}{cmd:Example 2:}  The same by area, with a weight of 0.5 for each dimension.{p_end}

sysuse imdi_data, clear
imdi nsc_hab nsc_etu nsc_san, hsize(size) hgroup(area) lam1(0.5) lam2(0.5) lam3(0.5)

{txt}      ({stata "dasp_examples ex_imdi_02"    :example 2: click to run in command window})
{txt}      ({stata "dasp_examples ex_imdi_db_02" :example 2: click to run in dialog box})


{p 0 4}{cmd:Example 3:}  The same, with lambda = 0.{p_end}

sysuse imdi_data, clear
imdi nsc_hab nsc_etu nsc_san, hsize(size) hgroup(area) lambda(0)

{txt}      ({stata "dasp_examples ex_imdi_03"    :example 3: click to run in command window})
{txt}      ({stata "dasp_examples ex_imdi_db_03" :example 3: click to run in dialog box})

{title:Reference(s)}
{p 4 4 2} Araar Abdelkrim (2009). {browse "http://www.cirpee.org/recherche/cahiers_du_cirpee/2009/":The Hybrid Multidimensional Index of Inequality}, W.P 45-09 CIRPEE, Universite Laval. {p_end}


{title:Authors}
Abdelkrim Araar
Jean-Yves Duclos


{title:Contact}
If you note any problems, please contact {bf:Abdelkrim Araar:} {browse "mailto:aabd@ecn.ulaval.ca"}
