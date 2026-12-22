{smcl}
{* August 2021}{...}
{hline}
{hi:DASP 3.10 : Distributive Analysis Stata Package}{right:{bf:PEP}}
help for {hi:dmdafs }{right:Dialog box:  {bf:{dialog dmdafs}}}
{hline}

{title:Decomposition of the Alkire and Foster (2011) Multidimensional Poverty Index by Dimensions using the Shapley Approach} 
{p 8 10}{cmd:dmdafs}  {it:varlist}  {cmd:,} [ 
{cmd:HSize(}{it:varname}{cmd:)} 
{cmd:w1(}{it:real}{cmd:)}-{cmd:w10(}{it:real}{cmd:)}
{cmd:pl1(}{it:real}{cmd:)}-{cmd:pl10(}{it:real}{cmd:)} 
{cmd:dcut(}{it:real}{cmd:)}
{cmd:XFIL(}{it:string}{cmd:)}
{cmd:MODREP(}{it:string}{cmd:)}
 {cmd:DGRA(}{it:int}{cmd:)} {cmd:SGRA(}{it:string}{cmd:)} {cmd:EGRA(}{it:string}{cmd:)} {cmd:GCOL(}{it:string}{cmd:)}
 ]
 

{p}where {p_end}
{p 8 8} {cmd:varlist} is a list of variables. {p_end}


{title:Version} 15.0 and higher.

{title:Description}
 {p}{cmd:Decomposition of the Alkire and Foster (2011) Multidimensional Poverty Index}  Users should set their surveys' sampling design before using this module 
 (and save their data files). If the sampling design is not set, simple random sampling (SRS) will be automatically assigned 
by default. 




{title:Options} 

{p 2 4} {cmdab:hsize}    Household size. For example, to compute poverty at the individual level, one will want to weight household-level observations by household size (in addition to sampling weights, best set in survey design). {p_end}


{p 2 4} {cmdab:w"j"}    Weight parameters used to estimate the index (see the detailed description below). By default, these parameters are set to 1.  (j is between 1 and 10). {p_end}

{p 2 4} {cmdab:dcut}    Parameter used to estimate the index (see the detailed description below).  By default, this parameter is set to 0.5.   {p_end}

{p 2 4} {cmdab:pl"j"}     Poverty line for the attribute j (j is between 1 and 10). {p_end}

{p 2 4} {cmdab:dec}      To set the number of decimals used in the display of results. {p_end}

{p 2 8} {cmd:xfil}   To indicate the name of the Excel file that will be used to save the results. {p_end}

{p 2 8} {cmd:xtit}   To indicate the name of the table of the Excel file. {p_end}

{p 2 8} {cmd:modrep}   Add the option modrep(modify) to modify the Excel file instead of replacing it. {p_end}


{title:Detailed description:}

Consider a population of individuals, i = 1,...,n, 
with income y_i, and sampling weight w_i. Let f_i = w_i/N, where 
    i=n
N = SUM(w_i). When the data are unweighted, w_i = 1 and N = n. 
    i=1

Suppose that j = 1,...,K, denotes the j-th dimension of poverty 
and z_j denotes the poverty line for dimension j. A general form 
for additive multidimensional poverty indices can be written as: 
                	                            
        	                          
	           i=n
	P(X,z)  =  SUM (f_i)  p(X_i, z)
	           i=1
        	                     
p(X_i, z) is the individual poverty function that determines the contribution of individual i to total poverty P.  



	                

{title:Alkire and Foster (2011) index}   	                            

        	                                                     

	                K                                                          K                                        

	p(X_i, z)  =    SUM w_j ( (z_j - x_i,j) / z_j )^alpha * I(i is poor)  /   SUM w_j

	                j=1         					           j=1                               	                                              
	where 

        I(i is poor) = 1 if SUM_j w_j I(z_j > x_i,j)   >= dcut and zero otherwise; dcut refers to a dimensional cutoff. 


{p 2 8} {cmd:dgra}   The type of the graph of the decomposition: 1 for one bar for each of the four indices, with the share of each dimension; 4 for one ring for each index. By default, no graph. {p_end}

{p 2 8} {cmd:sgra}   To save the graph in Stata format (*.gph), indicate the name of the file. {p_end}

{p 2 8} {cmd:egra}   To export the graph (*.png, *.pdf, *.eps...), indicate the name of the file. {p_end}

{p 2 8} {cmd:gcol}   The colours: gcol(soft), by default; gcol(vivid); or gcol(gray), for printing. A number from 1 to 100 is their intensity, and 100 the full colour: gcol(soft 60), or gcol(60) for the vivid colours. {p_end}

{p 2 4} With a graph, the options of {help twoway} are accepted, for example title() or ytitle(). To draw your own results in the same way, see {help decgraph}. {p_end}

{title:Examples}

{p 4 4 2}Each example runs by a click on the blue links under it: in the Command window, or in the dialog box filled with the same options.{p_end}

{p 0 4}{cmd:Example 1:}  The index of Alkire and Foster with two dimensions, split between the dimensions.{p_end}

sysuse targeting, clear
dmdafs tot98eq haz, dcut(0.5) pl1(1790) pl2(8)

{txt}      ({stata "dasp_examples ex_dmdafs_01"    :example 1: click to run in command window})
{txt}      ({stata "dasp_examples ex_dmdafs_db_01" :example 1: click to run in dialog box})


{p 0 4}{cmd:Example 2:}  Three dimensions in Cameroon, with a graph.{p_end}

sysuse imdi_data, clear
dmdafs nsc_hab nsc_etu nsc_san, hsize(size) dcut(2) pl1(1) pl2(1) pl3(1) dgra(1)

{txt}      ({stata "dasp_examples ex_dmdafs_02"    :example 2: click to run in command window})
{txt}      ({stata "dasp_examples ex_dmdafs_db_02" :example 2: click to run in dialog box})

{title:Authors}

Abdelkrim Araar

Jean-Yves Duclos

        



{title:Contact}

If you note any problems, please contact {bf:Abdelkrim Araar:} {browse "mailto:aabd@ecn.ulaval.ca"}	                          
