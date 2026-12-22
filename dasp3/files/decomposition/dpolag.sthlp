{smcl}
{* 22dec2026}{...}
{hline}
{hi:DASP 3.10: Distributive Analysis Stata Package}{right:{bf:PEP}}
help for {hi:dpolag}{right:Dialog box: {bf:{dialog dpolag}}}
{hline}

{title:Title}

{p2colset 5 12 14 2}{...}
{p2col:{bf:dpolag} {hline 2}}The decomposition of the DER polarization index by population groups{p_end}
{p2colreset}{...}


{marker syntax}{...}
{title:Syntax}

{p 8 12 2}
{cmd:dpolag} {varname}{cmd:,} {opth hg:roup(varname)} [{it:options}]

{p 4 4 2}
{it:varname} is the variable of welfare, for example the expenditure per person.{p_end}

{synoptset 26 tabbed}{...}
{synopthdr}
{synoptline}
{syntab:The persons}
{synopt:{opth hs:ize(varname)}}size of the household; the results then count persons{p_end}
{p2coldent:* {opth hg:roup(varname)}}the variable of the groups{p_end}

{syntab:The index}
{synopt:{opt al:pha(#)}}how much the identification counts, from 0.25 to 1; default 0.5{p_end}
{synopt:{opt op:tion(1|2)}}the rule of the bandwidth of the densities of the groups; default 1{p_end}

{syntab:The table}
{synopt:{opt dec(#)}}the number of decimals; default 3{p_end}

{syntab:The graph}
{synopt:{opt dgra(1|2|3|4)}}a histogram, squares, a pie or a ring; default: no graph{p_end}
{synopt:{opt gval(legend|graph)}}where the shares are written{p_end}
{synopt:{opt gcol(soft|vivid|gray #)}}the colours, and their intensity from 1 to 100; default {cmd:soft}{p_end}
{synopt:{opt sgra(filename)}}save the graph{p_end}
{synopt:{opt egra(filename)}}export the graph as an image{p_end}
{synoptline}
{p 4 6 2}* This option is required.{p_end}
{p 4 6 2}The sampling weight comes from {help svyset}.{p_end}


{marker description}{...}
{title:Description}

{pstd}
A society is polarized when its members gather in groups that are far from each other. Are these poles the towns and the
villages? Or are they inside each of them? {cmd:dpolag} divides the index of Duclos, Esteban and Ray (DER), the one of
{help ipola}, between the groups.{p_end}

{pstd}
The DER index adds up two feelings. A person feels close to those who have her income: this is the identification. She feels
far from the others: this is the alienation. Divide the population into groups. One part of the index remains inside each group,
when its members look only at each other. The rest comes from the gaps between the groups.{p_end}

{pstd}
The output has three tables. The first one splits the index of the population in two parts: inside the groups, and between them.
The second one gives the share of each group in the population and in the incomes, its own index, and the ratio R. The third one
gives the contribution of each group, with its deficit (D) and its surplus (S).{p_end}

{pstd}
Section 9.15 of the {browse "https://aabbdd12.github.io/SDASP3N/manual/DASP_MANUAL_V310.pdf#page=211":DASP 3.10 manual} gives the method and the examples.{p_end}

{marker options}{...}
{title:Options}

{dlgtab:The persons}

{phang}
{opth hsize(varname)} is the size of the household. The results then count persons, not households.{p_end}

{phang}
{opth hgroup(varname)} is the variable of the groups, for example 1 for the rural households and 2 for the urban ones. It is
required.{p_end}

{dlgtab:The index}

{phang}
{opt alpha(#)} says how much the identification counts: from 0.25 to 1, 0.5 by default. With 0, the index is the
Gini index.{p_end}

{phang}
{opt option(1|2)} is the rule of the bandwidth of the density of each group, from Duclos, Esteban and Ray (2004):
{cmd:1}, 4.7 N^(−1/2) σ α^0.1, for a distribution close to the normal one; {cmd:2}, their rule for a skewed distribution, with the
interquartile range and the standard deviation of the logarithms. When the skewness of the incomes passes 6, rule 2 is
used.{p_end}

{dlgtab:The table}

{phang}
{opt dec(#)} is the number of decimals: 3 by default.{p_end}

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
Let D(α) be the index of the population, and D_g(α) the one of the group g alone. Let φ_g be its share of the population and s_g
its share of the incomes. Then (Araar 2008):{p_end}

      D(α)  =  Σ_g φ_g^(1+α) s_g^(1−α) R_g D_g(α)   +   D̃(α)

{pstd}
The first part is inside the groups; the second one, D̃(α), is between them. The number R_g corrects the index of the group for
the other groups: in the population, a person also meets persons of other groups who have her income, so her identification is
not the one she has inside her group.{p_end}

{pstd}
A person is far from those who are richer: this is the deficit (D). She is also far from those who are poorer: this is the surplus
(S). For the whole population, D + S is the index.{p_end}

{pstd}
The line {it:Pure between-group polarization index} is the index when each person has the mean of her group. It is close to the
part between the groups, but not equal to it.{p_end}

{marker remarks}{...}
{title:Remarks}

{pstd}
The sampling design comes from {help svyset}: the weight, the strata and the primary sampling units. Without {cmd:svyset},
each observation has the same weight and the sample is a simple random sample.{p_end}

{pstd}
The index of a group is the one that {help ipola} gives with {cmd:hgroup()}: its density is calculated with the observations of the
group only.{p_end}

{pstd}
The command gives the estimates only. For the standard error of the index of the population or of a group, use
{help ipola}.{p_end}

{pstd}
An observation with a missing value in the variable, in {cmd:hsize()} or in {cmd:hgroup()} is left out, with a message that gives the number of observations
left out.{p_end}


{marker results}{...}
{title:Stored results}

{pstd}
{cmd:dpolag} stores in {cmd:e()} the estimates of its tables, in their order: {cmd:e(b)} and {cmd:e(se)}, the estimates and their standard errors, and {cmd:e(table)}, with the rows b, se, t, pvalue,
ll, ul, df and crit, as the {cmd:r(table)} of Stata. The names come from the tables: the row, after the column as an equation when a table has several columns of estimates. After Example 1, the first
one is {cmd:Absolute_Contribution:Intra_Group}: {cmd:display _b[Absolute_Contribution:Intra_Group]} gives the estimate, {cmd:display _se[Absolute_Contribution:Intra_Group]} its standard error. Also
{cmd:e(df_r)}, {cmd:e(level)}, {cmd:e(conf)}, {cmd:e(cmd)}, {cmd:e(cmdline)} and {cmd:e(title)}. The estimates of the user (a regression, for example) are put aside while {cmd:dpolag} runs: they come
back when it leaves no table of estimates.{p_end}

{marker examples}{...}
{title:Examples}

{p 4 4 2}Each example runs by a click on the blue links under it: in the Command window, or in the dialog box filled with the same options.{p_end}

{p 0 4}{cmd:Example 1:}  The polarization index split between the socio-economic groups.{p_end}

sysuse bkf98I, clear
dpolag exppcz, hgroup(gse) hsize(size)

{txt}      (Example 1: {stata "dasp_examples ex_dpolag_01":Run in Command Window} || {stata "dasp_examples ex_dpolag_db_01":Run in Dialog Box})


{p 0 4}{cmd:Example 2:}  The same, with a graph.{p_end}

sysuse bkf98I, clear
dpolag exppcz, hgroup(gse) hsize(size) dgra(1)

{txt}      (Example 2: {stata "dasp_examples ex_dpolag_02":Run in Command Window} || {stata "dasp_examples ex_dpolag_db_02":Run in Dialog Box})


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
