{smcl}
{* 22dec2026}{...}
{hline}
{hi:DASP 3.10: Distributive Analysis Stata Package}{right:{bf:PEP}}
help for {hi:dpolas}{right:Dialog box: {bf:{dialog dpolas}}}
{hline}

{title:Title}

{p2colset 5 12 14 2}{...}
{p2col:{bf:dpolas} {hline 2}}The decomposition of the DER polarization index by sources of income{p_end}
{p2colreset}{...}


{marker syntax}{...}
{title:Syntax}

{p 8 12 2}
{cmd:dpolas} {varlist} [{cmd:,} {it:options}]

{p 4 4 2}
{it:varlist} is the list of the sources of income, per person, in the same unit: their sum is the living standard. Do not forget
a source.{p_end}

{synoptset 26 tabbed}{...}
{synopthdr}
{synoptline}
{syntab:The persons}
{synopt:{opth hs:ize(varname)}}size of the household; the results then count persons{p_end}

{syntab:The index}
{synopt:{opt al:pha(#)}}how much the identification counts, from 0.25 to 1; default 0.5{p_end}
{synopt:{opt ethic(balanced)}}the persons with the same total income receive the same rank{p_end}

{syntab:The table}
{synopt:{opt dec(#)}}the number of decimals; default 6{p_end}

{syntab:The graph}
{synopt:{opt dgra(1|2|3|4)}}a histogram, squares, a pie or a ring; default: no graph{p_end}
{synopt:{opt gval(legend|graph)}}where the shares are written{p_end}
{synopt:{opt gcol(soft|vivid|gray #)}}the colours, and their intensity from 1 to 100; default {cmd:soft}{p_end}
{synopt:{opt sgra(filename)}}save the graph{p_end}
{synopt:{opt egra(filename)}}export the graph as an image{p_end}
{synoptline}
{p 4 6 2}The sampling weight comes from {help svyset}.{p_end}


{marker description}{...}
{title:Description}

{pstd}
{cmd:dpolas} divides the index of Duclos, Esteban and Ray (DER), the one of {help ipola}, between the sources of income. It does
for polarization what {help diginis} does for the Gini index.{p_end}

{pstd}
The distance between two persons is a difference of incomes. An income is a sum of sources. So the distance is also a sum: one
part for the wages, one part for the harvest, and so on. Add up each part over all the persons, with the weight of their
identification: this is the contribution of the source. A source with a contribution larger than its share of the incomes puts
the persons far from each other.{p_end}

{pstd}
Section 9.16 of the {browse "https://aabbdd12.github.io/SDASP3N/manual/DASP_MANUAL_V310.pdf#page=215":DASP 3.10 manual} gives the method and the examples.{p_end}

{marker options}{...}
{title:Options}

{dlgtab:The persons}

{phang}
{opth hsize(varname)} is the size of the household. The results then count persons, not households.{p_end}

{dlgtab:The index}

{phang}
{opt alpha(#)} says how much the identification counts: from 0.25 to 1, 0.5 by default. With 0, the index is the
Gini index.{p_end}

{phang}
{opt ethic(balanced)}: the persons with the same total income receive the same rank. By default, they keep the order of
the data.{p_end}

{dlgtab:The table}

{phang}
{opt dec(#)} is the number of decimals: 6 by default.{p_end}

{dlgtab:The graph}

{phang}
{opt dgra(1|2|3|4)} draws the decomposition: {cmd:1}, a histogram; {cmd:2}, squares, whose area is the share; {cmd:3}, a pie;
{cmd:4}, a ring. By default, no graph.{p_end}

{phang}
{opt gval(legend|graph)} says where the shares are written: in the legend, or on the graph. A part that is too small for its
number keeps it in the legend. By default, on the graph with the squares, and in the legend with the others.{p_end}

{phang}
{opt gcol(soft|vivid|gray #)} gives the colours: {cmd:soft}, the default; {cmd:vivid}; or {cmd:gray}, for printing. A number from
1 to 100 is their intensity: {cmd:gcol(soft 60)}; alone, it is for the vivid colours.{p_end}

{phang}
{opt sgra(filename)} saves the graph in the Stata format (*.gph); {opt egra(filename)} exports it (*.png, *.pdf, *.eps...).{p_end}

{phang}
With a graph, the options of {help twoway_options} are accepted, for example {cmd:title()}. To draw other results in the same
way, see {help decgraph}.{p_end}


{marker formula}{...}
{title:How it is calculated}

{pstd}
Let aᵢ be the mean gap between the income of the person i and the others, and aᵢⱼ the part of the source j in this gap:
aᵢ = Σⱼ aᵢⱼ. Let μ be the mean income and sⱼ the share of the source j. The contribution of the source j is{p_end}

                 E[ f(yᵢ)ᵅ aᵢⱼ ]
      sⱼ Cⱼ(α) = ───────────────
                      μ¹⁻ᵅ

{pstd}
The density f(yᵢ) is the one of the total income: persons identify with those who have the same total income. The number Cⱼ(α)
is the contribution divided by the share sⱼ; the table calls it a concentration index. With α = 0, it is the concentration index
of {help diginis}.{p_end}

{pstd}
When α rises, the sources of the many persons who live alike count more. Two values of α are two scales: compare two countries,
or two years, with the same α.{p_end}

{marker remarks}{...}
{title:Remarks}

{pstd}
The sampling design comes from {help svyset}: the weight, the strata and the primary sampling units. Without {cmd:svyset},
each observation has the same weight and the sample is a simple random sample.{p_end}

{pstd}
An observation with a missing value in a source or in {cmd:hsize()} is left out, with a message that gives the number of observations
left out.{p_end}


{marker results}{...}
{title:Stored results}

{pstd}
{cmd:dpolas} stores in {cmd:e()} the estimates of its tables, in their order: {cmd:e(b)} and {cmd:e(se)}, the estimates and their standard errors, and {cmd:e(table)}, with the rows b, se, t, pvalue,
ll, ul, df and crit, as the {cmd:r(table)} of Stata. The names come from the tables: the row, after the column as an equation when a table has several columns of estimates. After Example 1, the first
one is {cmd:Income_Share:source1}: {cmd:display _b[Income_Share:source1]} gives the estimate, {cmd:display _se[Income_Share:source1]} its standard error. Also {cmd:e(df_r)}, {cmd:e(level)},
{cmd:e(conf)}, {cmd:e(cmd)}, {cmd:e(cmdline)} and {cmd:e(title)}. The estimates of the user (a regression, for example) are put aside while {cmd:dpolas} runs: they come back when it leaves no table of
estimates.{p_end}

{marker examples}{...}
{title:Examples}

{p 4 4 2}Each example runs by a click on the blue links under it: in the Command window, or in the dialog box filled with the same options.{p_end}

{p 0 4}{cmd:Example 1:}  The polarization index split between the six sources of income.{p_end}

sysuse Nigeria_2004I, clear
dpolas source1-source6, hsize(hhsize)

{txt}      (Example 1: {stata "dasp_examples ex_dpolas_01":Run in Command Window} || {stata "dasp_examples ex_dpolas_db_01":Run in Dialog Box})


{p 0 4}{cmd:Example 2:}  The same, with a graph.{p_end}

sysuse Nigeria_2004I, clear
dpolas source1-source6, hsize(hhsize) dgra(1)

{txt}      (Example 2: {stata "dasp_examples ex_dpolas_02":Run in Command Window} || {stata "dasp_examples ex_dpolas_db_02":Run in Dialog Box})


{marker references}{...}
{title:References}

{phang}
Araar, A. (2008). "On the Decomposition of Polarization Indices: Illustrations with Chinese and Nigerian Household Surveys". Cahier de recherche 08-06, CIRPEE, Université Laval.
{browse "https://ideas.repec.org/p/lvl/lacicr/0806.html":ideas.repec.org}{p_end}

{phang}
Duclos, J.-Y., J. Esteban and D. Ray (2004). "Polarization: Concepts, Measurement, Estimation". {it:Econometrica}, 72(6), 1737-1772.{p_end}


{marker authors}{...}
{title:Authors}

{pstd}
Abdelkrim Araar and Jean-Yves Duclos{p_end}

{pstd}
For a problem or a question, write to {browse "mailto:aabd@ecn.ulaval.ca":Abdelkrim Araar}.{p_end}
