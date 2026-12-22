{smcl}
{* 22dec2026}{...}
{hline}
{hi:DASP 3.10: Distributive Analysis Stata Package}{right:{bf:PEP}}
help for {hi:rbdineq}{right:Dialog box: {bf:{dialog rbdineq}}}
{hline}

{title:Title}

{p2colset 5 13 15 2}{...}
{p2col:{bf:rbdineq} {hline 2}}What explains inequality: the regression-based decomposition{p_end}
{p2colreset}{...}


{marker syntax}{...}
{title:Syntax}

{p 8 13 2}
{cmd:rbdineq} {it:depvar} {it:indepvars} [{cmd:,} {it:options}]

{p 4 4 2}
{it:depvar} is the income, not its logarithm. {it:indepvars} explain it: continuous variables ({cmd:hhsize}), variables with
categories ({cmd:i.zone}, {cmd:ib6.zone}) and interactions ({cmd:i.zone#c.hhsize}), as in {help fvvarlist}.{p_end}

{synoptset 26 tabbed}{...}
{synopthdr}
{synoptline}
{syntab:The regression}
{synopt:{opt model(linear|semilog)}}explain the income, or its logarithm; default {cmd:linear}{p_end}
{synopt:{opt refcat(base|mean)}}compare the categories with the reference, or with the mean of the variable; default {cmd:base}{p_end}
{synopt:{opt nocons:tant}}the regression without the constant{p_end}
{synopt:{opt dregres(0|1)}}show the regression; default 0{p_end}
{synopt:{opth hs:ize(varname)}}size of the household; the results then count persons{p_end}

{syntab:The index}
{synopt:{opt appr(shapley|analytic)}}the Shapley approach, or the formulas; default {cmd:shapley}{p_end}
{synopt:{opt index(name)}}the index: {cmd:gini}, {cmd:atk}, {cmd:cvar} or {cmd:ge}; with the formulas, {cmd:gini} or {cmd:scvar}; default {cmd:gini}{p_end}
{synopt:{opt eps:ilon(#)}}the parameter of the index of Atkinson; default 0.5{p_end}
{synopt:{opt theta(#)}}the parameter of the entropy index; default 0.5{p_end}
{synopt:{opt method(mean|zero)}}what replaces a variable that is taken away; default {cmd:mean}{p_end}
{synopt:{opt ethic(balanced)}}the persons with the same income receive the same rank{p_end}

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
How much of the inequality comes from the region, from the size of the household, from education? These variables are not
incomes. {cmd:rbdineq} turns them into incomes with a regression, then it divides the index between them, with the Shapley
approach of {help dsineqs}.{p_end}

{pstd}
A regression gives a price to each variable. If one more person in the household goes with 1,644 naira less for each member, then
a household of 5 persons has a {it:source} of −1,644 × 5 naira. Each variable gives such a source to each household. What the
regression does not explain is one more source, the {it:residual}: the inequality between persons who are alike for the variables
of the model. It is often the largest part.{p_end}

{pstd}
Section 9.13 of the {browse "https://aabbdd12.github.io/SDASP3N/manual/DASP_MANUAL_V310.pdf#page=197":DASP 3.10 manual} gives the method and the examples.{p_end}

{marker options}{...}
{title:Options}

{dlgtab:The regression}

{phang}
{opt model(linear|semilog)}: {cmd:linear} explains the income; {cmd:semilog} explains its logarithm, so that a variable changes
the income by a percentage, and not by an amount. The logarithm does not exist for an income of 0: these observations are left
out.{p_end}

{phang}
{opt refcat(base|mean)}: with {cmd:base}, the default, each category is compared with the category of reference, and its part
depends on this choice. With {cmd:mean}, each category is compared with the mean of its variable, and the parts do not depend on
the reference. {cmd:refcat(mean)} needs the constant and {cmd:method(mean)}.{p_end}

{phang}
{opt noconstant} estimates the regression without the constant.{p_end}

{phang}
{opt dregres(1)} shows the regression before the decomposition.{p_end}

{phang}
{opth hsize(varname)} is the size of the household. The results then count persons, not households.{p_end}

{dlgtab:The index}

{phang}
{opt appr(shapley|analytic)}: {cmd:shapley}, the default, takes the mean of the effect of each variable over all the orders.
{cmd:analytic} uses formulas: with the linear model, for the Gini index and for the square of the coefficient of variation.{p_end}

{phang}
{opt index(name)} is the index: {cmd:gini}, the Gini index (the default); {cmd:atk}, the index of Atkinson; {cmd:cvar}, the
coefficient of variation; {cmd:ge}, the generalised entropy index. With {cmd:appr(analytic)}: {cmd:gini} or {cmd:scvar}, the square
of the coefficient of variation.{p_end}

{phang}
{opt epsilon(#)} is the parameter of the index of Atkinson, and {opt theta(#)} the one of the entropy index: 0.5 by
default.{p_end}

{phang}
{opt method(mean|zero)}: when the Shapley approach takes a variable away, its source is replaced by its mean, the default,
or by zero.{p_end}

{phang}
{opt ethic(balanced)}: the persons with the same income receive the same rank. By default, they keep the order of the
data.{p_end}

{dlgtab:The table}

{phang}
{opt dec(#)} is the number of decimals: 6 by default.{p_end}

{dlgtab:The graph}

{phang}
{opt dgra(1|2|3|4)} draws the decomposition: {cmd:1}, a histogram; {cmd:2}, squares, whose area is the share; {cmd:3}, a pie;
{cmd:4}, a ring. With a negative part, only the histogram is possible. By default, no graph.{p_end}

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
Let x_ij be the variable j of the household i. The regression gives a constant b_0, the coefficients b_j, and the residuals e_i:{p_end}

      y_i  =  b_0 + Σ_j b_j x_ij + e_i

{pstd}
The source of the variable j is y_ij = b_j x_ij. The explained income ŷ_i is y_i without the residual.{p_end}

{phang2}
{bf:The linear model.} The part of the residual is I(y) − I(ŷ). The command then divides I(ŷ) between the variables, with the
Shapley approach.{p_end}

{phang2}
{bf:The categories.} Let b_g be the coefficient of the category g, with 0 for the reference, φ_g its share of the population, and
b̄ = Σ_g φ_g b_g. With {cmd:refcat(mean)}, a person of the category g has a source of b_g − b̄. Another reference adds the same
number to all the b_g and to b̄: the source does not change. The Shapley approach then works at two levels (Owen 1977): the
variables, then the categories of each one.{p_end}

{phang2}
{bf:The model in logarithms.} The income is a product: y_i = exp(b_0) × exp(b_1 x_i1) × ... × exp(e_i). The Shapley approach takes
all the factors, with the residual. The factor of the constant is the same for all, so its part is 0.{p_end}

{phang2}
{bf:The formulas.} For the Gini index, let ỹ be the explained income without the constant. Wan (2004) gives to the constant
I(ŷ) − I(ỹ), and to the residual I(y) − I(ŷ); the formula of Rao divides I(ỹ) between the variables. For the square of the
coefficient of variation, the part of the variable j is cov(y, y_j)/μ² (Shorrocks 1982).{p_end}

{marker remarks}{...}
{title:Remarks}

{pstd}
The sampling design comes from {help svyset}: the weight, the strata and the primary sampling units. Without {cmd:svyset},
each observation has the same weight and the sample is a simple random sample.{p_end}

{pstd}
The result depends on the model. A share far above 100% says that the model is not a good one for the data. The regression can
explain a small part of the variance and a large part of the Gini index: the two numbers do not measure the same thing.{p_end}

{pstd}
The former options {opt indcat()} and {opt indcon()}, with the variables in two lists, still work.{p_end}

{pstd}
An observation with a missing value in the income or in an explanatory variable is left out, with a message that gives the number of observations
left out.{p_end}


{marker results}{...}
{title:Stored results}

{pstd}
{cmd:rbdineq} stores in {cmd:e()} the estimates of its tables, in their order: {cmd:e(b)} and {cmd:e(se)}, the estimates and their standard errors, and {cmd:e(table)}, with the rows b, se, t, pvalue,
ll, ul, df and crit, as the {cmd:r(table)} of Stata. The names come from the tables: the row, after the column as an equation when a table has several columns of estimates. After Example 1, the first
one is {cmd:Absolute_Contribution:zone_south_east}: {cmd:display _b[Absolute_Contribution:zone_south_east]} gives the estimate, {cmd:display _se[Absolute_Contribution:zone_south_east]} its standard
error. Also {cmd:e(df_r)}, {cmd:e(level)}, {cmd:e(conf)}, {cmd:e(cmd)}, {cmd:e(cmdline)} and {cmd:e(title)}. The estimates of the user (a regression, for example) are put aside while {cmd:rbdineq}
runs: they come back when it leaves no table of estimates.{p_end}

{pstd}
The index also stays in {cmd:e(total)}, and the contributions of the variables in the matrix {cmd:e(factors)}. With
{cmd:refcat(mean)}, the matrix {cmd:e(categories)} has the ones of the categories.{p_end}

{marker examples}{...}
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


{marker references}{...}
{title:References}

{phang}
Owen, G. (1977). "Values of Games with a Priori Unions". In R. Henn and O. Moeschlin (eds.), {it:Mathematical Economics and Game Theory}, Springer, 76-88.{p_end}

{phang}
Shorrocks, A. F. (1982). "Inequality Decomposition by Factor Components". {it:Econometrica}, 50, 193-211.{p_end}

{phang}
Wan, G. (2004). "Accounting for Income Inequality in Rural China: A Regression-Based Approach". {it:Journal of Comparative Economics}, 32, 348-363.{p_end}


{marker authors}{...}
{title:Authors}

{pstd}
Abdelkrim Araar and Jean-Yves Duclos{p_end}

{pstd}
For a problem or a question, write to {browse "mailto:aabd@ecn.ulaval.ca":Abdelkrim Araar}.{p_end}
