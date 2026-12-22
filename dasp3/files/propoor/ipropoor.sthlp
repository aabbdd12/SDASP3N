{smcl}
{* December 2026}{...}
{hline}
{hi:DASP 3.10 : Distributive Analysis Stata Package}{right:{bf:PEP}}
help for {hi:ipropoor }{right:Dialog box:  {bf:{dialog ipropoor}}}
{hline}

{title:Pro-poor indices}

{p 8 12}{cmd:ipropoor}  {it:var1 var2}{cmd:,} {cmd:PLINE(}{it:real}{cmd:)} [ {cmd:FILE1(}{it:string}{cmd:)} {cmd:FILE2(}{it:string}{cmd:)} {cmd:HSize1(}{it:varname}{cmd:)}
{cmd:HSize2(}{it:varname}{cmd:)} {cmd:COND1(}{it:string}{cmd:)} {cmd:COND2(}{it:string}{cmd:)} {cmd:ALpha(}{it:real}{cmd:)} {cmd:LEVEL(}{it:real}{cmd:)} {cmd:CONF(}{it:string}{cmd:)}
{cmd:DEC(}{it:int}{cmd:)} ] {p_end}




{title:References}
{p 4 8}Kakwani, N. and E. Pernia (2000), What is pro-poor growth?, {it:Asian Development Review}, 18, 1-16.{p_end}
{p 4 8}Kakwani, N., S. Khandker and H. Son (2003), Poverty equivalent growth rate: with applications to Korea and Thailand, Economic Commission for Africa.{p_end}
{p 4 8}Ravallion, M. and S. Chen (2003), Measuring pro-poor growth, {it:Economics Letters}, 78, 93-99.{p_end}
{title:Version} 15.0 and higher.

{title:Description}

{p}{cmd:ipropoor} estimates three indices of pro-poor growth between two distributions, with their standard errors: the first distribution is before the growth, the second one after. {it:var1} is the
variable of welfare of the first distribution, {it:var2} that of the second one. z is the poverty line, P(z; alpha) the FGT index (normalised by the line), W(z) the index of Watts, F(z) the headcount
and mu the mean. {p_end}

{p}The growth rate of the mean: {p_end}

{p 4 8}{inp:G = mu2/mu1 - 1}{p_end}

{p}The index of Ravallion and Chen (2003): the change of the Watts index, divided by the headcount of the first distribution. It is the mean growth rate of the poor. It is compared with G. {p_end}

{p 4 8}{inp:RC = (W1(z) - W2(z)) / F1(z)}{p_end}

{p}With one file and two variables of the same persons, it is the mean growth rate of the incomes of the persons who were poor: {p_end}

{p 4 8}{inp:RC = mean of (x2/x1 - 1) over the persons with x1 < z}{p_end}

{p}The index of Kakwani and Pernia (2000): the fall of poverty, divided by the fall that a growth of all the incomes at the rate G would give. It is above 1 when the growth reduces poverty more than a neutral growth. {p_end}

{p 4 8}{inp:KP = (P1(z) - P2(z)) / (P1(z) - P1(z mu1/mu2))}{p_end}

{p}The poverty equivalent growth rate (PEGR) of Kakwani, Khandker and Son (2003): the growth rate that, shared by all, would reduce poverty as much as the real growth. The growth is pro-poor when PEGR - G is above 0. {p_end}

{p 4 8}{inp:PEGR = KP G}{p_end}

{p}With one sample, the standard errors take the sampling design of {help svyset} and the covariance of the two distributions, and the intervals use Student. With two files, the samples are
independent and the intervals use the normal law. {p_end}


{title:Options}

{p 0 4} {cmdab:file1}    The data of the first distribution: a stored file, or the name of an open frame (Stata 16 or higher). By default, the data in memory are used as they are, with the changes that are not saved. {p_end}

{p 0 4} {cmdab:file2}    The data of the second distribution: a stored file, or the name of an open frame (Stata 16 or higher). By default, the data in memory are used as they are, with the changes that are not saved. {p_end}

{p 0 4} {cmdab:hsize1}    Household size for the first distribution, to count persons rather than households (the sampling weight comes from {help svyset}). {p_end}

{p 0 4} {cmdab:hsize2}    Household size for the second distribution, to count persons rather than households (the sampling weight comes from {help svyset}). {p_end}

{p 0 4} {cmdab:cond1}    A condition that selects a part of the first distribution, for example cond1(zone==1). {p_end}

{p 0 4} {cmdab:cond2}    A condition that selects a part of the second distribution, for example cond2(zone==2). {p_end}

{p 0 4} {cmdab:pline}    The poverty line z. This option is required. {p_end}

{p 0 4} {cmdab:alpha}    The parameter alpha of the FGT index of the index of Kakwani and Pernia and of the PEGR: 0 by default. {p_end}

{p 0 4} {cmdab:level}    The confidence level, in percent: 95 by default. {p_end}

{p 0 4} {cmdab:conf}    The type of the confidence interval: "ts" (two-sided, the default), "lb" (lower bound) or "ub" (upper bound). {p_end}

{p 0 4} {cmdab:dec}    The number of decimals in the table: 6 by default. {p_end}


{title:Examples}

{p 4 4 2}Each example runs by a click on the blue links under it: in the Command window, or in the dialog box filled with the same options.{p_end}

{p 0 4}{cmd:Example 1:}  The pro-poor indices of the headcount between 1994 and 1998.{p_end}

sysuse bkf94I, clear
save file_1994, replace
sysuse bkf98I, clear
save file_1998, replace
ipropoor exppc exppcz, file1(file_1994) hsize1(size) file2(file_1998) hsize2(size) pline(41099)

{txt}      ({stata "dasp_examples ex_ipropoor_01"    :example 1: click to run in command window})
{txt}      ({stata "dasp_examples ex_ipropoor_db_01" :example 1: click to run in dialog box})


{p 0 4}{cmd:Example 2:}  The same with the poverty gap.{p_end}

sysuse bkf94I, clear
save file_1994, replace
sysuse bkf98I, clear
save file_1998, replace
ipropoor exppc exppcz, file1(file_1994) hsize1(size) file2(file_1998) hsize2(size) pline(41099) alpha(1)

{txt}      ({stata "dasp_examples ex_ipropoor_02"    :example 2: click to run in command window})
{txt}      ({stata "dasp_examples ex_ipropoor_db_02" :example 2: click to run in dialog box})

{title:Authors}
Abdelkrim Araar
Jean-Yves Duclos


{title:Contact}
If you note any problems, please contact {bf:Abdelkrim Araar:} {browse "mailto:aabd@ecn.ulaval.ca"}
