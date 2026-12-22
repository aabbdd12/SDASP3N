{smcl}
{* 22dec2026}{...}
{hline}
{hi:DASP 3.10: Distributive Analysis Stata Package}{right:{bf:PEP}}
help for {hi:hidja}{right:Dialog box: {bf:{dialog hidja}}}
{hline}

{title:Title}

{p2colset 5 11 13 2}{...}
{p2col:{bf:hidja} {hline 2}}Vertical equity, horizontal inequity and reranking (Duclos, Jalbert and Araar 2003){p_end}
{p2colreset}{...}


{marker syntax}{...}
{title:Syntax}

{p 8 11 2}
{cmd:hidja} {it:gross} {it:net} {ifin} [{cmd:,} {it:options}]

{p 4 4 2}
{it:gross} is the income before the taxes and the transfers, {it:net} the income after them, per person.{p_end}

{synoptset 26 tabbed}{...}
{synopthdr}
{synoptline}
{syntab:The households}
{synopt:{opth hs:ize(varname)}}size of the household; the results then count persons{p_end}
{synopt:{opth hg:roup(varname)}}the decomposition inside each group, in a second table{p_end}

{syntab:The index}
{synopt:{opt rho(#)}}the aversion to the inequality of the ranks, 1 or more; default 2{p_end}
{synopt:{opt eps:ilon(#)}}the aversion to the inequality of the incomes, 0 or more; default 0.5{p_end}
{synopt:{opt relax(#)}}the share of the differences between equals that is accepted; default 0{p_end}

{syntab:The expected net income}
{synopt:{opt deg:ree(0|1|2|3)}}the degree of the local polynomial; default 3{p_end}
{synopt:{opt band:width(#)}}the bandwidth, as a share of the mean of the gross income{p_end}

{syntab:The results}
{synopt:{opt se(boot|none)}}the standard errors by the bootstrap, or the estimates only; default {cmd:boot}{p_end}
{synopt:{opt nrep(#)}}the number of replications; default 200{p_end}
{synopt:{opt seed(#)}}the seed of the random numbers{p_end}
{synopt:{opt level(#)}}the level of confidence; default 95{p_end}
{synopt:{opt conf(ts|lb|ub)}}a two-sided interval, or one bound; default {cmd:ts}{p_end}
{synopt:{opt dec(#)}}the number of decimals; default 6{p_end}
{synopt:{opt nodots}}without the dots that show the progress{p_end}
{synoptline}
{p 4 6 2}The sampling weight comes from {help svyset}.{p_end}


{marker description}{...}
{title:Description}

{pstd}
Two households have the same gross income. One pays 2,000 dollars of tax, the other 5,000. The system can be progressive on average,
and still treat equals differently. {cmd:hidja} separates three effects of the taxes and transfers on inequality:{p_end}

{phang2}
{bf:Vertical equity}: the gaps between rich and poor become smaller.{p_end}

{phang2}
{bf:Horizontal inequity}: households with the same gross income receive different net incomes.{p_end}

{phang2}
{bf:Reranking}: a household passes before another one that was richer.{p_end}

{pstd}
The first effect reduces inequality; the two others take back a part of it.{p_end}

{pstd}
Section 11.4 of the {browse "https://aabbdd12.github.io/SDASP3N/manual/DASP_MANUAL_V310.pdf#page=254":DASP 3.10 manual} gives the method and the examples.{p_end}

{marker options}{...}
{title:Options}

{dlgtab:The households}

{phang}
{opth hsize(varname)} is the size of the household. The results then count persons, not households.{p_end}

{phang}
{opth hgroup(varname)} gives the decomposition inside each group, in a second table.{p_end}

{dlgtab:The index}

{phang}
{opt rho(#)} is the aversion to the inequality of the ranks, 1 or more: 2 by default. {opt epsilon(#)} is the aversion to
the inequality of the incomes, 0 or more: 0.5 by default. With {cmd:rho(2)} and {cmd:epsilon(0)}, the index is the Gini index; with
{cmd:rho(1)}, it is the index of Atkinson.{p_end}

{phang}
{opt relax(#)} is the share of the differences between equals that is accepted, from 0 to less than 1: some differences can be
fair, a large family or a disabled person. 0 by default.{p_end}

{dlgtab:The expected net income}

{phang}
{opt degree(0|1|2|3)} is the degree of the local polynomial that estimates the expected net income of the households with
the same gross income: 3 by default. {opt bandwidth(#)} is its bandwidth, as a share of the mean of the gross income; by default,
the rule of Silverman.{p_end}

{dlgtab:The results}

{phang}
{opt se(boot|none)}: the standard errors come from a bootstrap of the sampling design, the default; each replication starts
the whole calculation again. With {cmd:se(none)}, the estimates only, much faster. {opt nrep(#)} is the number of replications, 200
by default, and {opt seed(#)} the seed of the random numbers: with it, the same standard errors come again.{p_end}

{phang}
{opt level(#)} is the level of confidence, 95 by default, and {opt conf(ts|lb|ub)} the interval: two-sided, the default,
or one bound only.{p_end}

{phang}
{opt dec(#)} is the number of decimals: 6 by default.{p_end}

{phang}
{opt nodots}: without the dots that show the progress of the bootstrap.{p_end}


{marker formula}{...}
{title:How it is calculated}

{pstd}
The index of Araar and Duclos (2003) puts together the index of Gini and the index of Atkinson. Let Vᵢ be the weight of the
household i and of all the richer ones. The equally distributed equivalent income is{p_end}

                   Vᵢ^ρ − Vᵢ₊₁^ρ                 1/(1−ε)                       ξ(X)
      ξ(X) = [ Σᵢ ─────────────── Xᵢ^(1−ε) ]              I(X) = 1 − ──────
                       V₁^ρ                                           μ(X)

{pstd}
The fall of inequality has three parts:{p_end}

      I(X) − I(N) = [ I(X) − I(N̄) ] − [ C(N) − I(N̄) ] − [ I(N) − C(N) ]

{pstd}
They are vertical equity, horizontal inequity and reranking. N̄ is the expected net income of the households with the same gross
income, estimated with the neighbours by a local polynomial of degree 3, as in Urban (2013). The line under the table is the test
of Urban: with {cmd:epsilon(0)}, horizontal inequity must be 0. If this number is not small, change {cmd:bandwidth()} or
{cmd:degree()}.{p_end}

{marker remarks}{...}
{title:Remarks}

{pstd}
The sampling design comes from {help svyset}: the weight, the strata and the primary sampling units. Without {cmd:svyset},
each observation has the same weight and the sample is a simple random sample.{p_end}

{pstd}
An observation with a missing value in the gross or the net income, in {cmd:hsize()} or in {cmd:hgroup()} is left out, with a message that gives the number of observations
left out.{p_end}


{marker results}{...}
{title:Stored results}

{p 4 8}Scalars: {cmd:r(dI)}, {cmd:r(V)}, {cmd:r(H)}, {cmd:r(R)}; {cmd:r(I_X)}, {cmd:r(I_N)}, {cmd:r(I_NP)}, {cmd:r(I_NE)}; {cmd:r(muF)}, {cmd:r(muNR)}, {cmd:r(muNH)}; {cmd:r(dC)}, {cmd:r(Vs)}, {cmd:r(Hs)}, {cmd:r(Rs)};
the standard errors with the prefix se_, for example {cmd:r(se_H)}; {cmd:r(band)}, {cmd:r(check)}, {cmd:r(N)}. {p_end}
{p 4 8}Matrices: {cmd:r(est)} and {cmd:r(ste)}, one row per group and the population in the last row. {p_end}

{pstd}
{cmd:hidja} stores in {cmd:e()} the estimates of its tables, in their order: {cmd:e(b)} and {cmd:e(se)}, the estimates and their standard errors, and {cmd:e(table)}, with the rows b, se, t, pvalue,
ll, ul, df and crit, as the {cmd:r(table)} of Stata. The names come from the tables: the row, after the column as an equation when a table has several columns of estimates. After Example 1, the first
one is {cmd:Inequality_Gini_Atkinson_index:I_X}: {cmd:display _b[Inequality_Gini_Atkinson_index:I_X]} gives the estimate, {cmd:display _se[Inequality_Gini_Atkinson_index:I_X]} its standard error. Also
{cmd:e(df_r)}, {cmd:e(level)}, {cmd:e(conf)}, {cmd:e(cmd)}, {cmd:e(cmdline)} and {cmd:e(title)}. The estimates of the user (a regression, for example) are put aside while {cmd:hidja} runs: they come
back when it leaves no table of estimates.{p_end}

{marker examples}{...}
{title:Examples}

{p 4 4 2}Each example runs by a click on the blue links under it: in the Command window, or in the dialog box filled with the same options.{p_end}

{p 0 4}{cmd:Example 1:}  The decomposition of the redistributive effect.{p_end}

sysuse can6, clear
hidja X N, seed(1234)

{txt}      (Example 1: {stata "dasp_examples ex_hidja_01":Run in Command Window} || {stata "dasp_examples ex_hidja_db_01":Run in Dialog Box})


{p 0 4}{cmd:Example 2:}  More weight to the lowest ranks.{p_end}

sysuse can6, clear
hidja X N, rho(3) seed(1234)

{txt}      (Example 2: {stata "dasp_examples ex_hidja_02":Run in Command Window} || {stata "dasp_examples ex_hidja_db_02":Run in Dialog Box})


{p 0 4}{cmd:Example 3:}  The estimates only, with another bandwidth.{p_end}

sysuse can6, clear
hidja X N, bandwidth(0.1) se(none)

{txt}      (Example 3: {stata "dasp_examples ex_hidja_03":Run in Command Window} || {stata "dasp_examples ex_hidja_db_03":Run in Dialog Box})


{marker references}{...}
{title:References}

{phang}
Araar, A. and J.-Y. Duclos (2003). "An Atkinson-Gini Family of Social Evaluation Functions". {it:Economics Bulletin}, 3(19), 1-16.{p_end}

{phang}
Duclos, J.-Y. and P. J. Lambert (2000). "A Normative and Statistical Approach to Measuring Classical Horizontal Inequity". {it:Canadian Journal of Economics}, 33(1), 87-113.{p_end}

{phang}
Duclos, J.-Y., V. Jalbert and A. Araar (2003). "Classical Horizontal Inequity and Reranking: an Integrating Approach". {it:Research on Economic Inequality}, 10, 65-100.{p_end}

{phang}
Urban, I. (2013). "Implementation Issues in the Duclos-Jalbert-Araar Decomposition of Redistributive Effect". {it:Public Finance Review}, 41(1), 121-143.{p_end}


{marker authors}{...}
{title:Authors}

{pstd}
Abdelkrim Araar and Jean-Yves Duclos{p_end}

{pstd}
For a problem or a question, write to {browse "mailto:aabd@ecn.ulaval.ca":Abdelkrim Araar}.{p_end}
