{smcl}
{* 22dec2026}{...}
{hline}
{hi:DASP 3.10: Distributive Analysis Stata Package}{right:{bf:PEP}}
help for {hi:bian}{right:Dialog box: {bf:{dialog bian}}}
{hline}

{title:Title}

{p2colset 5 10 12 2}{...}
{p2col:{bf:bian} {hline 2}}Benefit incidence analysis{p_end}
{p2colreset}{...}


{marker syntax}{...}
{title:Syntax}

{p 8 10 2}
{cmd:bian} {varname}{cmd:,} {opth frq1(varname)} [{it:options}]

{p 4 4 2}
{it:varname} is the variable of welfare, which ranks the households, for example the expenditure per person.{p_end}

{synoptset 26 tabbed}{...}
{synopthdr}
{synoptline}
{syntab:The sectors (# from 1 to 6)}
{p2coldent:* {opth frq#(varname)}}the users of the sector in the household{p_end}
{synopt:{opth sz#(varname)}}the members of the household who are eligible; default: {cmd:frq#}{p_end}
{synopt:{opth in#(varname)}}the area for which the expenditure is known; default: the country{p_end}
{synopt:{opth din#(varname)}}the public expenditure of the sector, in the area of the household{p_end}
{synopt:{opt lbs#(text)}}the name of the sector; default {it:Sector_#}{p_end}

{syntab:The groups and the approach}
{synopt:{opt app:roach(1|2)}}the frequencies; the frequencies and the expenditures; default 1{p_end}
{synopt:{opt sg:roup(qrt|qnt|dcl)}}quartiles, quintiles or deciles; default {cmd:qnt}{p_end}
{synopt:{opth hs:ize(varname)}}size of the household: the quantiles of the persons, the same for all the sectors{p_end}
{synopt:{opth hg:roup(varname)}}groups given by a variable, in the place of the quantiles{p_end}

{syntab:The results}
{synopt:{opt dtab1(0|1)} {opt dtab2(0|1)} {opt dtab3(0|1)}}the shares and the rates; the average benefits; the proportions of the benefits{p_end}
{synopt:{opt dste(0|1)}}the standard errors; default 0{p_end}
{synopt:{opt level(#)}}the level of confidence of the figures; default 95{p_end}
{synopt:{opt bgen(1)}}make the variables of the unit costs and of the benefits{p_end}
{synopt:{opt dec(#)}}the number of decimals; default 3{p_end}
{synopt:{opt mainlab(text)}}the name of the service{p_end}

{syntab:The graph}
{synopt:{opt dgra(numlist)}}the figures 1 to 4{p_end}
{synopt:{opt dci(yes)}}their confidence intervals{p_end}
{synopt:{opt sgra(filename)}}save the graph{p_end}
{synopt:{opt egra(filename)}}export the graph as an image{p_end}
{synoptline}
{p 4 6 2}* This option is required.{p_end}
{p 4 6 2}The sampling weight comes from {help svyset}.{p_end}


{marker description}{...}
{title:Description}

{pstd}
A benefit incidence analysis combines two sources. The household survey tells who uses a public service: for example, how many
children of the household go to a public primary school. The public accounts tell how much the state spends on this service.
{cmd:bian} combines them, by group of households (quartiles, quintiles, deciles, or the groups of a variable), for up to six sectors
of the same service: primary, secondary and higher education, for example.{p_end}

{pstd}
For the sector s, the household has f users of the service ({cmd:frq#()}) and e members eligible to use it ({cmd:sz#()}). With the
sampling weights w, the first approach gives the share of the users of each group k, Fₖ/F, where F is the number of
users weighted by w, and its rate of participation, Fₖ/Eₖ, where Eₖ is the number of its eligible members weighted by w.
With {cmd:approach(2)}, the public expenditure of the sector, X ({cmd:din#()}), is known: in the area r ({cmd:in#()}), the unit cost is
Xᵣ/Fᵣ, and a household receives the benefit f Xᵣ/Fᵣ. The command then gives the average benefits and the proportions of the
benefits.{p_end}

{pstd}
Section 15.1 of the {browse "https://aabbdd12.github.io/SDASP3N/manual/DASP_MANUAL_V310.pdf#page=348":DASP 3.10 manual} gives the method and the examples.{p_end}

{marker options}{...}
{title:Options}

{dlgtab:The sectors (# from 1 to 6)}

{phang}
{opth frq#(varname)} is the number of users of the sector # in the household: {cmd:frq1()} is required, {cmd:frq2()} to
{cmd:frq6()} add other sectors.{p_end}

{phang}
{opth sz#(varname)} is the number of members of the household who are eligible to use the sector, for example the children of
the age of the school: by default, the users.{p_end}

{phang}
{opth in#(varname)} is the area for which the public expenditure is known, for example the region. By default, the whole
country is one area.{p_end}

{phang}
{opth din#(varname)} is the public expenditure of the sector in the area of the household: the same value for all the
households of an area. It is needed with {cmd:approach(2)}.{p_end}

{phang}
{opt lbs#(text)} is the name of the sector, in the tables and the figures.{p_end}

{dlgtab:The groups and the approach}

{phang}
{opt approach(1|2)}: {cmd:1}, the default, uses the frequencies only; {cmd:2} uses also the public expenditures, and gives the
benefits.{p_end}

{phang}
{opt sgroup(qrt|qnt|dcl)}: the groups are the quartiles, the quintiles, the default, or the deciles of the variable of
welfare.{p_end}

{phang}
{opth hsize(varname)} is the size of the household. It serves only to make the quantiles of the persons, the same for all the
sectors: each quantile has the same share of the persons. Without it, the quantiles of each sector are made with its eligible
members. The statistics still count the users and the eligible members.{p_end}

{phang}
{opth hgroup(varname)} gives the groups by a variable, in the place of the quantiles.{p_end}

{dlgtab:The results}

{phang}
{opt dtab1(0|1)}, {opt dtab2(0|1)} and {opt dtab3(0|1)} show or hide the three tables: the shares and the rates; the average
benefits; the proportions of the benefits.{p_end}

{phang}
{opt dste(1)} shows the standard errors. {opt level(#)} is the level of confidence of the figures: 95 by default.{p_end}

{phang}
{opt bgen(1)} makes the variables of the unit cost, {cmd:_UB_Sec_#}, and of the benefit, {cmd:_B_Sec_#}, of each sector, and
{cmd:_B_All}, the benefit of all the sectors.{p_end}

{phang}
{opt dec(#)} is the number of decimals: 3 by default. {opt mainlab(text)} is the name of the service.{p_end}

{dlgtab:The graph}

{phang}
{opt dgra(numlist)} draws one figure or several: {cmd:1}, the shares of the users; {cmd:2}, the rates of participation;
{cmd:3}, the average benefit by eligible member; {cmd:4}, the benefits of all the sectors in percent of the expenditure of the
group (it needs {cmd:hsize()}). {opt dci(yes)} adds their confidence intervals.{p_end}

{phang}
{opt sgra(filename)} saves the graph in the Stata format (*.gph); {opt egra(filename)} exports it (*.png, *.pdf...).{p_end}


{marker remarks}{...}
{title:Remarks}

{pstd}
The sampling design comes from {help svyset}: the weight, the strata and the primary sampling units. Without {cmd:svyset},
each observation has the same weight and the sample is a simple random sample.{p_end}

{pstd}
An observation with a missing value in the variable of welfare, a sector, a size or a group is left out, with a message that gives the number of observations
left out.{p_end}


{marker results}{...}
{title:Stored results}

{p 0 4} r(share), r(rate), r(abe), r(abu), r(pb), r(bexp): the matrices of the statistics (rows: the groups, then the whole population; columns: the sectors), and r(se_share) ... r(se_bexp) their standard errors. {p_end}

{pstd}
{cmd:bian} stores in {cmd:e()} the estimates of its tables, in their order: {cmd:e(b)} and {cmd:e(se)}, the estimates and their standard errors, and {cmd:e(table)}, with the rows b, se, t, pvalue, ll,
ul, df and crit, as the {cmd:r(table)} of Stata. The names come from the tables: the row, after the column as an equation when a table has several columns of estimates. After Example 1, the first one
is {cmd:Primary:Quintile_1}: {cmd:display _b[Primary:Quintile_1]} gives the estimate, {cmd:display _se[Primary:Quintile_1]} its standard error. Also {cmd:e(df_r)}, {cmd:e(level)}, {cmd:e(conf)},
{cmd:e(cmd)}, {cmd:e(cmdline)} and {cmd:e(title)}. The estimates of the user (a regression, for example) are put aside while {cmd:bian} runs: they come back when it leaves no table of
estimates.{p_end}

{marker examples}{...}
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


{marker references}{...}
{title:References}

{phang}
Demery, L. (1997). "Benefit Incidence Analysis". Mimeo, World Bank, Washington DC.{p_end}

{phang}
Davoodi, H. R., E. R. Tiongson and S. S. Asawanuchit (2003). "How Useful are Benefit Incidence Analyses of Public Education and Health Spending?". IMF Working Paper 03/227, International Monetary Fund.{p_end}


{marker authors}{...}
{title:Authors}

{pstd}
Abdelkrim Araar and Jean-Yves Duclos{p_end}

{pstd}
For a problem or a question, write to {browse "mailto:aabd@ecn.ulaval.ca":Abdelkrim Araar}.{p_end}
