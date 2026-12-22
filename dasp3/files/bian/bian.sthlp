{smcl}
{* December 2026}{...}
{hline}
{hi:DASP 3.10 : Distributive Analysis Stata Package}{right:{bf:PEP}}
help for {hi:bian }{right:Dialog box:  {bf:{dialog bian}}}
{hline}

{title:Benefit Incidence Analysis:}

{p 8 10}{cmd:bian}  {it:varname}  {cmd:,}
[
{cmd:HGroup(}{it:varname}{cmd:)}
{cmd:SGroup(}{it:string}{cmd:)}
{cmd:HSize(}{it:varname}{cmd:)}
{cmd:APProach(}{it:int}{cmd:)}
{cmd:DEC(}{it:int}{cmd:)}
{cmd:DTAB1(}{it:int}{cmd:)}
{cmd:DTAB2(}{it:int}{cmd:)}
{cmd:DTAB3(}{it:int}{cmd:)}
{cmd:DSTE(}{it:int}{cmd:)}
{cmd:LEVEL(}{it:real}{cmd:)}
{cmd:BGEN(}{it:int}{cmd:)}
{cmd:MAINLAB(}{it:string}{cmd:)}
{cmd:FRQ1(}{it:varname}{cmd:)}-{cmd:FRQ6(}{it:varname}{cmd:)}
{cmd:SZ1(}{it:varname}{cmd:)}-{cmd:SZ6(}{it:varname}{cmd:)}
{cmd:IN1(}{it:varname}{cmd:)} -{cmd:IN6(}{it:varname}{cmd:)}
{cmd:DIN1(}{it:varname}{cmd:)}-{cmd:DIN6(}{it:varname}{cmd:)}
{cmd:LBS1(}{it:string}{cmd:)} -{cmd:LBS6(}{it:string}{cmd:)}
{cmd:DGRA(}{it:numlist}{cmd:)}
{cmd:DCI(}{it:string}{cmd:)}
{cmd:SGRA(}{it:string}{cmd:)}
{cmd:EGRA(}{it:string}{cmd:)}
]


{p}where {p_end}
{p 8 8} {cmd:varname} is the welfare variable that ranks the households (for example, the expenditure per capita). {p_end}


{title:Version} 15.0 and higher.

{title:Description}

