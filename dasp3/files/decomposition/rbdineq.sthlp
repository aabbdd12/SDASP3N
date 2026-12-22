{smcl}
{* August 2021}{...}
{hline}
{hi:DASP 3.10 : Distributive Analysis Stata Package}{right:{bf:PEP}}
help for {hi:rbdineq }{right:Dialog box:  {bf:{dialog rbdineq}}}
{hline}

{title: Decomposition of inequality indices by income components} 

{p 8 10}{cmd:rbdineq}  {it:depvar}  {it:indepvars}  {cmd:,} [ 
{cmd:HSize(}{it:varname}{cmd:)} 
{cmd:APPR(}{it:string}{cmd:)}
{cmd:Index(}{it:string}{cmd:)}
{cmd:METHOD(}{it:string}{cmd:)}
{cmd:MODEL(}{it:string}{cmd:)}
{cmd:REFCAT(}{it:string}{cmd:)}
{cmd:NOCONSTANT}
{cmd:EPSilon(}{it:real}{cmd:)}
{cmd:THETA(}{it:real}{cmd:)}
{cmd:DREGRES(}{it:int}{cmd:)}
{cmd:DEC(}{it:string}{cmd:)}
{cmd:ETHIC(}{it:string}{cmd:)}
 {cmd:DGRA(}{it:int}{cmd:)} {cmd:GVAL(}{it:string}{cmd:)} {cmd:SGRA(}{it:string}{cmd:)} {cmd:EGRA(}{it:string}{cmd:)} {cmd:GCOL(}{it:string}{cmd:)}
 ]
 

