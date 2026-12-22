{smcl}
{* December 2026}{...}
{hline}
{hi:DASP 3.10 : Distributive Analysis Stata Package}{right:{bf:PEP}}
help for {hi:imbi }{right:Dialog box:  {bf:{dialog imbi}}}
{hline}

{title:Marginal Benefit Incidence Analysis:} 

{p 8 10}{cmd:imbi}  {it:varlist=2}  {cmd:,} 
[   
{cmd:WELfare(}{it:varname}{cmd:)} 
{cmd:HRegion(}{it:string}{cmd:)}
{cmd:APPR(}{it:string}{cmd:)}
{cmd:MIN(}{it:real}{cmd:)}
{cmd:MAX(}{it:real}{cmd:)}
{cmd:BAND(}{it:real}{cmd:)}
{cmd:DEC(}{it:int}{cmd:)}
{cmd:DRR(}{it:int}{cmd:)}
{cmd:DSTE(}{it:int}{cmd:)}
{cmd:LEVEL(}{it:real}{cmd:)}
{cmd:DGRA(}{it:numlist}{cmd:)}
{cmd:DCI(}{it:string}{cmd:)}
{cmd:SGRA(}{it:string}{cmd:)}
{cmd:EGRA(}{it:string}{cmd:)}
]
 

{p}where {p_end}
{p 8 8} {cmd:varlist} is a list of variables where the first is used to indicate the household benefit or frequency of use of a given public service and the second to indicate the number of eligible household members. {p_end}


{title:Version} 15.0 and higher.

{title:Description}

{p}{cmd:imbi} is designed to estimate the marginal benefit incidence for the five quintiles of the population: how an extension of the
service would be shared between the quintiles. The quintiles are made in each region. In the region r, P_qr is the rate of participation
(users over eligible members) of the quintile q and L_qr the one of the other quintiles of the region. The model of Ajwad and Wodon (2002)
is P_qr = a_q + b_q L_qr; when the rate of the region rises, the one of the quintile rises by 5 b_q/(4 + b_q) times as much: this is the
marginal benefit of the quintile, 1 for an extension shared as the population. The five marginal benefits add up to 5: the model is
estimated by nonlinear least squares with this constraint. {p_end}

{p}The table gives a, b, the marginal benefit and the average benefit of each quintile (its rate of participation over the one of the
population). With dste(1), the standard errors of a, b and of the marginal benefit (delta method) are shown under them; they are those of the
regression of the rates of the regions, and do not include the sampling error of these rates. {p_end}


{title:Note}

{p 0 4} Users should set their surveys' sampling design before using this module  (and then save their data files). If the sampling design is not set, simple random sampling (SRS) will be automatically assigned 
by default. {p_end} 


{title:Options}

{p 0 4} {cmdab:welfare}   Indicator of individual well-being, such as per capita income. {p_end}

{p 0 4} {cmdab:hregion}   The spatial unit of analysis. With cross-section data, we estimate the marginal impact based on observed variability of average benefits across the spatial units (Provinces or States).   {p_end}

{p 0 4} {cmdab:appr}   By default, the nonlinear econometric model of Ajwad and Wodon (2002) is used to estimate the marginal benefit for each of the five quintiles. The other proposed approach
(appr(dlle)) is the derivative of the locally linear estimator.   {p_end}

{p 0 4} {cmdab:band}     To indicate the bandwidth of the kernel of appr(dlle) (by default, 0.1). {p_end}

{p 0 4} {cmdab:min}    To indicate the minimum range of the X-axis. {p_end}
 
{p 0 4} {cmdab:max}    To indicate the maximum range of the X-axis. {p_end}

{p 0 4} {cmdab:drr}    With option drr(1), the results of the regressions (regress, then nl) are displayed. {p_end}

{p 0 4} {cmdab:dste}     With dste(1), the standard errors are displayed under the estimates. {p_end}

{p 0 4} {cmdab:level}    The confidence level of the intervals of the figure 1 (by default, 95). {p_end}

{p 0 4} {cmdab:dgra}     With appr(aq), the figures to draw: 1, the average and the marginal benefit of the quintiles; 2, the rate of participation of the quintiles 1 and 5 against the one of the
other quintiles of their region (a dot by region), with the lines of the model. {p_end}

{p 0 4} {cmdab:dci}      With dci(yes), the figure 1 shows the confidence interval of the marginal benefit. {p_end}

{p 0 4} {cmdab:sgra}     To save the graph in Stata format (*.gph). With several figures, the number of the figure is added to the name. {p_end}

{p 0 4} {cmdab:egra}     To export the graph (*.png, *.pdf, ...). With several figures, the number of the figure is added to the name. {p_end}

{title:Saved results}

{p 0 4} e(mbi): the marginal benefits of the quintiles; e(se_mbi): their standard errors; e(abi): the average benefits. {p_end}


{title:Examples}

{p 4 4 2}Each example runs by a click on the blue links under it: in the Command window, or in the dialog box filled with the same options.{p_end}

{p 0 4}{cmd:Example 1:}  The marginal benefit of the primary schools, by the approach of Ajwad and Wodon.{p_end}

sysuse imbi_data, clear
imbi u_pri e_pri, welfare(pcexpdr) hregion(state) appr(aq)

{txt}      ({stata "dasp_examples ex_imbi_01"    :example 1: click to run in command window})
{txt}      ({stata "dasp_examples ex_imbi_db_01" :example 1: click to run in dialog box})


{p 0 4}{cmd:Example 2:}  The same, with the standard errors and the graphs, with confidence intervals.{p_end}

sysuse imbi_data, clear
imbi u_pri e_pri, welfare(pcexpdr) hregion(state) appr(aq) dste(1) dgra(1 2) dci(yes)

{txt}      ({stata "dasp_examples ex_imbi_02"    :example 2: click to run in command window})
{txt}      ({stata "dasp_examples ex_imbi_db_02" :example 2: click to run in dialog box})


{p 0 4}{cmd:Example 3:}  A local linear estimate between the percentiles 0.7 and 0.9.{p_end}

sysuse imbi_data, clear
imbi u_pri e_pri, welfare(pcexpdr) hregion(state) min(0.7) max(0.9) band(0.1) appr(dlle)

{txt}      ({stata "dasp_examples ex_imbi_03"    :example 3: click to run in command window})
{txt}      ({stata "dasp_examples ex_imbi_db_03" :example 3: click to run in dialog box})

{title:Reference(s)}

{p 4 4 2} Ajwad, Mohamed Ishan & Wodon, Quentin (2002),
{browse "http://ideas.repec.org/p/pra/mprapa/12309.html":Who Benefits from Increased Access to Public Services at the Local Level? A MBI Analysis for Education and Basic Infrastructure}, MPRA Paper
12309, University Library of Munich, Germany. {p_end} 



{title:Authors}
Abdelkrim Araar
Jean-Yves Duclos


{title:Contact}
If you note any problems, please contact {bf:Abdelkrim Araar:} {browse "mailto:aabd@ecn.ulaval.ca"}
