{smcl}
{* August 2021}{...}
{hline}
{hi:DASP 3.10 : Distributive Analysis Stata Package}{right:{bf:PEP}}
help for {hi:imoda }{right:Dialog box:  {bf:{dialog imoda}}}
{hline}

{title:Multiple Overlapping Deprivation Analysis} 

{p 8 10}{cmd:imoda}  {it:varlist}  {cmd:,} [ 
{cmd:HSize(}{it:varname}{cmd:)} 
{cmd:HGroup(}{it:varname}{cmd:)} 
{cmd:pl1(}{it:real}{cmd:)}-{cmd:pl3(}{it:real}{cmd:)}
{cmd:sn1(}{it:real}{cmd:)}-{cmd:sn3(}{it:real}{cmd:)}
{cmd:DSTE(}{it:int}{cmd:)}
{cmd:DEC(}{it:int}{cmd:)}
{cmd:DETAIL(}{it:int}{cmd:)}
]
 

{p}where {p_end}
{p 8 8} {cmd:varlist} is a list of three dimensional variables. {p_end}


{title:Version} 15.0 and higher.

{title:Description}
 {p}{cmd:Multiple Overlapping Deprivation Analysis}  Users should set their surveys' sampling design before using this module 
 (and save their data files). If the sampling design is not set, simple random sampling (SRS) will be automatically assigned 
by default. 



{title:Options} 

{p 0 4} {cmdab:hsize}    Household size. For example, to compute poverty at the individual level, one will want to weight household-level observations 
by household size (in addition to sampling weights, best set in survey design). {p_end}

{p 0 4} {cmdab:hgroup}   Variable that captures a socio-demographic group. For example, this variable could equal 1 for rural households and 2 
for urban ones. {p_end}

{p 0 4} {cmdab:pl"j"}     Poverty line for attribute j (j is between 1 and 3). {p_end}

{p 0 4} {cmdab:sn"j"}     The short name for attribute j (j is between 1 and 3). {p_end}

{p 0 4} {cmdab:dste}     Add the option dste(1) to display the standard errors. {p_end}

{p 0 4} {cmdab:dec}      To set the number of decimals used in the display of results (2 by default). {p_end}

{p 0 4} {cmdab:detail}      Add the option detail(1) to display more detailed results. {p_end}

{p 0 4} {cmd:Missing values: } An observation with a missing value in one of the three dimensions, or in hsize, is left out of all the results; the number of these observations is displayed. {p_end}

{title:Detailed description:}
{p 0 4}    -   The imoda module produces a series of multidimensional poverty indices in order to show the incidence of deprivation in each dimension. Further, this application 
estimates the incidence of multi-deprivation in different combinations of dimensions.
In this application, the number of dimensions is set to three. Further, multidimensional
poverty is measured by the headcount (union and intersection headcount indices) and the Alkire and Foster 
M0 index for different levels of the dimensional cut-off.
{p_end}

{title:Examples}

{p 4 4 2}Each example runs by a click on the blue links under it: in the Command window, or in the dialog box filled with the same options.{p_end}

{p 0 4}{cmd:Example 1:}  The overlapping deprivations in housing, education and health.{p_end}

sysuse imdi_data, clear
imoda nsc_hab nsc_etu nsc_san, hsize(size) pl1(1) pl2(1) pl3(1) sn1(Housing) sn2(Education) sn3(Health)

{txt}      ({stata "dasp_examples ex_imoda_01"    :example 1: click to run in command window})
{txt}      ({stata "dasp_examples ex_imoda_db_01" :example 1: click to run in dialog box})

{title:Authors}

Abdelkrim Araar
Jean-Yves Duclos

        



{title:Contact}

If you note any problems, please contact {bf:Abdelkrim Araar:} {browse "mailto:aabd@ecn.ulaval.ca"}	                          
