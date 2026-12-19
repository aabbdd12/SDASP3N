{smcl}
{* May 2007}{...}
{hline}
{hi:DASP 3.10 : Distributive Analysis Stata Package}{right:{bf:PEP, CIRPEE, World Bank and UNDP}}
help for {hi:imdi }{right:Dialog box:  {bf:{dialog imdi}}}
{hline}

{title: Multidimensional inequality index (Araar, 2009)} 

{p 8 10}{cmd:imdi}  {it:varlist}  {cmd:,} [ 
{cmd:HSize(}{it:varname}{cmd:)} 
{cmd:HGroup(}{it:varname}{cmd:)} 
{cmd:TYPE(}{it:string}{cmd:)}
{cmd:ISHARE(}{it:string}{cmd:)}
{cmd:LAM1(}{it:real}{cmd:)}-{cmd:LAM12(}{it:real}{cmd:)}
{cmd:LAMBDA(}{it:real}{cmd:)}
{cmd:DEC(}{it:int}{cmd:)}]
 

{p}where {p_end}
{p 8 8} {cmd:varlist} is a list of variables (dimension variables). {p_end}


{title:Version} 15.0 and higher.

{title:Description}
The command {cmd:imdi} estimates the multidimensional inequality index (MDI) of Araar (2009).

{title:Remark}
{p}Users should set their surveys' sampling design before using this module  (and save their data files). If the sampling design is not set, simple random sampling (SRS) will be automatically assigned  by default. {p_end}


{title:Options}

{p 0 4} {cmdab:hsize}        Household size. For example, to compute inequality at the individual level, one will want to weight household-level observations by household size (in addition to sampling weights, best set in survey design). {p_end}

{p 0 4} {cmdab:hgroup}   Variable that conditions the analysis on a socio-demographic group. For example, this variable could equal 1 for rural households and 2 for urban ones. When this option is used, the associated varlist should contain only one variable. {p_end}

{p 0 4} {cmdab:type}         If "abs" is selected, the index is the absolute MDI index. {p_end}

{p 0 4} {cmdab:ishare}        By default the dimensional weight is 1/D where D is the number of dimensions. Select the option "yes" to weight by the income shares (see Araar (2009) for more details). {p_end}

{p 0 4} {cmdab:lam"k"}     Parameters used to estimate the MDI index (see Araar (2009) for more details). {p_end}

{p 0 4} {cmdab:lambda} If this parameter is specified, lam"k" = lambda for all k. {p_end} 

{p 0 4} {cmdab:dec}          To set the number of decimals used in the display of results. {p_end}




{title:Examples}
sysuse imdi_data.dta, replace
imdi nsc_hab nsc_etu nsc_san, hsize(size) hgroup(area) lam1(0.5) lam2(0.5) lam3(0.5) 


{title:Reference(s)}
{p 4 4 2} Araar Abdelkrim (2009). {browse "http://www.cirpee.org/recherche/cahiers_du_cirpee/2009/":The Hybrid Multidimensional Index of Inequality}, W.P 45-09 CIRPEE, Universite Laval. {p_end}



{title:Authors}
Abdelkrim Araar
Jean-Yves Duclos


{title:Contact}
If you note any problems, please contact {bf:Abdelkrim Araar:} {browse "mailto:aabd@ecn.ulaval.ca"}
