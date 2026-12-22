{smcl}
{* 22dec2026}{...}
{hline}
{hi:DASP 3.10: Distributive Analysis Stata Package}{right:{bf:PEP}}
help for {hi:povul}{right:Dialog box: {bf:{dialog povul}}}
{hline}

{title:Title}

{p2colset 5 14 16 2}{...}
{p2col:{bf:povul} {hline 2}}Vulnerability to poverty, from one survey{p_end}
{p2colreset}{...}


{marker syntax}{...}
{title:Syntax}

{p 8 14 2}
{cmd:povul} {it:welfare} {it:characteristics}{cmd:,} {opt pl:ine(#)} [{it:options}]

{p 4 4 2}
{it:welfare} is the living standard, for example the expenditure per person; {it:characteristics} are the variables that
explain it: size, education, land, region...{p_end}

{synoptset 24 tabbed}{...}
{synopthdr}
{synoptline}
{syntab:The variables}
{synopt:{opth hs:ize(varname)}}size of the household, to count persons{p_end}
{synopt:{opth hg:roup(varname)}}a variable of groups: Table 3{p_end}

{syntab:The model}
{p2coldent:* {opt pl:ine(#)}}the poverty line{p_end}
{synopt:{opt two:stage}}the two regressions only, without the weighted steps{p_end}
{synopt:{opt vm:odel(name)}}the model of the shock: {cmd:linear}, the default, {cmd:kernel} or {cmd:empirical}{p_end}
{synopt:{opt bw:idth(#)}}the bandwidth of the kernel; default: Silverman's rule{p_end}
{synopt:{opt vl:ine(#)}}the limit of vulnerability; default: the poverty rate{p_end}

{syntab:The results}
{synopt:{opt com:pare}}Table 5: the linear and the kernel models{p_end}
{synopt:{opt fgt}}the depth and the severity of the vulnerability{p_end}
{synopt:{opth test(varname)}}Table 4: the living standard of a later period{p_end}
{synopt:{opt vgen(newvar)}}a variable with the vulnerability of each household{p_end}
{synopt:{opt dreg:res}}the regressions of the estimation{p_end}
{synopt:{opt dec(#)}}the number of decimals; default 4{p_end}
{synoptline}
{p 4 6 2}* This option is required.{p_end}
{p 4 6 2}The sampling weight comes from {help svyset}.{p_end}


{marker description}{...}
{title:Description}

{pstd}
A household is vulnerable when it risks being poor in the next period. {cmd:povul} estimates this risk from one survey, with the
method of Chaudhuri, Jalan and Suryahadi (2002): households that look alike (the same characteristics) give the expected
welfare and its risk. The vulnerability V of a household is then the probability that its welfare falls below the poverty
line.{p_end}

{pstd}
Section 6.3 of the {browse "https://aabbdd12.github.io/SDASP3N/manual/DASP_MANUAL_V310.pdf#page=107":DASP 3.10 manual} gives
the method and the examples. {help povsp} counts the periods spent in poverty in a panel; {help dtcpov} splits poverty into its
chronic and transient parts.{p_end}


{marker options}{...}
{title:Options}

{dlgtab:The variables}

{phang}
{opth hsize(varname)} is the size of the household, to count persons. It may also be a characteristic.{p_end}

{phang}
{opth hgroup(varname)} is a numeric variable of groups. Table 3 gives, for each group, the mean vulnerability, the poverty
rate, the share vulnerable and the share with V >= 0.5. The model and the limit are those of the whole sample.{p_end}

{dlgtab:The model}

{phang}
{opt pline(#)} is the poverty line. It is required.{p_end}

{phang}
{opt twostage} estimates the two regressions only, without the weighted steps (see {help povul##method:the method}).{p_end}

{phang}
{opt vmodel(name)} is the model of the shock: {cmd:linear}, the default, a variance that is a regression on the characteristics,
as the authors; {cmd:kernel}, a variance that is the mean of the squared errors among the households with a close expected
welfare; or {cmd:empirical}, the errors themselves of these households, without the normal curve.{p_end}

{phang}
{opt bwidth(#)}: with {cmd:vmodel(kernel)}, the bandwidth of the kernel, on the scale of ln(welfare). By default, Silverman's
rule on the expected welfare of step 1. A smaller bandwidth follows the data more closely, with more noise.{p_end}

{phang}
{opt vline(#)} is the limit above which a person is called vulnerable. By default, the poverty rate of the survey: more risk
than the average person. A limit of 0.5 is also common: V >= 0.5 then means only that the expected welfare is below the line,
and the risk plays no role. Table 1 gives both.{p_end}

{dlgtab:The results}

{phang}
{opt compare} estimates both models of the variance, linear and kernel, on the same sample. Table 5 gives, for the statistics of
Tables 1 and 2, the two estimates, their difference (kernel - linear), its standard error, t and P>|t|. The standard error takes
the covariance of the two estimates into account. A difference that is not significant does not prove that both models are
right: it says that, for this statistic, the choice of the model does not change the answer. A significant difference says that
at least one of the two models is wrong.{p_end}

{phang}
{opt fgt} shows, at the end of the results, the depth and the severity of the vulnerability: the FGT indices of the chance of
not being poor, 1 - V, with the line 1 - limit. FGT(a) is the mean of ((V - limit)/(1 - limit))^a over the persons with V >
limit, zero for the others: FGT(0) is the share of the vulnerable, FGT(1) how far above the limit their chance of being poor is,
on average, and FGT(2) gives more weight to the most vulnerable. With {cmd:compare}, Table 5 also compares FGT(1) and
FGT(2).{p_end}

{phang}
{opth test(varname)} is the welfare of the same households in a later period. Table 4 groups the persons by the vulnerability
announced (below 10%, 10 to 25%, 25 to 50%, 50% and more) and gives the poverty rate observed later in each class; also the
poverty rate later for the four groups of Table 2. Table 4b gives, out of 100 persons, the poor expected (the sum of the
chances V) and the poor observed later, for the vulnerable, the others and all. No standard error is given for this test,
which needs a panel: the same households, visited again.{p_end}

{phang}
{opt vgen(newvar)} creates a variable with the vulnerability of each household.{p_end}

{phang}
{opt dregres} shows the regressions of the estimation, with the standard errors of Stata, not those of the design.{p_end}

{phang}
{opt dec(#)} is the number of decimals: 4 by default.{p_end}


{marker method}{...}
{title:The method}

{pstd}
{bf:Step 1}: ln(welfare) is explained by the characteristics x: xb is the expected log welfare. {bf:Step 2}: the squared
error of step 1 is explained by the same characteristics: xt is the variance, the size of the risk. By default, as the authors,
both regressions are estimated again with weights (feasible GLS): the squared error weighted by 1/(xt)^2, then ln(welfare)
weighted by 1/(xt). The option {cmd:twostage} stops after step 2. The vulnerability of the household i is, with Φ the
normal distribution function and z the poverty line:{p_end}

      Vᵢ = Φ( (ln z − xᵢb) / √(xᵢt) )

{pstd}
A household whose predicted variance is not positive gets no vulnerability, and their number is shown.{p_end}

{pstd}
With {cmd:vmodel(kernel)}, step 2 is not a regression: the variance of a household is the mean of the squared errors among the
households whose expected welfare xb is close (a Gaussian kernel, with the bandwidth of Silverman's rule on xb, or
{cmd:bwidth()}). The variance may then take any shape along the expected welfare, and it is always positive. By default, step 1
is estimated again, weighted by 1/variance, and the variance again with the new errors; {cmd:twostage} stops after the first
kernel variance.{p_end}

{pstd}
With {cmd:vmodel(empirical)}, the normal curve is not used either: V is the share of the errors of the neighbours (the same
kernel on the expected welfare) that would put the household below the line, with Kᵢⱼ the kernel weight of the neighbour j,
wⱼ its sampling weight and eⱼ its error:{p_end}

             Σⱼ Kᵢⱼ wⱼ I(xᵢb + eⱼ < ln z)
      Vᵢ = ──────────────────────────────
                    Σⱼ Kᵢⱼ wⱼ

{pstd}
By default, step 1 is estimated again, weighted by 1/(kernel variance). With this model, V >= 0.5 means more
likely poor than not: it is not exactly an expected welfare below the line, because the median of the errors of the neighbours
need not be zero.{p_end}

{pstd}
The regressions count persons: the sampling weight of the survey design times the size.{p_end}


{marker remarks}{...}
{title:Remarks}

{pstd}
The sampling design comes from {help svyset}: the weight, the strata and the primary sampling units. Without {cmd:svyset},
each observation has the same weight and the sample is a simple random sample.{p_end}

{pstd}
The standard errors are analytic: every statistic is linearized, the estimation of the model included (the influence functions
of the regressions are stacked), and the variance is computed with the survey design. The shares above a limit use a kernel for
the derivative of the indicator. With {cmd:vmodel(kernel)}, the linearization follows each household into the kernel means;
with {cmd:vmodel(empirical)}, also the indicator of each error of a neighbour, smoothed by a kernel on the errors. These standard
errors were checked by Monte Carlo, with samples of 2,000 to 4,000 households (simple random sampling, unequal weights, and a
design with strata and clusters) and groups of about half the sample, on populations where the model is true. For small groups
(around 100 households), they were not checked.{p_end}

{pstd}
An observation with a missing value in a variable of the command is left out, with a message that gives the number of
observations left out.{p_end}

{pstd}
{bf:Limits of the model.} The standard errors measure how much the estimates move from one sample to another. They do not say
whether the model is right. Keep in mind:{p_end}

{phang2}
{bf:The normal curve.} V supposes that the error of ln(welfare) follows the normal curve. If it does not (thicker tails, for
example), the vulnerability is wrong, even when its standard error is right. {cmd:vmodel(empirical)} does without it.{p_end}

{phang2}
{bf:The risk.} With the linear model, a household may get a predicted variance that is not positive: it gets no vulnerability.
With {cmd:vmodel(kernel)} or {cmd:vmodel(empirical)}, the risk takes any shape, but it depends on the expected welfare only: two
households with the same expected welfare get the same risk, whatever their other characteristics.{p_end}

{phang2}
{bf:One survey sees the differences between households, not the time.} The risk is measured from households that look alike.
Shocks that hit everyone in a year (a drought, the prices) are not in one survey, and the shock of a household is supposed not
to last.{p_end}

{phang2}
{bf:Endowments, not proofs.} The coefficients say that households with more land or more education are less vulnerable. They do
not prove that giving land or education would reduce the vulnerability as much.{p_end}

{phang2}
{bf:A limit to choose.} The share of the vulnerable depends on the limit, {cmd:vline()}. Always say which one is used.{p_end}

{pstd}
The option {cmd:test()} compares what the model announces with what is observed later in a panel: it is the simplest way to see
these limits in the data. Read the vulnerability as a chance: a vulnerable person is not a poor person of tomorrow; the expected
number of poor tomorrow is the sum of the chances, the mean vulnerability.{p_end}


{marker examples}{...}
{title:Examples}

{p 4 10 2}
NOTE: All the examples can be run by clicking on the blue hyperlinks.

{p 0 4} {cmd:Example 1:} Vulnerability in Burkina Faso, 1998. {p_end}

sysuse bkf98I, clear
povul exppc size i.sex i.zone i.gse, pline(80000) hsize(size)

{txt}      (Example 1: {stata "dasp_examples ex_povul_01":Run in Command Window} || {stata "dasp_examples ex_povul_db_01":Run in Dialog Box})

{p 0 4} {cmd:Example 2:} By zone, with the two steps only. {p_end}

sysuse bkf98I, clear
povul exppc size i.sex i.zone i.gse, pline(80000) hsize(size) hgroup(zone) twostage

{txt}      (Example 2: {stata "dasp_examples ex_povul_02":Run in Command Window})

{p 0 4} {cmd:Example 3:} Rural China: the vulnerability of 1999, and the poverty observed in 2001. {p_end}

sysuse china_rur, clear
povul pccon99 hs i.strata, pline(1) hsize(hs) test(pccon01)

{txt}      (Example 3: {stata "dasp_examples ex_povul_03":Run in Command Window})

{p 0 4} {cmd:Example 4:} As example 1, with the variance of the shock by a kernel on the expected
welfare. {p_end}

sysuse bkf98I, clear
povul exppc size i.sex i.zone i.gse, pline(80000) hsize(size) vmodel(kernel)

{txt}      (Example 4: {stata "dasp_examples ex_povul_04":Run in Command Window})


{marker results}{...}
{title:Stored results}

{pstd}
{cmd:povul} stores in {cmd:r()}:{p_end}

{synoptset 20 tabbed}{...}
{p2col 5 20 24 2: Scalars}{p_end}
{synopt:{cmd:r(N)}}the number of observations{p_end}
{synopt:{cmd:r(pline)}}the poverty line{p_end}
{synopt:{cmd:r(limit)}}the limit of vulnerability{p_end}
{synopt:{cmd:r(bandwidth)}}the bandwidth of the kernel of the shares{p_end}
{synopt:{cmd:r(vbandwidth)}}with {cmd:vmodel(kernel)}, the bandwidth of the variance{p_end}
{synopt:{cmd:r(ebandwidth)}}with {cmd:vmodel(empirical)}, the bandwidth on the errors{p_end}
{synopt:{cmd:r(df_r)}}the degrees of freedom of the design{p_end}
{synopt:{cmd:r(fgls)}}1 with the weighted steps{p_end}

{p2col 5 20 24 2: Macros}{p_end}
{synopt:{cmd:r(vmodel)}}the model of the variance{p_end}

{p2col 5 20 24 2: Matrices}{p_end}
{synopt:{cmd:r(results)}}the estimates and standard errors of Tables 1 and 2, and FGT(1) and FGT(2){p_end}
{synopt:{cmd:r(groups)}}Table 3, with {cmd:hgroup()}{p_end}
{synopt:{cmd:r(test)}, {cmd:r(test_groups)}, {cmd:r(test_check)}}Tables 4 and 4b, with {cmd:test()}{p_end}
{synopt:{cmd:r(compare)}}Table 5, with {cmd:compare}{p_end}

{pstd}
{cmd:povul} stores in {cmd:e()} the estimates of its tables, in their order: {cmd:e(b)} and {cmd:e(se)}, the estimates and their standard errors, and {cmd:e(table)}, with the rows b, se, t, pvalue, ll, ul, df and crit, as the {cmd:r(table)} of Stata. The names come from the tables: the row, after the column as an equation when a table has several columns of estimates. After Example 1, the first one is {cmd:mean}: {cmd:display _b[mean]} gives the estimate, {cmd:display _se[mean]} its standard error. Also {cmd:e(df_r)}, {cmd:e(level)}, {cmd:e(conf)}, {cmd:e(cmd)}, {cmd:e(cmdline)} and {cmd:e(title)}. The estimates of the user (a regression, for example) are put aside while {cmd:povul} runs: they come back when it leaves no table of estimates.{p_end}


{marker references}{...}
{title:References}

{phang}
Chaudhuri, S., Jalan, J. and Suryahadi, A. (2002). "Assessing Household Vulnerability to Poverty from Cross-sectional Data: A
Methodology and Estimates from Indonesia". Discussion Paper 0102-52, Department of Economics, Columbia University.{p_end}


{marker authors}{...}
{title:Authors}

{pstd}
Abdelkrim Araar and Jean-Yves Duclos{p_end}

{pstd}
For a problem or a question, write to {browse "mailto:aabd@ecn.ulaval.ca":Abdelkrim Araar}.{p_end}
