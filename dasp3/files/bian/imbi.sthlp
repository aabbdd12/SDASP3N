{smcl}
{* 22dec2026}{...}
{hline}
{hi:DASP 3.10: Distributive Analysis Stata Package}{right:{bf:PEP}}
help for {hi:imbi}{right:Dialog box: {bf:{dialog imbi}}}
{hline}

{title:Title}

{p2colset 5 10 12 2}{...}
{p2col:{bf:imbi} {hline 2}}Marginal benefit incidence{p_end}
{p2colreset}{...}


{marker syntax}{...}
{title:Syntax}

{p 8 10 2}
{cmd:imbi} {it:users} {it:eligible}{cmd:,} {opth wel:fare(varname)} {opth hr:egion(varname)} [{it:options}]

{p 4 4 2}
{it:users} is the number of users of the public service in the household (or its benefit), {it:eligible} the number of members
of the household who are eligible to use it.{p_end}

{synoptset 26 tabbed}{...}
{synopthdr}
{synoptline}
{syntab:The data}
{p2coldent:* {opth wel:fare(varname)}}the variable of welfare, which makes the quintiles{p_end}
{p2coldent:* {opth hr:egion(varname)}}the region{p_end}
{synopt:{opt appr(aq|dlle)}}the model of Ajwad and Wodon, or the derivative of a local regression; default {cmd:aq}{p_end}

{syntab:The results}
{synopt:{opt dste(0|1)}}the standard errors; default 0{p_end}
{synopt:{opt level(#)}}the level of confidence of the figure 1; default 95{p_end}
{synopt:{opt drr(0|1)}}the results of {cmd:regress} and {cmd:nl}; default 0{p_end}
{synopt:{opt dec(#)}}the number of decimals; default 6{p_end}

{syntab:The graph}
{synopt:{opt dgra(numlist)}}the figures 1 and 2{p_end}
{synopt:{opt dci(yes)}}the interval of the marginal benefit{p_end}
{synopt:{opt sgra(filename)}}save the graph{p_end}
{synopt:{opt egra(filename)}}export the graph as an image{p_end}

{syntab:The local regression, appr(dlle)}
{synopt:{opt band(#)}}the bandwidth; default 0.1{p_end}
{synopt:{opt min(#)} {opt max(#)}}the range of the rates of the regions; default 0 and 1{p_end}
{synoptline}
{p 4 6 2}* These options are required.{p_end}
{p 4 6 2}The sampling weight comes from {help svyset}.{p_end}


{marker description}{...}
{title:Description}

{pstd}
The average incidence of {help bian} describes the service as it is. It does not say who would gain if the service extends. A
survey observes only one year, but it observes many regions: some have many schools, others few. {cmd:imbi} compares the regions.
When the rate of participation of a region is higher, is the rate of the poor higher too, and by how much? This is the marginal
benefit of each quintile.{p_end}

{pstd}
Section 15.2 of the {browse "https://aabbdd12.github.io/SDASP3N/manual/DASP_MANUAL_V310.pdf#page=355":DASP 3.10 manual} gives the method and the examples.{p_end}

{marker options}{...}
{title:Options}

{dlgtab:The data}

{phang}
{opth welfare(varname)} is the variable of welfare, which makes the quintiles, and {opth hregion(varname)} the region. They are
required.{p_end}

{phang}
{opt appr(aq|dlle)}: {cmd:aq}, the default, the model of Ajwad and Wodon (2002): the rate of each quintile is regressed on the
rate of its region; {cmd:dlle}, the marginal benefit is the derivative of a local regression (see {help cnpe}), drawn for each
quintile. With only one rate for each region, this curve needs many regions, and a large bandwidth.{p_end}

{dlgtab:The results}

{phang}
{opt dste(1)} shows the standard errors of the coefficients and of the marginal benefits. {opt level(#)} is the level of
confidence of the figure 1: 95 by default.{p_end}

{phang}
{opt drr(1)} shows the results of {cmd:regress} and {cmd:nl}.{p_end}

{phang}
{opt dec(#)} is the number of decimals: 6 by default.{p_end}

{dlgtab:The graph}

{phang}
{opt dgra(numlist)} draws the figures 1 and 2 of the model, and {opt dci(yes)} the interval of the marginal benefit.{p_end}

{phang}
{opt sgra(filename)} saves the graph in the Stata format (*.gph); {opt egra(filename)} exports it (*.png, *.pdf...).{p_end}

{dlgtab:The local regression, appr(dlle)}

{phang}
{opt band(#)} is the bandwidth of the local regression: 0.1 by default. {opt min(#)} and {opt max(#)} give the range of the
rates of the regions: 0 and 1 by default.{p_end}


{marker remarks}{...}
{title:Remarks}

{pstd}
The sampling design comes from {help svyset}: the weight, the strata and the primary sampling units. Without {cmd:svyset},
each observation has the same weight and the sample is a simple random sample.{p_end}

{pstd}
An observation with a missing value in a variable, in {cmd:welfare()} or in {cmd:hregion()} is left out, with a message that gives the number of observations
left out.{p_end}


{marker results}{...}
{title:Stored results}

{p 0 4} e(mbi): the marginal benefits of the quintiles; e(se_mbi): their standard errors; e(abi): the average benefits. {p_end}

{marker examples}{...}
{title:Examples}

{p 4 4 2}Each example runs by a click on the blue links under it: in the Command window, or in the dialog box filled with the same options.{p_end}

{p 0 4}{cmd:Example 1:}  The marginal benefit of the primary schools, by the approach of Ajwad and Wodon.{p_end}

sysuse imbi_data, clear
imbi u_pri e_pri, welfare(pcexpdr) hregion(state) appr(aq)

{txt}      (Example 1: {stata "dasp_examples ex_imbi_01":Run in Command Window} || {stata "dasp_examples ex_imbi_db_01":Run in Dialog Box})


{p 0 4}{cmd:Example 2:}  The same, with the standard errors and the graphs, with confidence intervals.{p_end}

sysuse imbi_data, clear
imbi u_pri e_pri, welfare(pcexpdr) hregion(state) appr(aq) dste(1) dgra(1 2) dci(yes)

{txt}      (Example 2: {stata "dasp_examples ex_imbi_02":Run in Command Window} || {stata "dasp_examples ex_imbi_db_02":Run in Dialog Box})


{p 0 4}{cmd:Example 3:}  A local linear estimate between the percentiles 0.7 and 0.9.{p_end}

sysuse imbi_data, clear
imbi u_pri e_pri, welfare(pcexpdr) hregion(state) min(0.7) max(0.9) band(0.1) appr(dlle)

{txt}      (Example 3: {stata "dasp_examples ex_imbi_03":Run in Command Window} || {stata "dasp_examples ex_imbi_db_03":Run in Dialog Box})


{marker references}{...}
{title:References}

{phang}
Ajwad, M. I. and Q. Wodon (2002). "Who Benefits from Increased Access to Public Services at the Local Level? A Marginal Benefit Incidence Analysis for Education and Basic Infrastructure". MPRA Paper 12309.{p_end}

{phang}
Lanjouw, P. and M. Ravallion (1999). "Benefit Incidence, Public Spending Reforms, and the Timing of Program Capture". {it:World Bank Economic Review}, 13(2), 257-273.{p_end}


{marker authors}{...}
{title:Authors}

{pstd}
Abdelkrim Araar and Jean-Yves Duclos{p_end}

{pstd}
For a problem or a question, write to {browse "mailto:aabd@ecn.ulaval.ca":Abdelkrim Araar}.{p_end}