{p}where {p_end}
{p 8 8} {it:depvar} is the income, not its logarithm. {p_end}
{p 8 8} {it:indepvars} are the variables that explain it, written as in {help regress}: {cmd:i.zone} for a variable with categories, {cmd:ib3.zone} to take its category 3 as the reference,
{cmd:hhsize} for a continuous variable, {cmd:i.zone#c.hhsize} for an interaction (see {help fvvarlist}). {p_end}
{p 8 8} The former options {cmd:indcat(}{it:varlist}{cmd:)}, the variables with categories, and {cmd:indcon(}{it:varlist}{cmd:)}, the continuous ones, still work. {p_end}


{title:Version} 15.0 and higher.

{title:Description}
{p} The command {cmd:rbdineq} uses the regression-based decomposition approach to decompose inequality indices by income sources. 
The decomposition is performed using the Shapley value or the analytical approach. With the Shapley approach, the user can select among the following inequality indices {p_end}
{p 4 8}{inp:. Gini}{p_end}
{p 4 8}{inp:. Atkinson}{p_end}
{p 4 8}{inp:. Coefficient of variation}{p_end}
{p 4 8}{inp:. Generalized entropy}{p_end}
{title:Options}

{p} With the analytical approach, the user can select among the following inequality indices {p_end}
{p 4 8}{inp:. Gini}{p_end}
{p 4 8}{inp:. Squared coefficient of variation}{p_end}

{title:Options}

{p 0 4} {cmdab:hsize}          Household size. For example, to compute inequality at the individual level, one will want to weight household-level observations by household size (in addition to
sampling weights, best set in survey design). {p_end}

{p 0 4} {cmdab:appr}        By default, the Shapley approach  is used. To use the analytical one, select the option appr(analytic). {p_end}

{p 0 4} {cmdab:method}        By default, when a component is missing from a set, we replace it by its mean value. To replace it by zero, select the option method(zero). {p_end}

{p 0 4} {cmdab:index}    To select the inequality index. By default, the Gini index is used.   {p_end}

{p 4 8}{inp:. gini:  Gini}{p_end}
{p 4 8}{inp:. atk :  Atkinson}{p_end}
{p 4 8}{inp:. cvar:  Coefficient of variation}{p_end}
{p 4 8}{inp:. scvar: Squared coefficient of variation}{p_end}
{p 4 8}{inp:. ge  :  Generalized entropy}{p_end}


{p 0 4} {cmdab:refcat}     How the categories of a variable are compared. By default, refcat(base): each category is a source of income, compared with the one of reference, which is not shown; its
contribution depends on this choice. With refcat(mean), the variable is one source of income, and its contribution does not depend on the category of reference; this contribution is then divided
between all the categories, each one compared with the mean of the variable. It needs method(mean) and the constant. With more than about 10 categories, only the contribution of the variable is given.
An interaction has one line, and its contribution depends on the categories of reference. {p_end}
{p 0 4} {cmdab:epsilon}    To set the Atkinson parameter (epsilon), if this index is selected. By default, epsilon=0.5.   {p_end}

{p 0 4} {cmdab:theta}      To set the generalized entropy parameter (theta), if this index is selected. By default, theta=0.5.   {p_end}

{p 0 4} {cmdab:model}       By default, the linear model specification is used. Select the option model(semilog) for a log-linear specification. {p_end}

{p 0 4} {cmdab:noconstant}       Add this option to suppress the constant term. {p_end}

{p 0 4} {cmdab:dregres}       Add the option dregres(1) to display the regression results. {p_end}

{p 0 4} {cmdab:dec}          To set the number of decimals used in the display of results. {p_end}

{p 0 4} {cmdab:ethic}    The households with the same value of the total, which ranks them. By default, they keep the order of the data. With ethic(balanced), they receive the same rank: the share of
the population with a lower value, plus half of the share of the population with this value. They share their ethical weights: the result does not depend on the order of the data. {p_end}

{p 2 8} {cmd:dgra}   The type of the graph of the decomposition: 1 for a histogram, 2 for squares (the area is the share), 3 for a pie, 4 for a ring. The graph shows the contribution of each variable,
or of each category, and the residual. By default, no graph. {p_end}

{p 2 8} {cmd:gval}   Where the shares are written: gval(legend), in the legend; or gval(graph), on the graph. A part that is too small for its number keeps it in the legend. By default, on the graph
with the squares, and in the legend with the others. {p_end}

{p 2 8} {cmd:sgra}   To save the graph in Stata format (*.gph), indicate the name of the file. {p_end}

{p 2 8} {cmd:egra}   To export the graph (*.png, *.pdf, *.eps...), indicate the name of the file. {p_end}

{p 2 8} {cmd:gcol}   The colours: gcol(soft), by default; gcol(vivid); or gcol(gray), for printing. A number from 1 to 100 is their intensity, and 100 the full colour: gcol(soft 60), or gcol(60) for the vivid colours. {p_end}

{p 2 4} With a graph, the options of {help twoway} are accepted, for example title() or ytitle(). To draw your own results in the same way, see {help decgraph}. {p_end}

{marker results}{...}
{title:Stored results}

{pstd}
{cmd:rbdineq} stores in {cmd:e()} the estimates of its tables, in their order: {cmd:e(b)} and {cmd:e(se)}, the estimates and their standard errors, and {cmd:e(table)}, with the rows b, se, t, pvalue, ll, ul, df and crit, as the {cmd:r(table)} of Stata. The names come from the tables: the row, after the column as an equation when a table has several columns of estimates. After Example 1, the first one is {cmd:Absolute_Contribution:zone_south_east}: {cmd:display _b[Absolute_Contribution:zone_south_east]} gives the estimate, {cmd:display _se[Absolute_Contribution:zone_south_east]} its standard error. Also {cmd:e(df_r)}, {cmd:e(level)}, {cmd:e(conf)}, {cmd:e(cmd)}, {cmd:e(cmdline)} and {cmd:e(title)}. The estimates of the user (a regression, for example) are put aside while {cmd:rbdineq} runs: they come back when it leaves no table of estimates.{p_end}


{title:Examples}

{p 4 4 2}Each example runs by a click on the blue links under it: in the Command window, or in the dialog box filled with the same options.{p_end}

{p 0 4}{cmd:Example 1:}  The inequality explained by the zone, the sector and the size, with a semi-log model.{p_end}

sysuse Nigeria_2004I, clear
rbdineq income i.zone i.sector hhsize, model(semilog) hsize(hhsize) noconstant dregres(1)

{txt}      (Example 1: {stata "dasp_examples ex_rbdineq_01":Run in Command Window} || {stata "dasp_examples ex_rbdineq_db_01":Run in Dialog Box})


{p 0 4}{cmd:Example 2:}  The same with the default model, with a graph.{p_end}

sysuse Nigeria_2004I, clear
rbdineq income i.zone i.sector hhsize, hsize(hhsize) dgra(1)

{txt}      (Example 2: {stata "dasp_examples ex_rbdineq_02":Run in Command Window} || {stata "dasp_examples ex_rbdineq_db_02":Run in Dialog Box})


{p 0 4}{cmd:Example 3:}  The same, with the mean as the reference of the categories.{p_end}

sysuse Nigeria_2004I, clear
rbdineq income i.zone i.sector hhsize, hsize(hhsize) refcat(mean)

{txt}      (Example 3: {stata "dasp_examples ex_rbdineq_03":Run in Command Window} || {stata "dasp_examples ex_rbdineq_db_03":Run in Dialog Box})

{title:Reference(s)}
{p 4 4 2} Abdelkrim Araar and Jean-Yves Duclos (2008), {browse "https://dad.ecn.ulaval.ca/pdf_files/shap_dec_aj.pdf" :An algorithm for computing the Shapley Value}, Mimeo, PEP and CIRPEE, Universite Laval. {p_end} 
An algorithm for computing the Shapley Value

{title:Authors}
Abdelkrim Araar
Jean-Yves Duclos


{title:Contact}
If you note any problems, please contact {bf:Abdelkrim Araar:} {browse "mailto:aabd@ecn.ulaval.ca"}
