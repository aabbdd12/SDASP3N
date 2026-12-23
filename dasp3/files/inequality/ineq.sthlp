{smcl}
{* 22dec2026}{...}
{hline}
{hi:DASP 3.10: Distributive Analysis Stata Package}{right:{bf:PEP}}
help for {hi:ineq}{right:Dialog box: {bf:{dialog ineq}}}
{hline}

{title:Title}

{p2colset 5 13 15 2}{...}
{p2col:{bf:ineq} {hline 2}}Inequality indices{p_end}
{p2colreset}{...}


{marker syntax}{...}
{title:Syntax}

{p 8 13 2}
{cmd:ineq} {varlist} [{cmd:,} {it:options}]

{p 4 4 2}
{it:varlist} is one or several variables of welfare, for example the expenditure per person. With {cmd:hgroup()}, give one
variable only.{p_end}

{synoptset 28 tabbed}{...}
{synopthdr}
{synoptline}
{syntab:The persons}
{synopt:{opth hs:ize(varname)}}size of the household; the index then counts persons{p_end}
{synopt:{opth hg:roup(varlist)}}one or several variables of groups{p_end}

{syntab:The index}
{synopt:{opt index(name)}}the index: {cmd:gini}, the default, {cmd:agini}, {cmd:conc}, {cmd:aconc}, {cmd:atk}, {cmd:entropy},
{cmd:covar}, {cmd:qr} or {cmd:sr}{p_end}
{synopt:{opth rank(varname)}}with {cmd:index(conc)} and {cmd:index(aconc)}, the variable that ranks the households{p_end}
{synopt:{opt ethic(balanced)}}with {cmd:rank()}, the same rank for the households with the same value{p_end}
{synopt:{opt epsi:lon(#)}}with {cmd:index(atk)}, the aversion to inequality; default 0.5{p_end}
{synopt:{opt theta(#)}}with {cmd:index(entropy)}, the parameter; default 1{p_end}
{synopt:{opt p1(#)} {opt p2(#)}}with {cmd:index(qr)}, the two ranks; default 0.1 and 0.9{p_end}
{synopt:{opt p1(#)} ... {opt p4(#)}}with {cmd:index(sr)}, the two parts; default 0.1, 0.2, 0.8 and 0.9{p_end}

{syntab:The confidence interval}
{synopt:{opt level(#)}}the confidence level, in %; default 95{p_end}
{synopt:{opt conf(ts|lb|ub)}}two-sided, the default, lower bound only, upper bound only{p_end}

{syntab:The graph}
{synopt:{opt dgra(1|2|3)}}draw the estimates: points with their intervals, horizontal or vertical bars{p_end}
{synopt:{opt inte:rval}}with the bars, the confidence intervals too{p_end}
{synopt:{opt sres(filename)}}keep the estimates in a Stata file, for {help indgraph}{p_end}
{synopt:{opt sgra(filename)}}save the graph{p_end}
{synopt:{opt egra(filename)}}export the graph as an image{p_end}
{synopt:{opt gcol(soft|vivid|gray #)}}the colours, and their intensity from 1 to 100; default {cmd:soft}{p_end}
{synopt:{opt keep:order}}the groups in the order of their codes; default: the largest first{p_end}
{synopt:{opt noval:ues}}without the numbers at the right of the intervals{p_end}

{syntab:The results}
{synopt:{opt dec(#)}}the number of decimals; {cmd:dec1(#)} for the estimates, {cmd:dec2(#)} for the errors; default 4{p_end}
{synopt:{opt xfil(filename)}}save the table in an Excel file{p_end}
{synopt:{opt xshe(name)}}the sheet of the Excel file; default {it:Table 01}{p_end}
{synopt:{opt modrep(replace|modify)}}write a new Excel file, the default, or add a sheet to the file{p_end}
{synopt:{opt inisave(filename)}}save the dialog box; its button {it:Load} reads it again{p_end}
{synoptline}
{p 4 6 2}The sampling weight comes from {help svyset}.{p_end}


{marker description}{...}
{title:Description}

{pstd}
{cmd:ineq} gives nine indices of inequality, with their standard errors: the Gini index, the concentration index, the indices
of Atkinson and of entropy, the coefficient of variation, and two ratios between the rich and the poor. When everybody has the
same income, an index is 0, and a ratio is 1.{p_end}

{p2colset 8 22 24 2}{...}
{p2col:{cmd:gini}}the Gini index{p_end}
{p2col:{cmd:agini}}the absolute Gini index: the mean times the Gini index, in the unit of the income{p_end}
{p2col:{cmd:conc}}the concentration index: the Gini index of a variable, with the households ranked by another one{p_end}
{p2col:{cmd:aconc}}the absolute concentration index{p_end}
{p2col:{cmd:atk}}the index of Atkinson{p_end}
{p2col:{cmd:entropy}}the generalised entropy; with {cmd:theta(1)}, the index of Theil{p_end}
{p2col:{cmd:covar}}the coefficient of variation{p_end}
{p2col:{cmd:qr}}the quantile ratio: the income at rank p1 divided by the income at rank p2{p_end}
{p2col:{cmd:sr}}the share ratio: the part of the income from p1 to p2 divided by the part from p3 to p4{p_end}
{p2colreset}{...}

{pstd}
A relative index does not depend on the unit: francs, dollars or the prices of another year give the same result. An absolute
index does: use constant prices to compare two years. The Gini index is stable; the coefficient of variation and the entropy with
a large theta can depend on a few very rich households. The index of a group compares its members with each other, not the
groups.{p_end}

{pstd}
Section 7.1 of the {browse "https://aabbdd12.github.io/SDASP3N/manual/DASP_MANUAL_V310.pdf#page=114":DASP 3.10 manual} gives
the method and the examples. {help dineq} compares the index of two distributions.{p_end}


{marker options}{...}
{title:Options}

{dlgtab:The persons}

{phang}
{opth hsize(varname)} is the size of the household. For example, if the welfare is the expenditure per person, each household
then counts as many times as it has members.{p_end}

{phang}
{opth hgroup(varlist)} gives one or several variables of groups, for example {cmd:hgroup(gse sex zone)}: one row for each group
of each variable, then the population. Give one welfare variable only.{p_end}

{dlgtab:The index}

{phang}
{opt index(name)} is the index: see the list above. By default, {cmd:gini}.{p_end}

{phang}
{opth rank(varname)} is the variable that ranks the households. It is required with {cmd:index(conc)} and {cmd:index(aconc)}.
With {cmd:index(gini)} or {cmd:index(agini)}, concentration indices are estimated instead of Gini indices if it is given. For a
transfer or a tax, use the concentration index, with the income before it in {cmd:rank()}.{p_end}

{phang}
{opt ethic(balanced)}: the households with the same value of the variable that ranks them receive the same rank: the share of
the population with a lower value, plus half of the share of the population with this value. They share their ethical weights,
and the result does not depend on the order of the data. By default, they keep the order of the data.{p_end}

{phang}
{opt epsilon(#)} is the aversion to inequality of the index of Atkinson, 0 or more: 0.5 by default. The higher it is, the more
the lowest incomes count; with 0, inequality does not matter, and the index is 0. With {cmd:epsilon(1)} or more, the index is
not defined for an income of 0 or less: these observations are left out, with a warning.{p_end}

{phang}
{opt theta(#)} is the parameter of the generalised entropy: 1 by default, the index of Theil; {cmd:theta(0)} is the mean
logarithmic deviation. With a small theta, the index looks at the poorest; with a large theta, at the richest. With
{cmd:theta(0)} or less, the index is not defined for an income of 0 or less: these observations are left out, with a warning.{p_end}

{phang}
{opt p1(#)}, {opt p2(#)}, {opt p3(#)} and {opt p4(#)} are the percentiles of the ratios. The meaning of {cmd:p2()} and its
default are not the same in the two indices:{p_end}

      {bf:Option}    {bf:With index(qr)}         {bf:With index(sr)}
      {cmd:p1()}      the lower rank, 0.1     the start of the lower part, 0.1
      {cmd:p2()}      the upper rank, 0.9     the end of the lower part, 0.2
      {cmd:p3()}      not used                the start of the upper part, 0.8
      {cmd:p4()}      not used                the end of the upper part, 0.9

{pmore}
When {cmd:p2()} is not typed, it is therefore 0.9 with {cmd:index(qr)}, and 0.2 with {cmd:index(sr)}; a value that is typed is
always used. For a ratio, always write {cmd:p1()}, {cmd:p2()}... With {cmd:index(sr)}, each pair goes up: write
{cmd:p1(0.9) p2(1)}, not {cmd:p1(1) p2(0.9)}. A percentile often falls inside a household: only the part of this household that is below the
percentile is counted.{p_end}

{dlgtab:The confidence interval}

{phang}
{opt level(#)} is the confidence level, in %: 95 by default.{p_end}

{phang}
{opt conf(ts|lb|ub)} is the type of the confidence interval: {cmd:ts}, two-sided, the default; {cmd:lb}, a lower bound;
{cmd:ub}, an upper bound.{p_end}

{dlgtab:The graph}

{phang}
{opt dgra(1|2|3)} draws the estimates: {cmd:1}, a point and a line, the estimate and its confidence interval; {cmd:2},
horizontal bars; {cmd:3}, vertical bars. With groups, the population is apart. By default, no graph.{p_end}

{phang}
{opt interval}: with {cmd:dgra(2)} or {cmd:dgra(3)}, the confidence intervals are drawn on the bars too.{p_end}

{phang}
{opt sres(filename)} keeps the estimates in a Stata file. The command {help indgraph} compares several of these files in one
graph, for example two years.{p_end}

{phang}
{opt sgra(filename)} saves the graph in the Stata format (*.gph).{p_end}

{phang}
{opt egra(filename)} exports the graph (*.png, *.pdf, *.eps...).{p_end}

{phang}
{opt gcol(soft|vivid|gray #)} gives the colours: {cmd:soft}, the default; {cmd:vivid}; or {cmd:gray}, for printing. A number
from 1 to 100 is their intensity, 100 the full colour: {cmd:gcol(soft 60)}, or {cmd:gcol(60)} for the vivid colours.{p_end}

{phang}
{opt keeporder} draws the groups in the order of their codes. By default, the largest estimate comes first.{p_end}

{phang}
{opt novalues} draws the graph without the numbers at the right of the intervals.{p_end}

{phang}
With a graph, the options of {help twoway_options} are accepted, for example {cmd:title()} or {cmd:ytitle()}.{p_end}

{dlgtab:The results}

{phang}
{opt dec(#)} is the number of decimals: 4 by default. {opt dec1(#)} sets it for the estimates, {opt dec2(#)} for the standard
errors.{p_end}

{phang}
{opt xfil(filename)} saves the table in an Excel file, in the sheet {opt xshe(name)}: {it:Table 01} by default.{p_end}

{phang}
{opt modrep(replace|modify)}: {cmd:replace}, the default, writes a new Excel file; {cmd:modify} adds a sheet to the file.{p_end}

{phang}
{opt inisave(filename)} saves the information of the dialog box in this file. In another session, open the dialog box and use its
button {it:Load} to find the information again.{p_end}


{marker formulas}{...}
{title:Formulas of the indices}

{pstd}
The households are in order, from the poorest to the richest. The income of the household i is yᵢ, its weight wᵢ is the sampling
weight multiplied by the size of the household, and μ is the mean income. Each index compares the mean μ with another number.{p_end}

{pstd}
{bf:Gini.} Let Vᵢ be the weight of the household i and of all the richer ones. Then:{p_end}

               ξ                  Vᵢ² − Vᵢ₊₁²
      I = 1 − ───,       ξ = Σᵢ ───────────── yᵢ
               μ                      V₁²

{pstd}
The number ξ is a mean that gives more weight to the poorest. It is smaller than μ when the incomes are unequal. The absolute
index is the gap itself, μ − ξ = μ I. The concentration index is the same formula, with the households in the order of
{cmd:rank()}.{p_end}

{pstd}
{bf:Atkinson.} The index uses the equally distributed equivalent income ξ(ε): if everyone had it, the well-being of the
society would be the same as now.{p_end}

                   ξ(ε)                  Σᵢ wᵢ yᵢ^(1−ε)   1/(1−ε)                  Σᵢ wᵢ ln yᵢ
      A(ε) = 1 − ──────,       ξ(ε) = [ ────────────── ]             ξ(1) = exp( ─────────── )
                    μ                       Σᵢ wᵢ                                     Σᵢ wᵢ

{pstd}
{bf:Generalised entropy.} This family can be divided exactly between the groups of the population:{p_end}

                  1        Σᵢ wᵢ (yᵢ/μ)^θ
      E(θ) = ────────── [ ────────────── − 1 ]
             θ (θ − 1)        Σᵢ wᵢ

             Σᵢ wᵢ ln(μ/yᵢ)                  Σᵢ wᵢ (yᵢ/μ) ln(yᵢ/μ)
      E(0) = ──────────────          E(1) = ─────────────────────
                 Σᵢ wᵢ                              Σᵢ wᵢ

{pstd}
E(1) is the index of Theil, E(0) the mean logarithmic deviation. The coefficient of variation is the standard deviation
divided by the mean, and E(2) is half of its square.{p_end}

{pstd}
{bf:Ratios.} Let Q(p) be the income at rank p, and GL(p) the incomes of the persons below this rank, added up and divided by the
whole population:{p_end}

           Q(p₁)               GL(p₂) − GL(p₁)
      QR = ─────          SR = ───────────────
           Q(p₂)               GL(p₄) − GL(p₃)


{marker remarks}{...}
{title:Remarks}

{pstd}
The sampling design comes from {help svyset}: the weight, the strata and the primary sampling units. Without {cmd:svyset},
each observation has the same weight and the sample is a simple random sample. To look at a part of the population, use
{cmd:hgroup()}: it keeps the whole design; {cmd:if} is not allowed.{p_end}

{pstd}
An observation with a missing value in a variable of the command is left out, with a message that gives the number of
observations left out.{p_end}


{marker examples}{...}
{title:Examples}

{p 4 4 2}Each example runs by a click on the blue links under it: in the Command window, or in the dialog box filled with the same options.{p_end}

{p 0 4}   {cmd:Example 1:}  Estimating the Gini indices across the socio-professional groups. {p_end}

sysuse bkf98I, clear
ineq exppc, hsize(size) hgroup(gse sex) index(gini) inisave(myexample)

{txt}      (Example 1: {stata "dasp_examples ex_ineq_01":Run in Command Window} || {stata "dasp_examples ex_ineq_db_01":Run in Dialog Box})



{p 0 4}  {cmd:Example 2:}  Estimating the Atkinson indices across the socio-professional groups. {p_end}

sysuse bkf98I, clear
ineq exppc, hsize(size) hgroup(gse) index(atk) inisave(myexample)

{txt}      (Example 2: {stata "dasp_examples ex_ineq_02":Run in Command Window} || {stata "dasp_examples ex_ineq_db_02":Run in Dialog Box})


{p 0 4}  {cmd:With a graph:}  The results of the groups, in a graph. {p_end}

sysuse bkf94I, clear
ineq exppc, hsize(size) hgroup(gse) index(gini) dgra(1)


{marker results}{...}
{title:Stored results}

{pstd}
{cmd:ineq} stores in {cmd:e()} the estimates of its table, in the same order: the groups of each variable of groups, then the population, or the variables. Their names are the labels of the groups made names ({cmd:Rural}, {cmd:Urban}...), {cmd:Population} and the names of the variables; with several variables of groups, each one is an equation, as in {cmd:zone:Rural}.{p_end}

{synoptset 20 tabbed}{...}
{p2col 5 20 24 2: Scalars}{p_end}
{synopt:{cmd:e(N)}}the number of observations{p_end}
{synopt:{cmd:e(df_r)}}the degrees of freedom: the primary sampling units minus the strata{p_end}
{synopt:{cmd:e(level)}}the confidence level{p_end}

{p2col 5 20 24 2: Macros}{p_end}
{synopt:{cmd:e(cmd)}}{cmd:ineq}{p_end}
{synopt:{cmd:e(cmdline)}}the command as typed{p_end}
{synopt:{cmd:e(title)}}the estimate, for example {cmd:Gini index}{p_end}
{synopt:{cmd:e(index)}}the option {cmd:index()}{p_end}
{synopt:{cmd:e(conf)}}the type of interval: {cmd:ts}, {cmd:lb} or {cmd:ub}{p_end}

{p2col 5 20 24 2: Matrices}{p_end}
{synopt:{cmd:e(b)}}the estimates, one column for each{p_end}
{synopt:{cmd:e(se)}}their standard errors{p_end}
{synopt:{cmd:e(table)}}one column for each estimate; the rows {cmd:b}, {cmd:se}, {cmd:t}, {cmd:pvalue}, {cmd:ll}, {cmd:ul}, {cmd:df} and {cmd:crit}, as {cmd:r(table)} after an estimation command of Stata; {cmd:ll} and {cmd:ul} are the bounds of the table{p_end}
{synopt:{cmd:e(est)}, {cmd:e(std)}}the estimates and their standard errors in one column{p_end}

{pstd}
After {cmd:ineq exppc, hsize(size) hgroup(zone)}, {cmd:display _b[Urban] - _b[Rural]} gives the difference between the indices of the two areas, and {cmd:matrix list e(table)} the table with its bounds. The standard error of a difference between two groups needs their covariance: {help dineq} gives it.{p_end}

{marker references}{...}
{title:References}

{phang}
Atkinson, A. B. (1970). "On the Measurement of Inequality". {it:Journal of Economic Theory}, 2(3), 244-263.{p_end}

{phang}
Duclos, J.-Y. and Araar, A. (2006). {it:Poverty and Equity: Measurement, Policy and Estimation with DAD}. New York:
Springer.{p_end}

{phang}
O'Donnell, O., O'Neill, S., Van Ourti, T. and Walsh, B. (2016). "conindex: Estimation of Concentration Indices".
{it:Stata Journal}, 16(1), 112-138.{p_end}

{phang}
Palma, J. G. (2011). "Homogeneous Middles vs. Heterogeneous Tails, and the End of the 'Inverted-U': It's All About the Share of
the Rich". {it:Development and Change}, 42(1), 87-153.{p_end}

{phang}
Shorrocks, A. F. (1980). "The Class of Additively Decomposable Inequality Measures". {it:Econometrica}, 48(3), 613-625.{p_end}

{phang}
Theil, H. (1967). {it:Economics and Information Theory}. Amsterdam: North-Holland.{p_end}


{marker authors}{...}
{title:Authors}

{pstd}
Abdelkrim Araar and Jean-Yves Duclos{p_end}

{pstd}
For a problem or a question, write to {browse "mailto:aabd@ecn.ulaval.ca":Abdelkrim Araar}.{p_end}
