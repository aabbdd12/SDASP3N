{smcl}
{* August 2021}{...}
{hline}
{hi:DASP 3.10 : Distributive Analysis Stata Package}{right:{bf:PEP & WIDER}}
help for {hi:ungroup }{right:Dialog box:  {bf:{dialog ungroup}}}
{hline}

{title: Disaggregation of aggregated data} 

{p 8 10}{cmd:ungroup}  {it:varlist}  {cmd:,} [ 
{cmd:NOBS(}{it:int}{cmd:)} 
{cmd:PBOT(}{it:real}{cmd:)}  
{cmd:BNOBS(}{it:int}{cmd:)}
{cmd:PTOP(}{it:real}{cmd:)}
{cmd:TNOBS(}{it:int}{cmd:)} 
{cmd:DIST(}{it:string}{cmd:)} 
{cmd:ADJUST(}{it:int}{cmd:)}
{cmd:LORENZ(}{it:int}{cmd:)}
{cmd:FNAME(}{it:string}{cmd:)}
{cmd:SHARE}
{cmd:MEAN(}{it:real}{cmd:)}
{cmd:DTAB(}{it:int}{cmd:)}
 ]
 

{p}where {p_end}
{p 8 8} {cmd:varlist} is a list of two variables. The first is the vector of percentiles and the second is that of the corresponding income shares. {p_end}

{title:Version} 15.0 and higher.

{title:Description}
{p} The command {cmd:ungroup} generates disaggregated data using information on the aggregated data and on the form of the distribution to be assumed. {p_end}


{title:Options}

{p 0 4} {cmdab:nobs}        The total number of observations of the data to be generated. By default, this number is set to 1000. {p_end}

{p 0 4} {cmdab:share}       The second variable gives the share of each class in the total income (2.4, 3.6, ... or 0.024, 0.036, ...), not the cumulated shares: the command adds them up. {p_end}

{p 0 4} {cmdab:mean}        The mean of the generated incomes. By default, it is 1: a Lorenz curve does not give the level of the incomes. With the mean income of another source, the generated incomes
are in money, and a poverty line can be used. {p_end}

{p 0 4} {cmdab:dtab}        The table of the Lorenz curve, given and generated, at the percentiles of the classes, is shown by default; dtab(0) hides it. {p_end}

{p 0 4} {cmdab:pbot}          The percentage of the population that composes the bottom group. pbot() and bnobs() go together, and so do ptop() and tnobs(); the two groups together have less than 100% of the population.   {p_end}

{p 0 4} {cmdab:bnobs}        The number of observations of the bottom group. {p_end}

{p 0 4} {cmdab:ptop}          The percentage of the population that composes the top group.   {p_end}

{p 0 4} {cmdab:tnobs}        The number of observations of the top group. {p_end}

{p 0 4} {cmdab:dist}          The form of the distribution. The user can select among the following six forms: {p_end}
{p 4 6}{inp:1- Log normal (lnorm);} {p_end}
{p 4 6}{inp:2- Normal (norm);} {p_end}
{p 4 6}{inp:3- Uniform (unif);} {p_end}
{p 4 6}{inp:4- Beta Lorenz Curve (belc);} {p_end}
{p 4 6}{inp:5- Generalized Quadratic Lorenz Curve (gqlc);} {p_end}
{p 4 6}{inp:6- Singh-Maddala Distribution (sima).} {p_end}

{p 0 4} {cmdab:adjust}   By default, the generated distribution is adjusted using the Shorrocks and Wan (2008) procedure. To generate the data without such an adjustment, select 0 (adjust(0)). {p_end}

{p 0 4} {cmdab:lorenz}   To plot the Lorenz curves of the aggregated and generated data, use the option: lorenz(1). {p_end}

{p 0 4} {cmdab:fname}   By default, the generated data is saved in the local directory within a datafile named ungroup_data.dta. The user can choose another directory and/or another name. {p_end}


{title:Examples}

{p 4 4 2}Each example runs by a click on the blue links under it: in the Command window, or in the dialog box filled with the same options.{p_end}

{p 0 4}{cmd:Example 1:}  A sample from the Lorenz curve at the ten deciles.{p_end}

clear
set obs 10
gen p = _n/10
matrix L = (0.024152, 0.060375, 0.104297, 0.155698, 0.214394, 0.282915, 0.363893, 0.464582, 0.603820, 1)
gen lp = L[1,_n]
ungroup p lp, fname(mydata.dta) lorenz(1)

{txt}      ({stata "dasp_examples ex_ungroup_01"    :example 1: click to run in command window})
{txt}      ({stata "dasp_examples ex_ungroup_db_01" :example 1: click to run in dialog box})


{p 0 4}{cmd:Example 2:}  The same from the shares of the deciles, with a mean of 41,000 and the quadratic Lorenz curve.{p_end}

clear
set obs 10
gen p = _n/10
matrix L = (0.024152, 0.060375, 0.104297, 0.155698, 0.214394, 0.282915, 0.363893, 0.464582, 0.603820, 1)
gen lp = L[1,_n]
gen share = 100*(lp - cond(_n == 1, 0, lp[_n-1]))
ungroup p share, share mean(41000) dist(gqlc) fname(mydata2.dta)

{txt}      ({stata "dasp_examples ex_ungroup_02"    :example 2: click to run in command window})
{txt}      ({stata "dasp_examples ex_ungroup_db_02" :example 2: click to run in dialog box})

{title:Authors}
Abdelkrim Araar
Jean-Yves Duclos

{title:Reference(s)}
{p 4 4 2} Shorrocks, Anthony & Wan, Guanghua (2008),
{browse "http://ideas.repec.org/p/unu/wpaper/rp2008-16.html":Ungrouping Income Distributions: Synthesising Samples for Inequality and Poverty Analysis}, Working Papers UNU-WIDER Research Paper, World
Institute for Development Economic Research (UNU-WIDER). {p_end} 
{p 4 4 2} Datt, Gaurav, (1998) {browse "http://ideas.repec.org/p/fpr/fcnddp/50.html":Computational tools for poverty measurement and analysis}, FCND discussion paper 50, International Food Policy Research Institute (IFPRI). {p_end} 
{title:Contact}
If you note any problems, please contact {bf:Abdelkrim Araar:} {browse "mailto:aabd@ecn.ulaval.ca"}
