{smcl}
{* 22dec2026}{...}
{hline}
{hi:DASP 3.10: Distributive Analysis Stata Package}{right:{bf:PEP}}
help for {hi:imdpov}{right:Dialog box: {bf:{dialog imdpov}}}
{hline}

{title:Title}

{p2colset 5 15 17 2}{...}
{p2col:{bf:imdpov} {hline 2}}Multidimensional poverty indices{p_end}
{p2colreset}{...}


{marker syntax}{...}
{title:Syntax}

{p 8 15 2}
{cmd:imdpov} {varlist} [{cmd:,} {it:options}]

{p 4 4 2}
{it:varlist} has one variable for each dimension of the living standard, up to 10 (more with {cmd:pinfo(vars)}).{p_end}

{synoptset 24 tabbed}{...}
{synopthdr}
{synoptline}
{syntab:The persons}
{synopt:{opth hs:ize(varname)}}size of the household; the index then counts persons{p_end}
{synopt:{opth hg:roup(varname)}}one variable of groups{p_end}

{syntab:The index}
{synopt:{opt ind:ex(#)}}the index, from 1 to 8; default {cmd:index(1)}{p_end}
{synopt:{opt alpha(#)}}the parameter alpha of the indices 1, 7 and 8; default 1{p_end}
{synopt:{opt gamma(#)}}the parameter gamma of the index 7; default 1{p_end}
{synopt:{opt dcut(#)}}index 8: the sum of the weights of the deprivations from which a person is poor; default 0.5{p_end}

{syntab:Each dimension j, from 1 to 10}
{synopt:{opt pl}{it:j}{opt (#)}}the poverty line of the dimension j{p_end}
{synopt:{opt a}{it:j}{opt (#)}}indices 1 and 2: the weight of the dimension; default 1{p_end}
{synopt:{opt al}{it:j}{opt (#)}}index 3: the power of the gap; default 0{p_end}
{synopt:{opt b}{it:j}{opt (#)}}indices 4 and 7: the power, or the weight; default 1{p_end}
{synopt:{opt w}{it:j}{opt (#)}}index 8: the weight of the dimension; default 1{p_end}

{syntab:The dimensions written in the data}
{synopt:{opt pinfo(vars)}}the names of the dimensions are in a string variable{p_end}
{synopt:{opt ndims(#)}}the number of dimensions to read{p_end}
{synopt:{opth plv(varname)}}the lines; also {cmd:av()}, {cmd:alv()}, {cmd:bv()}, {cmd:wv()}{p_end}

{syntab:The results}
{synopt:{opt level(#)}}indices 1 to 7: the confidence level, in %; default {cmd:level(95)}{p_end}
{synopt:{opt conf(ts|lb|ub)}}indices 1 to 7: two-sided, the default, lower bound only, or upper bound only{p_end}
{synopt:{opt dec(#)}}the decimals; default 3{p_end}
{synopt:{opt dste(0|1)}}index 8: the standard errors under the estimates, the default, or not{p_end}
{synoptline}
{p 4 6 2}The sampling weight comes from {help svyset}.{p_end}


{marker description}{...}
{title:Description}

{pstd}
A family can spend enough and live in a house without water. A person can earn a good salary and not be able to read. Money does
not say everything about poverty. {cmd:imdpov} puts several dimensions together in one index: expenditures, education, health,
housing... Each dimension has its own variable and its own poverty line.{p_end}

{pstd}
Who is poor? The indices answer in three ways: one deprivation is enough (the union); the person must be deprived in every
dimension (the intersection); or a cut-off between the two, for example at least two deprivations out of three (Alkire and
Foster). The eight indices, with their formulas below:{p_end}

{p2colset 9 13 15 2}{...}
{p2col:1}Chakravarty, Mukherjee and Ranade (1998){p_end}
{p2col:2}Extended Watts index{p_end}
{p2col:3}Multiplicative FGT index{p_end}
{p2col:4}Tsui (2002){p_end}
{p2col:5}Intersection headcount index{p_end}
{p2col:6}Union headcount index{p_end}
{p2col:7}Bourguignon and Chakravarty (2003){p_end}
{p2col:8}Alkire and Foster (2011){p_end}
{p2colreset}{...}

{pstd}
Section 3.3 of the {browse "https://aabbdd12.github.io/SDASP3N/manual/DASP_MANUAL_V310.pdf#page=36":DASP 3.10 manual} gives the
method and the examples.{p_end}


{marker options}{...}
{title:Options}

{dlgtab:The persons}

{phang}
{opth hsize(varname)} is the size of the household: the index is then that of the persons, not of the households.{p_end}

{phang}
{opth hgroup(varname)} gives one row for each group, and a last row for the population.{p_end}

{dlgtab:The index}

{phang}
{opt index(#)} is the number of the index, from 1 to 8: see the list above. By default, 1.{p_end}

{phang}
{opt alpha(#)} is the power of the gaps of the indices 1, 7 and 8. By default, 1.{p_end}

{phang}
{opt gamma(#)} is the parameter gamma of the index 7. By default, 1.{p_end}

{phang}
{opt dcut(#)}: with the index 8, a person is poor when the sum of the weights {cmd:w}{it:j} of the dimensions where he is
deprived is at least {cmd:dcut}. With three dimensions of weight 1, {cmd:dcut(2)} means two deprivations or more. By default,
0.5.{p_end}

{dlgtab:Each dimension j, from 1 to 10}

{phang}
{opt pl}{it:j}{opt (#)} is the poverty line of the dimension j: a person is deprived in j when its value is below the
line.{p_end}

{phang}
{opt a}{it:j}{opt (#)} is the weight of the dimension j in the indices 1 and 2. By default, 1.{p_end}

{phang}
{opt al}{it:j}{opt (#)} is the power of the gap of the dimension j in the index 3. By default, 0.{p_end}

{phang}
{opt b}{it:j}{opt (#)} is the power of the dimension j in the index 4, and its weight in the index 7. By default, 1.{p_end}

{phang}
{opt w}{it:j}{opt (#)} is the weight of the dimension j in the index 8. By default, 1.{p_end}

{dlgtab:The dimensions written in the data}

{phang}
{opt pinfo(vars)}: the dimensions and their parameters are written in variables, one row for each dimension. {it:varlist} is
then one string variable: its first value is the name of the variable of the first dimension, its second value that of the
second dimension, and so on. With more than 10 dimensions, {cmd:pinfo(vars)} is needed.{p_end}

{phang}
{opt ndims(#)} is the number of dimensions to read. By default, all the rows that contain the name of a variable, from the
first one.{p_end}

{phang}
{opth plv(varname)} gives the lines, one row for each dimension, instead of {cmd:pl1()}, {cmd:pl2()}... In the same way,
{opth av(varname)}, {opth alv(varname)}, {opth bv(varname)} and {opth wv(varname)} replace {cmd:a}{it:j}{cmd:()},
{cmd:al}{it:j}{cmd:()}, {cmd:b}{it:j}{cmd:()} and {cmd:w}{it:j}{cmd:()}. A parameter whose variable is not given takes its
default value in all the dimensions.{p_end}

{dlgtab:The results}

{phang}
{opt level(#)} is the confidence level, in percent: 95 by default. With the indices 1 to 7.{p_end}

{phang}
{opt conf(ts|lb|ub)} is the kind of interval: two-sided, the default, with a lower bound only, or with an upper bound only.
With the indices 1 to 7.{p_end}

{phang}
{opt dec(#)} is the number of decimals of the results: 3 by default.{p_end}

{phang}
{opt dste(0|1)}: with the index 8, the standard errors are shown between parentheses under the estimates; {cmd:dste(0)} does
not show them.{p_end}


{marker formulas}{...}
{title:Formulas of the indices}

{pstd}
The person i has the value xᵢⱼ in the dimension j, whose poverty line is zⱼ, for j = 1, ..., K. The relative gap of the person
in this dimension is rᵢⱼ, where (u)₊ is u when u is positive, and 0 otherwise. I(.) is 1 when the condition is true, and 0
otherwise.{p_end}

            (zⱼ − xᵢⱼ)₊
      rᵢⱼ = ───────────
                zⱼ

{pstd}
Each index is the mean of what each person contributes, p(Xᵢ, z), with the weight sᵢ of the person: the sampling weight, times
the size of the household with {cmd:hsize()}.{p_end}

             Σᵢ sᵢ p(Xᵢ, z)
      P(z) = ──────────────
                 Σᵢ sᵢ

{p 6 6 2}{bf:1. Chakravarty, Mukherjee and Ranade (1998)}{p_end}

      p(Xᵢ, z) = Σⱼ aⱼ rᵢⱼᵅ

{p 6 6 2}{bf:2. Extended Watts index}{p_end}

      p(Xᵢ, z) = Σⱼ aⱼ ln( zⱼ / min(zⱼ, xᵢⱼ) )

{p 6 6 2}{bf:3. Multiplicative FGT index}{p_end}

      p(Xᵢ, z) = Πⱼ rᵢⱼ^αⱼ          (αⱼ is the option {cmd:al}{it:j}{cmd:()})

{p 6 6 2}{bf:4. Tsui (2002)}{p_end}

      p(Xᵢ, z) = Πⱼ ( zⱼ / min(zⱼ, xᵢⱼ) )^bⱼ − 1

{p 6 6 2}{bf:5. Intersection headcount index}: poor in every dimension{p_end}

      p(Xᵢ, z) = Πⱼ I(xᵢⱼ < zⱼ)

{p 6 6 2}{bf:6. Union headcount index}: poor in one dimension at least{p_end}

      p(Xᵢ, z) = 1 − Πⱼ I(xᵢⱼ ≥ zⱼ)

{p 6 6 2}{bf:7. Bourguignon and Chakravarty (2003)}{p_end}

      p(Xᵢ, z) = [ Σⱼ bⱼ rᵢⱼᵞ ]^(α/γ)

{p 6 6 2}{bf:8. Alkire and Foster (2011)}{p_end}

                  Σⱼ wⱼ rᵢⱼᵅ
      p(Xᵢ, z) = ─────────── × I(i is poor)
                    Σⱼ wⱼ

{p 6 6 2}where the person i is poor when the sum of the weights of the dimensions where i is deprived reaches the cut:{p_end}

      Σⱼ wⱼ I(xᵢⱼ < zⱼ) ≥ dcut


{marker remarks}{...}
{title:Remarks}

{pstd}
The sampling design comes from {help svyset}: the weight, the strata and the primary sampling units. Without {cmd:svyset},
each observation has the same weight and the sample is a simple random sample.{p_end}

{pstd}
An observation with a missing value in one dimension, or in {cmd:hsize()}, is left out, with a message that gives the number of
observations left out. The indices 2 and 4 divide the line by the value: an observation with a value of 0 or less is also left
out, and counted.{p_end}


{marker results}{...}
{title:Stored results}

{pstd}
{cmd:imdpov} stores in {cmd:e()} the estimates of its tables, in their order: {cmd:e(b)} and {cmd:e(se)}, the estimates and their standard errors, and {cmd:e(table)}, with the rows b, se, t, pvalue, ll, ul, df and crit, as the {cmd:r(table)} of Stata. The names come from the tables: the row, after the column as an equation when a table has several columns of estimates. After Example 1, the first one is {cmd:Pop_share:Population}: {cmd:display _b[Pop_share:Population]} gives the estimate, {cmd:display _se[Pop_share:Population]} its standard error. Also {cmd:e(df_r)}, {cmd:e(level)}, {cmd:e(conf)}, {cmd:e(cmd)}, {cmd:e(cmdline)} and {cmd:e(title)}. The estimates of the user (a regression, for example) are put aside while {cmd:imdpov} runs: they come back when it leaves no table of estimates.{p_end}


{marker examples}{...}
{title:Examples}

{p 4 4 2}Each example runs by a click on the blue links under it: in the Command window, or in the dialog box filled with the same options.{p_end}

{p 0 4}{cmd:Example 1:}  The poverty of two dimensions: the expenditure and the height of the children.{p_end}

sysuse targeting, clear
imdpov tot98eq haz, index(8) pl1(1790) pl2(8) dcut(0.5)

{txt}      (Example 1: {stata "dasp_examples ex_imdpov_01":Run in Command Window} || {stata "dasp_examples ex_imdpov_db_01":Run in Dialog Box})


{marker references}{...}
{title:References}

{phang}
Alkire, S. and Foster, J. (2011). "Counting and Multidimensional Poverty Measurement". {it:Journal of Public Economics},
95(7-8), 476-487.{p_end}

{phang}
Bourguignon, F. and Chakravarty, S. R. (2003). "The Measurement of Multidimensional Poverty".
{it:Journal of Economic Inequality}, 1(1), 25-49.{p_end}

{phang}
Chakravarty, S. R., Mukherjee, D. and Ranade, R. R. (1998). "On the Family of Subgroup and Factor Decomposable Measures of
Multidimensional Poverty". {it:Research on Economic Inequality}, 8, 175-194.{p_end}

{phang}
Tsui, K.-Y. (2002). "Multidimensional Poverty Indices". {it:Social Choice and Welfare}, 19(1), 69-93.{p_end}


{marker authors}{...}
{title:Authors}

{pstd}
Abdelkrim Araar and Jean-Yves Duclos{p_end}

{pstd}
For a problem or a question, write to {browse "mailto:aabd@ecn.ulaval.ca":Abdelkrim Araar}.{p_end}