{p}{cmd:bian} estimates, by group of households (quartiles, quintiles, deciles, or the groups of a variable), the statistics of a benefit
incidence analysis of up to six sectors of a public service (for example, primary and secondary schools). For the sector s, the household
has f users of the service (frq#) and e members eligible to use it (sz#). With the sampling weights w: {p_end}

{p 4 8}{inp:. Share of the users:} the users of the group over all the users, F_g/F, with F = sum of w f;{p_end}
{p 4 8}{inp:. Rate of participation:} the users of the group over its eligible members, F_g/E_g, with E = sum of w e.{p_end}

{p}With approach(2), the public expenditure of the sector, X (din#), is known: in the area r (in#), the unit cost is X_r/F_r and a household
receives the benefit B = f X_r/F_r. Then: {p_end}

{p 4 8}{inp:. Average benefit by eligible member:} B_g/E_g;{p_end}
{p 4 8}{inp:. Average benefit by user:} B_g/F_g;{p_end}
{p 4 8}{inp:. Proportion of benefits:} B_g over all the expenditures of the sectors. When all the sectors have the same groups (hgroup() or
hsize()), a last column gives the proportion of all the sectors.{p_end}

{p}Each statistic is a ratio of totals. With dste(1), its standard error is shown under it, in parentheses: it takes into account the
sampling design (see {help svyset}) and the estimation of the unit costs (the users F_r come from the survey); the groups are taken as
given. {p_end}

{title:Note}

{p 0 4} Users should set their surveys' sampling design before using this module  (and then save their data files). If the sampling design is not set, simple random sampling (SRS) will be automatically assigned
by default. {p_end}


{title:Options}


{p 0 4} {cmdab:hgroup}   Variable that captures a socio-demographic group. For example, this variable could equal 1 for rural households and 2 for urban ones. The groups are those of the values of
this variable; their labels are those of its value labels. {p_end}

{p 0 4} {cmdab:sgroup}   By default, the statistics are computed by quintiles. Select the option "qrt" for quartiles or "dcl" for deciles. Without hgroup() and hsize(), these quantile groups are made,
for each sector, with its eligible members (sz#): they are not the quintiles of the whole population. {p_end}

{p 0 4} {cmdab:hsize}    The size of the household. It serves only to make the quantile groups of the whole population: the persons are ranked by the welfare variable, and all the sectors then have
the same groups. The statistics themselves count the users and the eligible members (frq#, sz#), not the persons. With approach(2), it serves also to compute the expenditure of the households (welfare
times size) for the figure 4. {p_end}

{p 0 4} {cmdab:approach}  By default, the frequency approach is selected (With the frequency approach, we can estimate the participation rates). When information about total public expenditures by
public benefit is available, select the option "2" before proceeding to the estimation of the other statistics.  {p_end}

{p 0 4} {cmdab:dec}      To set the number of decimals used in the display of results. {p_end}

{p 0 4} {cmdab:dtab1}    If this option is selected "dtab1(1)", the shares and the participation rates will be displayed (default). {p_end}

{p 0 4} {cmdab:dtab2}    If this option is selected "dtab2(1)", the average benefits will be displayed (default, with approach(2)). {p_end}

{p 0 4} {cmdab:dtab3}    The proportions of the benefits are displayed by default with approach(2); dtab3(0) hides them. {p_end}

{p 0 4} {cmdab:dste}     With dste(1), the standard errors are displayed under the estimates (by default, they are not). {p_end}

{p 0 4} {cmdab:level}    The confidence level of the intervals of the figures (by default, 95). {p_end}

{p 0 4} {cmdab:bgen}    If this option is selected "bgen(1)" , the benefit variables are generated (benefit by sector and total benefits). {p_end}

{p 0 4} {cmdab:mainlab}   To initialize the label of the public benefit considered (ex. "Education"). {p_end}

{p 0 4} {cmdab:frq1}      To indicate the variable of household frequency for the first sector. This is the number of household members that use the public service provided by sector 1 (ex. 2 children use the primary sector). {p_end}

{p 0 4} {cmdab:frq"i"}     To indicate the variable of household frequency for the i-th sector (i is between 2 and 6). {p_end}

{p 0 4} {cmdab:sz1}      To indicate the variable for the number of eligible household members for the first sector. This is the number of household members that could benefit from the public service
provided by sector 1 (ex. there are 2 children of primary education age ). {p_end}

{p 0 4} {cmdab:sz"i"}     To indicate the variable for the number of eligible household members for the i-th sector (i is between 2 and 6). {p_end}

{p 0 4} {cmdab:lbs1}      To label the first sector (ex. lbs1("Primary") ). {p_end}

{p 0 4} {cmdab:lbs"i"}     To label the i-th sector (ex. lbs2("secondary") ). {p_end}

{p 0 4} {cmdab:in1}       To indicate the regional variable for total public expenditures in the first sector. By default, the values of this variable are set to 1; this supposes that information on
total expenditure is available only at the national level. {p_end}

{p 0 4} {cmdab:in"i"}     To indicate the regional variable for the public total expenditures for the i-th sector. {p_end}

{p 0 4} {cmdab:din1}       To indicate total public expenditures (by regions) for the first sector. {p_end}

{p 0 4} {cmdab:din"i"}     To indicate total public expenditures (by regions) for the i-th sector.  {p_end}


{title:Figures}

{p 0 4} {cmdab:dgra}     The figures to draw, one or several numbers: 1, the share of the users by group; 2, the rate of participation by group; 3, the average benefit by eligible member
(approach(2)); 4, the benefits of all the sectors in % of the expenditure of the group (approach(2) and hsize()). A figure has a bar for each group and sector. {p_end}

{p 0 4} {cmdab:dci}      With dci(yes), the figures show the confidence interval of each bar. {p_end}

{p 0 4} {cmdab:sgra}     To save the graph in Stata format (*.gph). With several figures, the number of the figure is added to the name. {p_end}

{p 0 4} {cmdab:egra}     To export the graph (*.png, *.pdf, ...). With several figures, the number of the figure is added to the name. {p_end}

{p 0 4} The options of {help twoway} can be added, for example title(), ytitle() or scheme(). {p_end}


{title:Stored results}

{p 0 4} r(share), r(rate), r(abe), r(abu), r(pb), r(bexp): the matrices of the statistics (rows: the groups, then the whole population; columns: the sectors), and r(se_share) ... r(se_bexp) their standard errors. {p_end}

{pstd}
{cmd:bian} stores in {cmd:e()} the estimates of its tables, in their order: {cmd:e(b)} and {cmd:e(se)}, the estimates and their standard errors, and {cmd:e(table)}, with the rows b, se, t, pvalue, ll, ul, df and crit, as the {cmd:r(table)} of Stata. The names come from the tables: the row, after the column as an equation when a table has several columns of estimates. After Example 1, the first one is {cmd:Primary:Quintile_1}: {cmd:display _b[Primary:Quintile_1]} gives the estimate, {cmd:display _se[Primary:Quintile_1]} its standard error. Also {cmd:e(df_r)}, {cmd:e(level)}, {cmd:e(conf)}, {cmd:e(cmd)}, {cmd:e(cmdline)} and {cmd:e(title)}. The estimates of the user (a regression, for example) are put aside while {cmd:bian} runs: they come back when it leaves no table of estimates.{p_end}


{title:Examples}

{p 4 4 2}Each example runs by a click on the blue links under it: in the Command window, or in the dialog box filled with the same options.{p_end}

{p 0 4}{cmd:Example 1:}  The benefits of the public schools, by quintile: the frequency approach.{p_end}

sysuse perede94I, clear
bian exppc, mainlab(Public Education) approach(1) frq1(frq_prim) sz1(el_prim) lbs1(Primary) sz2(el_sec) frq2(frq_sec) lbs2(Secondary)

{txt}      (Example 1: {stata "dasp_examples ex_bian_01":Run in Command Window} || {stata "dasp_examples ex_bian_db_01":Run in Dialog Box})


{p 0 4}{cmd:Example 2:}  The same, with the public spending of each sector: the unit-cost approach.{p_end}

sysuse perede94I, clear
bian exppc, mainlab(Education) approach(2) frq1(frq_prim) sz1(el_prim) din1(pri_pub_exp) lbs1(Primary) sz2(el_sec) frq2(frq_sec) din2(sec_pub_exp) lbs2(Secondary)

{txt}      (Example 2: {stata "dasp_examples ex_bian_02":Run in Command Window} || {stata "dasp_examples ex_bian_db_02":Run in Dialog Box})


{p 0 4}{cmd:Example 3:}  The same, with the shares of the benefits.{p_end}

sysuse perede94I, clear
bian exppc, mainlab(Education) approach(2) frq1(frq_prim) sz1(el_prim) din1(pri_pub_exp) lbs1(Primary) sz2(el_sec) frq2(frq_sec) din2(sec_pub_exp) lbs2(Secondary) hsize(size) dste(1) dgra(1 4) dci(yes)

{txt}      (Example 3: {stata "dasp_examples ex_bian_03":Run in Command Window} || {stata "dasp_examples ex_bian_db_03":Run in Dialog Box})

{title:References}

{p 4 4 2}  Davoodi, Hamid R., Erwin R. Tiongson and Sawitree S. Asawanuchit, 2003,
{browse "https://ideas.repec.org/p/imf/imfwpa/2003-227.html": How Useful are Benefit Incidence Analyses of Public Education and Health Spending?}, IMF Working Papers 03/227, International Monetary
Fund.{p_end}
{p 4 4 2}  Demery, Lionel, 1997, Benefit Incidence Analysis, mimeo, World Bank, Washington DC.{p_end}



{title:Authors}
Abdelkrim Araar
Jean-Yves Duclos


{title:Contact}
If you note any problems, please contact {bf:Abdelkrim Araar:} {browse "mailto:aabd@ecn.ulaval.ca"}
