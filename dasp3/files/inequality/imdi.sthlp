{smcl}
{* 22dec2026}{...}
{hline}
{hi:DASP 3.10: Distributive Analysis Stata Package}{right:{bf:PEP}}
help for {hi:imdi}{right:Dialog box: {bf:{dialog imdi}}}
{hline}

{title:Title}

{p2colset 5 13 15 2}{...}
{p2col:{bf:imdi} {hline 2}}The hybrid index of multidimensional inequality{p_end}
{p2colreset}{...}


{marker syntax}{...}
{title:Syntax}

{p 8 13 2}
{cmd:imdi} {varlist} [{cmd:,} {it:options}]

{p 4 4 2}
{it:varlist} is a list of variables, one for each dimension of welfare: 12 at most.{p_end}

{synoptset 24 tabbed}{...}
{synopthdr}
{synoptline}
{syntab:The persons}
{synopt:{opth hs:ize(varname)}}size of the household; the index then counts persons{p_end}
{synopt:{opth hg:roup(varname)}}one variable of groups{p_end}

{syntab:The index}
{synopt:{opt lambda(#)}}the parameter of all the dimensions, between 0 and 1; default 0.5{p_end}
{synopt:{opt lam1(#)}, {opt lam2(#)}...}the parameter of the dimension 1, 2...; default {cmd:lambda()}{p_end}
{synopt:{opt ishare(no|yes)}}the same weight for each dimension, the default, or its share in the total{p_end}
{synopt:{opt type(rel|abs)}}the relative index, the default, or the absolute one{p_end}
{synopt:{opt ethic(balanced)}}the same rank for the persons with the same total{p_end}

{syntab:The results}
{synopt:{opt level(#)}}the confidence level, in %; default 95{p_end}
{synopt:{opt conf(ts|lb|ub)}}two-sided, the default, lower bound only, upper bound only{p_end}
{synopt:{opt dec(#)}}the number of decimals; default 6{p_end}
{synoptline}
{p 4 6 2}The sampling weight comes from {help svyset}.{p_end}


{marker description}{...}
{title:Description}

{pstd}
Two families have the same income. One has a good house and a school nearby; the other one has neither. An index of income does
not see this difference. {cmd:imdi} estimates the hybrid index of Araar (2009), which puts several dimensions of the living
conditions together. Can a good house replace a school?{p_end}

{phang2}
{bf:Yes: the dimensions are substitutes.} Add them for each person, then look at the inequality of the totals. A low level in one
dimension is compensated by a high level in another one.{p_end}

{phang2}
{bf:No: each dimension counts for itself.} Measure the inequality of each dimension, then take the mean.{p_end}

{pstd}
The {it:hybrid} index is between the two. A number, lambda, goes from the first answer, 0, to the second one, 1. The second
table shows the contribution of each dimension, in % of the index.{p_end}

{pstd}
Section 7.3 of the {browse "https://aabbdd12.github.io/SDASP3N/manual/DASP_MANUAL_V310.pdf#page=127":DASP 3.10 manual} gives
the method and the examples.{p_end}


{marker options}{...}
{title:Options}

{dlgtab:The persons}

{phang}
{opth hsize(varname)} is the size of the household. The index then counts persons, not households.{p_end}

{phang}
{opth hgroup(varname)} is a numeric variable of groups, for example 1 for the rural households and 2 for the urban ones. The
index is estimated for each group, then for the population.{p_end}

{dlgtab:The index}

{phang}
{opt lambda(#)} is the parameter lambda of all the dimensions, between 0 and 1: 0.5 by default.{p_end}

{phang}
{opt lam1(#)}, {opt lam2(#)}... {opt lam12(#)} are the parameters of the dimensions 1, 2... A dimension that nothing can replace
receives 1, and the others less. For example, {cmd:lam1(0) lam2(1) lam3(1)}: housing can be compensated, education and health
cannot. The dimensions without their own parameter take the one of {cmd:lambda()}.{p_end}

{phang}
{opt ishare(no|yes)} gives the weights of the dimensions. By default, {cmd:ishare(no)}: each dimension has the same weight,
1/K, where K is the number of dimensions. With {cmd:ishare(yes)}, the weight of a dimension is its share in the total; with
{cmd:hgroup()}, its share in the total of the group. Then, with {cmd:lambda(0)}, the index is exactly the Gini index of the
total.{p_end}

{phang}
{opt type(rel|abs)}: {cmd:rel}, the default, the relative index; {cmd:abs}, the absolute one: the absolute Gini and
concentration indices take the place of the relative ones.{p_end}

{phang}
{opt ethic(balanced)}: the persons with the same total of the dimensions, which ranks them, receive the same rank: the share
of the population with a lower total, plus half of the share of the population with this total. They share their ethical
weights, and the result does not depend on the order of the data. By default, they keep the order of the data.{p_end}

{dlgtab:The results}

{phang}
{opt level(#)} is the confidence level, in %: 95 by default.{p_end}

{phang}
{opt conf(ts|lb|ub)} is the type of the confidence interval: {cmd:ts}, two-sided, the default; {cmd:lb}, a lower bound;
{cmd:ub}, an upper bound.{p_end}

{phang}
{opt dec(#)} is the number of decimals: 6 by default.{p_end}


{marker formula}{...}
{title:How it is calculated}

{pstd}
There are K dimensions. For the dimension j, let Iⱼ be its Gini index, Cⱼ its concentration index, with the persons ranked by
the total of the dimensions, aⱼ its weight and λⱼ its parameter. The index is:{p_end}

      I_M = Σⱼ aⱼ [ λⱼ Iⱼ + (1 − λⱼ) Cⱼ ]

{pstd}
With λⱼ = 1, only the inequality of each dimension counts. With λⱼ = 0, a low level in one dimension can be compensated by a high
level in another one. By default, aⱼ = 1/K; with {cmd:ishare(yes)}, aⱼ = μⱼ / Σⱼ μⱼ, where μⱼ is the mean of the dimension.{p_end}


{marker remarks}{...}
{title:Remarks}

{pstd}
The sampling design comes from {help svyset}: the weight, the strata and the primary sampling units. Without {cmd:svyset},
each observation has the same weight and the sample is a simple random sample. The standard errors take the design into
account.{p_end}

{pstd}
The total of the dimensions has a meaning only if their units can be compared: divide each variable by its mean, for example.
The variables are taken as they are: if they are scores that were themselves estimated (by a multiple correspondence analysis,
for example), the error of this first step is not in the standard errors.{p_end}

{pstd}
An observation with a missing value in a dimension, in {cmd:hsize()} or in {cmd:hgroup()} is left out, with a message that gives
the number of observations left out.{p_end}


{marker examples}{...}
{title:Examples}

{p 4 4 2}Each example runs by a click on the blue links under it: in the Command window, or in the dialog box filled with the same options.{p_end}

{p 0 4}{cmd:Example 1:}  Multidimensional inequality: housing, education and health in Cameroon.{p_end}

sysuse imdi_data, clear
imdi nsc_hab nsc_etu nsc_san, hsize(size)

{txt}      (Example 1: {stata "dasp_examples ex_imdi_01":Run in Command Window} || {stata "dasp_examples ex_imdi_db_01":Run in Dialog Box})


{p 0 4}{cmd:Example 2:}  The same by area, with a weight of 0.5 for each dimension.{p_end}

sysuse imdi_data, clear
imdi nsc_hab nsc_etu nsc_san, hsize(size) hgroup(area) lam1(0.5) lam2(0.5) lam3(0.5)

{txt}      (Example 2: {stata "dasp_examples ex_imdi_02":Run in Command Window} || {stata "dasp_examples ex_imdi_db_02":Run in Dialog Box})


{p 0 4}{cmd:Example 3:}  The same, with lambda = 0.{p_end}

sysuse imdi_data, clear
imdi nsc_hab nsc_etu nsc_san, hsize(size) hgroup(area) lambda(0)

{txt}      (Example 3: {stata "dasp_examples ex_imdi_03":Run in Command Window} || {stata "dasp_examples ex_imdi_db_03":Run in Dialog Box})


{marker results}{...}
{title:Stored results}

{pstd}
{cmd:imdi} stores in {cmd:e()}:{p_end}

{synoptset 14 tabbed}{...}
{p2col 5 14 18 2: Matrices}{p_end}
{synopt:{cmd:e(est)}}the estimates, one row for each group, then the population{p_end}
{synopt:{cmd:e(std)}}their standard errors{p_end}
{synopt:{cmd:e(contrib)}}the contributions of the dimensions, in %{p_end}

{pstd}
{cmd:imdi} stores in {cmd:e()} the estimates of its tables, in their order: {cmd:e(b)} and {cmd:e(se)}, the estimates and their standard errors, and {cmd:e(table)}, with the rows b, se, t, pvalue, ll, ul, df and crit, as the {cmd:r(table)} of Stata. The names come from the tables: the row, after the column as an equation when a table has several columns of estimates. After Example 1, the first one is {cmd:Population}: {cmd:display _b[Population]} gives the estimate, {cmd:display _se[Population]} its standard error. Also {cmd:e(df_r)}, {cmd:e(level)}, {cmd:e(conf)}, {cmd:e(cmd)}, {cmd:e(cmdline)} and {cmd:e(title)}. The estimates of the user (a regression, for example) are put aside while {cmd:imdi} runs: they come back when it leaves no table of estimates.{p_end}


{marker references}{...}
{title:References}

{phang}
Araar, A. (2009). {browse "http://www.cirpee.org/recherche/cahiers_du_cirpee/2009/":The Hybrid Multidimensional Index of Inequality}.
CIRPEE Working Paper 09-45.{p_end}


{marker authors}{...}
{title:Authors}

{pstd}
Abdelkrim Araar{p_end}

{pstd}
For a problem or a question, write to {browse "mailto:aabd@ecn.ulaval.ca":Abdelkrim Araar}.{p_end}
