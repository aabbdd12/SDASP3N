{smcl}
{* August 2021}{...}
{hline}
{hi:DASP 3.10 : Distributive Analysis Stata Package}{right:{bf:PEP}}
help for {hi:dpolag }{right:Dialog box:  {bf:{dialog dpolag}}}
{hline}

{title:Decomposition of the Duclos, Esteban and Ray polarization index by population groups} 

{p 8 10}{cmd:dpolag}  {it:varname}  {cmd:,} 
[   
{cmd:HSize(}{it:varname}{cmd:)} 
{cmd:HGroup(}{it:varname}{cmd:)} 
{cmd:ALpha(}{it:real}{cmd:)}
{cmd:FAST(}{it:int}{cmd:)}
{cmd:DEC(}{it:int}{cmd:)} 
]
 

{p}where {p_end}
{p 8 8} {cmd:varname} is the variable on which differences are measured (living standards, incomes, or values for instance). {p_end}


{title:Version} 15.0 and higher.

{title:Description}
{p} This module can be used to perform a decomposition of the DER polarization index (see reference 2) by population groups. {p_end} 
{p} Users should set their surveys' sampling design before using this module (and save their data files). If the sampling design is not set, simple random sampling (SRS) will be automatically assigned by default. {p_end}


{title:Options}

{p 0 4} {cmdab:hsize}   Household size. For example, to compute polarization at the individual level, one will want to weight household-level observations by household size (in addition to sampling weights, best set in survey design). {p_end}

{p 0 4} {cmdab:hgroup}   Variable that identifies the socio-demographic groups. For example, this variable could equal 1 for rural households and 2 for urban ones. When this option is used, the associated varlist should contain only one variable. {p_end}

{p 0 4} {cmdab:alpha}   The parameter alpha (see references). {p_end}

{p 0 4} {cmdab:fast}    Kept for the programs written for earlier versions. The density at every observation is now computed exactly and quickly, even with large data sets: fast(1) and fast(0) give the same results. {p_end}

{p 0 4} {cmdab:dec}    To set the number of decimals used in the display of results. {p_end}



{title:Reference(s)}
{p 4 4 2} 1_ Araar Abdelkrim (2008) {browse "https://ideas.repec.org/p/lvl/lacicr/0806.html":On the Decomposition of Polarization Indices: Illustrations with Chinese and Nigerian Household Surveys}, CIRPEE W.P. 08-06 {p_end}
{p 4 4 2} 2_ Duclos, Esteban and Ray (2004)  {browse "https://ideas.repec.org/a/ecm/emetrp/v72y2004i6p1737-1772.html":Polarization: Concepts, Measurement, Estimation}, Econometrica 72(6), 1737-1772 (2004){p_end}


{title:Examples}
sysuse bkf98I.dta, replace
dpolag exppcz, hgroup(gse) hsize(size)



{title:Authors}
Abdelkrim Araar
Jean-Yves Duclos


{title:Contact}
If you note any problems, please contact {bf:Abdelkrim Araar:} {browse "mailto:aabd@ecn.ulaval.ca"}
