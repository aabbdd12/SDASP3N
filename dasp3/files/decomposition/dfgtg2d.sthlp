{smcl}
{* 22dec2026}{...}
{hline}
{hi:DASP 3.10: Distributive Analysis Stata Package}{right:{bf:PEP}}
help for {hi:dfgtg2d}{right:Dialog box: {bf:{dialog dfgtg2d}}}
{hline}

{title:Title}

{p2colset 5 16 18 2}{...}
{p2col:{bf:dfgtg2d} {hline 2}}The change of the FGT index by groups: the sectoral decomposition{p_end}
{p2colreset}{...}


{marker syntax}{...}
{title:Syntax}

{p 8 16 2}
{cmd:dfgtg2d} {it:var1} {it:var2}{cmd:,} {opth hg:roup(varname)} {opt pl:ine(#)} [{it:options}]

{p 4 4 2}
{it:var1} is the living standard of the first year, {it:var2} that of the second one. Use incomes at the same prices.{p_end}

{synoptset 24 tabbed}{...}
{synopthdr}
{synoptline}
{syntab:The two distributions}
{synopt:{opt file1(name)}}the first distribution: a Stata file or an open frame; default: the data in memory{p_end}
{synopt:{opt file2(name)}}the second distribution, in the same way{p_end}
{synopt:{opt hs:ize1(varname)}}the size of the household, in the first distribution{p_end}
{synopt:{opt hs:ize2(varname)}}the size of the household, in the second distribution{p_end}
{p2coldent:* {opth hg:roup(varname)}}the variable of the groups, the same in the two distributions{p_end}

{syntab:The index}
{synopt:{opt al:pha(#)}}the parameter of the FGT index; default 0{p_end}
{p2coldent:* {opt pl:ine(#)}}the poverty line, the same for the two years{p_end}
{synopt:{opt ref(0|1|2)}}the reference: 1, the first year, the default; 2, the second one; 0, the Shapley approach{p_end}

{syntab:The table}
{synopt:{opt dec(#)}}the number of decimals; default 6{p_end}
{synopt:{opt dste(0|1)}}the standard errors, the default, or not{p_end}

{syntab:The graph}
{synopt:{opt dgra(1)}}draw the decomposition; default: no graph{p_end}
{synopt:{opt gcol(soft|vivid|gray #)}}the colours, and their intensity from 1 to 100; default {cmd:soft}{p_end}
{synopt:{opt sgra(filename)}}save the graph{p_end}
{synopt:{opt egra(filename)}}export the graph as an image{p_end}
{synoptline}
{p 4 6 2}* These options are required.{p_end}
{p 4 6 2}The sampling weight of each distribution comes from {help svyset}.{p_end}


{marker description}{...}
{title:Description}

{pstd}
In which groups did poverty change? {cmd:dfgtg2d} divides the change between two surveys among the groups of the population:
the {it:sectoral decomposition} of Ravallion and Huppi (1991). Two things can change:{p_end}

{phang2}
{bf:Poverty inside the groups.} The farmers of the second year are poorer, or less poor, than the farmers of the first one.{p_end}

{phang2}
{bf:The size of the groups.} Families leave the land and go to town. Poverty falls in the country, even if it stays the same in the
towns and in the villages, because the towns are less poor.{p_end}

{pstd}
The effect of a group is its change multiplied by its share of the population. Read the population component as a total, not
group by group.{p_end}

{pstd}
Section 9.5 of the {browse "https://aabbdd12.github.io/SDASP3N/manual/DASP_MANUAL_V310.pdf#page=160":DASP 3.10 manual} gives
the method and the examples. {help dfgtgr} divides the change between growth and redistribution.{p_end}


{marker options}{...}
{title:Options}

{dlgtab:The two distributions}

{phang}
{opt file1(name)} gives the data of the first distribution: a Stata file, or the name of an open frame (Stata 16 or higher).
By default, the data in memory, as they are, with the changes that are not saved.{p_end}

{phang}
{opt file2(name)} gives the data of the second distribution, in the same way.{p_end}

{phang}
{opt hsize1(varname)} and {opt hsize2(varname)} are the sizes of the households in each distribution: the indices are then
those of the persons.{p_end}

{phang}
{opth hgroup(varname)} is the variable of the groups. It is required. The codes of the groups must mean the same thing in the two
files: if a group is in one survey only, the command stops and gives its code. Join this group to another one in the two files,
then run the command again.{p_end}

{dlgtab:The index}

{phang}
{opt alpha(#)} is the parameter of the FGT index: 0 by default, the headcount.{p_end}

{phang}
{opt pline(#)} is the poverty line, the same for the two years. It is required.{p_end}

{phang}
{opt ref(0|1|2)} is the reference: {cmd:1}, the first year, the default; {cmd:2}, the second one; {cmd:0}, the Shapley approach,
without interaction and without a year to choose.{p_end}

{dlgtab:The table}

{phang}
{opt dec(#)} is the number of decimals: 6 by default.{p_end}

{phang}
{opt dste(0|1)}: with {cmd:dste(0)}, the standard errors are not displayed.{p_end}

{dlgtab:The graph}

{phang}
{opt dgra(1)} draws the decomposition. By default, no graph.{p_end}

{phang}
{opt gcol(soft|vivid|gray #)} gives the colours: {cmd:soft}, the default; {cmd:vivid}; or {cmd:gray}, for printing. A number from
1 to 100 is their intensity: {cmd:gcol(soft 60)}.{p_end}

{phang}
{opt sgra(filename)} saves the graph in the Stata format (*.gph); {opt egra(filename)} exports it (*.png, *.pdf, *.eps...).{p_end}

{phang}
With a graph, the options of {help twoway_options} are accepted, for example {cmd:title()}. To draw other results in the same
way, see {help decgraph}.{p_end}


{marker formula}{...}
{title:How it is calculated}

{pstd}
Let φ₁_g and φ₂_g be the shares of the group g in the two years, and P₁_g and P₂_g its indices. With the Shapley approach:{p_end}

      P₂ − P₁  =  Σ_g ((φ₁_g + φ₂_g) / 2) (P₂_g − P₁_g)      the poverty component
               +  Σ_g ((P₁_g + P₂_g) / 2) (φ₂_g − φ₁_g)      the population component

{pstd}
With the first year as the reference:{p_end}

      P₂ − P₁  =  Σ_g φ₁_g (P₂_g − P₁_g)  +  Σ_g P₁_g (φ₂_g − φ₁_g)  +  Σ_g (P₂_g − P₁_g) (φ₂_g − φ₁_g)

{pstd}
The last sum is the interaction.{p_end}


{marker remarks}{...}
{title:Remarks}

{pstd}
The sampling design of each distribution comes from {help svyset}, in its own data. Without {cmd:svyset}, each observation has
the same weight and the sample is a simple random sample. The shares and the indices are all estimates: the standard
error of each component takes it into account. The command gives no standard error for the totals of the second table: you read
{cmd:===}.{p_end}

{pstd}
An observation with a missing value in a variable of the command is left out, with a message that gives the number of
observations left out.{p_end}


{marker results}{...}
{title:Stored results}

{pstd}
{cmd:dfgtg2d} stores in {cmd:e()} the estimates of its tables, in their order: {cmd:e(b)} and {cmd:e(se)}, the estimates and their standard errors, and {cmd:e(table)}, with the rows b, se, t, pvalue, ll, ul, df and crit, as the {cmd:r(table)} of Stata. The names come from the tables: the row, after the column as an equation when a table has several columns of estimates. After Example 1, the first one is {cmd:Initial_Pop_share:Male}: {cmd:display _b[Initial_Pop_share:Male]} gives the estimate, {cmd:display _se[Initial_Pop_share:Male]} its standard error. Also {cmd:e(df_r)}, {cmd:e(level)}, {cmd:e(conf)}, {cmd:e(cmd)}, {cmd:e(cmdline)} and {cmd:e(title)}. The estimates of the user (a regression, for example) are put aside while {cmd:dfgtg2d} runs: they come back when it leaves no table of estimates.{p_end}


{marker examples}{...}
{title:Examples}

{p 4 4 2}Each example runs by a click on the blue links under it: in the Command window, or in the dialog box filled with the same options.{p_end}

{p 0 4}{cmd:Example 1:}  The change of the headcount between 1994 and 1998, split by the sex of the head.{p_end}

sysuse bkf94I, clear
save file_1994, replace
sysuse bkf98I, clear
save file_1998, replace
dfgtg2d exppc exppcz, file1(file_1994.dta) hsize1(size) file2(file_1998.dta) hsize2(size) alpha(0) pline(40000) hgroup(sex) ref(0)

{txt}      (Example 1: {stata "dasp_examples ex_dfgtg2d_01":Run in Command Window} || {stata "dasp_examples ex_dfgtg2d_db_01":Run in Dialog Box})


{p 0 4}{cmd:Example 2:}  The same by area, at the line of 41,099 francs, with a graph.{p_end}

sysuse bkf94I, clear
save file_1994, replace
sysuse bkf98I, clear
save file_1998, replace
dfgtg2d exppc exppcz, file1(file_1994.dta) hsize1(size) file2(file_1998.dta) hsize2(size) alpha(0) pline(41099) hgroup(zone) ref(0) dgra(1)

{txt}      (Example 2: {stata "dasp_examples ex_dfgtg2d_02":Run in Command Window} || {stata "dasp_examples ex_dfgtg2d_db_02":Run in Dialog Box})


{marker references}{...}
{title:References}

{phang}
Ravallion, M. and Huppi, M. (1991). "Measuring Changes in Poverty: a Methodological Case Study of Indonesia during an Adjustment
Period". {it:World Bank Economic Review}, 5(1), 57-82.{p_end}


{marker authors}{...}
{title:Authors}

{pstd}
Abdelkrim Araar and Jean-Yves Duclos{p_end}

{pstd}
For a problem or a question, write to {browse "mailto:aabd@ecn.ulaval.ca":Abdelkrim Araar}.{p_end}
