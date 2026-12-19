{smcl}
{* August 2021}{...}
{hline}
{hi:DASP 3.10 : Distributive Analysis Stata Package}{right:{bf:PEP}}
help for {hi:dprogress }{right:Dialog box:  {bf:{dialog dprogress}}}
{hline}

{title:Decomposition of the Kakwani index of progressivity by taxe sources} 

{p 8 10}{cmd:dprogress}  {it:varlist}  {cmd:,} [ 
{cmd:GROSSINC(}{it:varname}{cmd:)} 
{cmd:HSize(}{it:varname}{cmd:)} 
{cmd:TYPE(}{it:string}{cmd:)}
{cmd:DSTE(}{it:int}{cmd:)}
{cmd:DEC(}{it:int}{cmd:)}
{cmd:XFIL(}{it:string}{cmd:)}
{cmd:XSHE(}{it:string}{cmd:)}
{cmd:MODREP(}{it:string}{cmd:)}
 ]


{p}where {p_end}
{p 8 8} {cmd:varlist} is a list of names of the tax variables. {p_end}


{title:Version} 15.0 and higher.

{title:Description}
The command {cmd:dprogress} decomposes the Kakwani progressivity index  by taxe sources.

{title:Remark}
{p}Users should set their surveys' sampling design before using this module  (and save their data files). If the sampling design is not set, simple-random sampling (SRS) will be automatically assigned  by default. {p_end}


{title:Options}

{p 2 8} {cmdab:hsize}        Household size. For example, to compute inequality at the individual level, one will want to weight household-level observations by household size (in addition to sampling weights, best set in survey design). {p_end}

{p 2 8} {cmdab:dec}          To set the number of decimals used in the display of results. {p_end}

{p 2 8} {cmdab:dste}         If "0" is selected, standard errors are not displayed. {p_end}

{p 2 8} {cmd:xshe}   To indicate the name of the sheet of the Excel file. {p_end}

{p 2 8} {cmd:xtit}   To indicate the name of the table of the Excel file. {p_end}

{p 2 8} {cmd:modrep}   Add the option modrep(modify) to modify the Excel file instead of replacing it. {p_end}


{title:Examples}
use vat_source_mx_2012.dta , clear
dprogress iva1_eq iva2_eq iva3_eq iva4_eq iva5_eq iva6_eq iva7_eq iva8_eq iva9_eq iva10_eq, hsize(factor_hog) grossinc(Xeq_12) dste(0)


{title:Authors}
Abdelkrim Araar


{title:Contact}
If you note any problems, please contact {bf:Abdelkrim Araar:} {browse "mailto:aabd@ecn.ulaval.ca"}

{title:Reference(s)}
Huesca, Luis & Abdelkrim, Araar. (2014). {browse  "https://www.researchgate.net/publication/260124997_Progressivity_of_Taxes_and_Transfers_The_Mexican_Case_2012" : Progressivity of Taxes and Transfers: The Mexican Case 2012}. SSRN Electronic Journal. 10.2139/ssrn.2408682. 



