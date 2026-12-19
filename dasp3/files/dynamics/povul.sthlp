{smcl}
{* December 2026}{...}
{hline}
{hi:DASP 3.10 : Distributive Analysis Stata Package}{right:{bf:PEP}}
help for {hi:povul }{right:Dialog box:  {bf:{dialog povul}}}
{hline}

{title:Vulnerability to poverty, from one survey}

{title:Description}
{p 8 8}
Vulnerability is the probability of being poor in the next period. The module {cmd:povul}
estimates it from one survey, with the method of Chaudhuri, Jalan and Suryahadi (2002): households
that look alike (the same characteristics) give the expected welfare and its risk. The vulnerability
of a household is then the probability that its welfare falls below the poverty line.
{p_end}

{title:Syntax}

{p 8 10}{cmd:povul}  {it:welfare} {it:characteristics} {cmd:,} {cmd:PLine(}{it:real}{cmd:)}
[
{cmd:HSize(}{it:varname}{cmd:)}
{cmd:HGroup(}{it:varname}{cmd:)}
{cmd:TWOstage}
{cmd:VModel(}{it:linear|kernel|empirical}{cmd:)}
{cmd:BWidth(}{it:real}{cmd:)}
{cmd:COMpare}
{cmd:FGT}
{cmd:VLine(}{it:real}{cmd:)}
{cmd:TEST(}{it:varname}{cmd:)}
{cmd:VGEN(}{it:newvar}{cmd:)}
{cmd:DREGres}
{cmd:DEC(}{it:int}{cmd:)}
]

{p}where {p_end}
{p 8 8} {it:welfare} is the living standard (e.g., expenditure per capita), positive, and
{it:characteristics} the variables of the model. Factor variables are allowed: {cmd:i.region},
{cmd:c.educ#i.sex}, {cmd:c.age##c.age}. {p_end}

{title:Version} 15.0 and higher.

{title:The method}
{p 4 4} Step 1: ln(welfare) is explained by the characteristics: x{it:b} is the expected
log welfare. Step 2: the squared error of step 1 is explained by the same characteristics:
x{it:t} is the variance, the size of the risk. By default, as the authors, both regressions are
estimated again with weights (feasible GLS): the squared error weighted by 1/(x{it:t})^2, then
ln(welfare) weighted by 1/(x{it:t}). The option {cmd:twostage} stops after step 2. The
vulnerability is V = normal((ln z - x{it:b}) / sqrt(x{it:t})). A household whose predicted
variance is not positive gets no vulnerability (the number is shown). {p_end}
{p 4 4} With {cmd:vmodel(kernel)}, step 2 is not a regression: the variance of a household is the
mean of the squared errors among the households whose expected welfare x{it:b} is close (a
Gaussian kernel, with the bandwidth of Silverman's rule on x{it:b}, or {cmd:bwidth()}). The
variance may then take any shape along the expected welfare, and it is always positive. By
default, step 1 is estimated again, weighted by 1/(variance), and the variance again with the new
errors; {cmd:twostage} stops after the first kernel variance. {p_end}
{p 4 4} With {cmd:vmodel(empirical)}, the normal curve is not used either: V is the share of the
errors of the neighbours (the same kernel on the expected welfare) that would put the household
below the line, V_i = sum_j K_ij w_j 1(x_i{it:b} + e_j < ln z) / sum_j K_ij w_j. By default, step 1
is estimated again, weighted by 1/(kernel variance). With this model, V >= 0.5 means more likely
poor than not: it is not exactly an expected welfare below the line, because the median of the
errors of the neighbours need not be zero. {p_end}
{p 4 4} The regressions count persons: the sampling weight of the survey design times the size.
{p_end}

{title:Remarks}
{p 4 4} Users should set their surveys' sampling design before using this module. If the
sampling design is not set, simple-random sampling (SRS) is assumed. {p_end}
{p 4 4} The standard errors are analytic: every statistic is linearized, the estimation of the
model included (the influence functions of the regressions are stacked), and the variance is
computed with the survey design. The shares above a limit use a kernel for the derivative of
the indicator. With {cmd:vmodel(kernel)}, the linearization follows each household into the
kernel means (its own part, and the coefficients through the expected welfare and the errors);
with {cmd:vmodel(empirical)}, also the indicator of each error of a neighbour, smoothed by a kernel
on the errors (bandwidth: Silverman's rule on the errors, {cmd:r(ebandwidth)}). These standard errors were checked by Monte Carlo, with samples of 2,000 to 4,000
households (simple random sampling, unequal weights, and a design with strata and clusters) and
groups of about half the sample, on populations where the model is true. For small groups (around
100 households), they were not checked. {p_end}

{title:Limits of the model}
{p 4 4} The standard errors measure how much the estimates move from one sample to another. They
do not say whether the model is right. Keep in mind: {p_end}
{p 4 8} - {bf:The normal curve.} V supposes that the error of ln(welfare) follows the normal
curve. If it does not (thicker tails, for example), the vulnerability is wrong, even when its
standard error is right. {cmd:vmodel(empirical)} does without it. {p_end}
{p 4 8} - {bf:The risk is a variance linear in the characteristics.} A household may get a
predicted variance that is not positive: it gets no vulnerability, and the number is shown. With
{cmd:vmodel(kernel)} or {cmd:vmodel(empirical)}, the risk takes any shape, but it depends on the
expected welfare only: two households with the same expected welfare get the same risk, whatever
their other characteristics (a farmer and a civil servant, for example). {p_end}
{p 4 8} - {bf:One survey sees the differences between households, not the time.} The risk is
measured from households that look alike. Shocks that hit everyone in a year (a drought, the
prices) are not in one survey, and the shock of a household is supposed not to last: two
households that look alike have the same vulnerability, poor today or not. {p_end}
{p 4 8} - {bf:Endowments, not proofs.} The coefficients say that households with more land or
more education are less vulnerable. They do not prove that giving land or education would reduce
the vulnerability as much: these households may also differ in what the survey does not see. {p_end}
{p 4 8} - {bf:A limit to choose.} The share of the vulnerable depends on the limit, {cmd:vline()}.
Always say which one is used. {p_end}
{p 4 4} The option {cmd:test()} compares what the model announces with what is observed later in a
panel: it is the simplest way to see these limits in the data. {p_end}

{title:Options}

{p 0 4} {cmdab:pline}   The poverty line. {p_end}

{p 0 4} {cmdab:hsize}   Household size, to count persons. It may also be a characteristic. {p_end}

{p 0 4} {cmdab:hgroup}  A numeric group variable. Table 3 gives, for each group, the mean
vulnerability, the poverty rate, the share vulnerable and the share with V >= 0.5. The model and
the limit are those of the whole sample. {p_end}

{p 0 4} {cmdab:twostage} The two regressions only, without the weighted steps. {p_end}

{p 0 4} {cmdab:vmodel}  The model of the shock: {cmd:linear} (by default, a variance that is a
regression on the characteristics, as the authors), {cmd:kernel} (a variance that is the mean of
the squared errors among the households with a close expected welfare) or {cmd:empirical} (the
errors themselves of these households, without the normal curve). {p_end}

{p 0 4} {cmdab:bwidth}  With {cmd:vmodel(kernel)}, the bandwidth of the kernel, on the scale of
ln(welfare). By default, Silverman's rule on the expected welfare of step 1. A smaller bandwidth
follows the data more closely, with more noise. {p_end}


{p 0 4} {cmdab:compare} Estimates both models of the variance (linear and kernel) on the same
sample, and Table 5 gives, for the statistics of Tables 1 and 2, the two estimates, their
difference (kernel - linear), its standard error, t and P>|t|. The standard error takes the
covariance of the two estimates into account: the difference is linearized by the difference of
their linearized variables. A difference that is not significant does not prove that both models
are right: it says that, for this statistic, the choice of the model does not change the answer.
A significant difference says that at least one of the two models is wrong. {p_end}

{p 0 4} {cmdab:fgt}     Shows, at the end of the results, the depth and the severity of the
vulnerability: the FGT indices of the chance of not being poor, 1 - V, with the line 1 - limit.
FGT(a) is the mean of ((V - limit)/(1 - limit))^a over the persons with V > limit (zero for the
others): FGT(0) is the share of the vulnerable, FGT(1) how far above the limit their chance of
being poor is, on average, and FGT(2) gives more weight to the most vulnerable. Read the
vulnerability as a chance: a vulnerable person is not a poor person of tomorrow; the expected
number of poor tomorrow is the sum of the chances, the mean vulnerability. With {cmd:compare},
Table 5 also compares FGT(1) and FGT(2). {p_end}

{p 0 4} {cmdab:vline}   The limit above which a person is called vulnerable. By default, the
poverty rate of the survey (more risk than the average person). A limit of 0.5 is also common:
then V >= 0.5 means only that the expected welfare is below the line, and the risk plays no role.
Table 1 gives both. {p_end}

{p 0 4} {cmdab:test}    The welfare of the same households in a later period. Table 4 groups the
persons by the vulnerability announced (below 10%, 10 to 25%, 25 to 50%, 50% and more) and gives
the poverty rate observed later in each class; also the poverty rate later for the four groups of
Table 2. No standard error is given for this test. The test needs a panel: the same households,
visited again (two waves are enough). Without a panel, a later survey of the same population still
allows a weaker check, by group and not by household: compare the mean vulnerability announced
(with {cmd:hgroup()} for the regions) with the poverty rate of the later survey ({help ipov}).
Table 4b gives, out of 100 persons, the poor expected (the sum of the chances V) and the poor
observed later, for the vulnerable, the others and all ({cmd:r(test_check)}). The check uses
groups made with V, which depends on the characteristics only. A group cut by the poverty of the
same period (as in Table 2) carries the shock of that period, which the model does not know: its
expected and observed poor need not agree, even when the model is right on average. {p_end}

{p 0 4} {cmdab:vgen}    A new variable that keeps the vulnerability of each household. {p_end}

{p 0 4} {cmdab:dregres} Shows the regressions of the estimation (with Stata's standard errors,
not those of the design). {p_end}

{p 0 4} {cmdab:dec}     The number of decimals (default 4). {p_end}

{title:Saved results}

{p 4 4}{cmd:r(results)}: the estimates and standard errors of Tables 1 and 2, and of FGT(1) and
FGT(2) (columns fgt1 and fgt2, computed with or without the option {cmd:fgt}).
{cmd:r(groups)}, {cmd:r(test)}, {cmd:r(test_groups)} and {cmd:r(test_check)}, when asked. {cmd:r(N)}, {cmd:r(pline)},
{cmd:r(limit)}, {cmd:r(bandwidth)} (of the kernel of the shares), {cmd:r(df_r)} and {cmd:r(fgls)}.
With {cmd:vmodel(kernel)}: {cmd:r(vbandwidth)}, the bandwidth of the variance. {cmd:r(vmodel)}: the
model of the variance. With {cmd:compare}: {cmd:r(compare)} (linear, kernel, diff, ste, t and
p, one row per statistic). With {cmd:vmodel(empirical)}: {cmd:r(ebandwidth)}, the bandwidth on the errors. {p_end}

{title:Examples}

{p 4 10 2}
NOTE: All the examples can be run by clicking on the blue hyperlinks.

{p 0 4} {cmd:Example 1:} Vulnerability in Burkina Faso, 1998. {p_end}

sysuse bkf98I, clear
povul exppc size i.sex i.zone i.gse, pline(80000) hsize(size)

{txt}      ({stata "dasp_examples ex_povul_01"    :example 1: click to run in command window})
{txt}      ({stata "dasp_examples ex_povul_db_01" :example 1: click to run in dialog box})

{p 0 4} {cmd:Example 2:} By zone, with the two steps only. {p_end}

sysuse bkf98I, clear
povul exppc size i.sex i.zone i.gse, pline(80000) hsize(size) hgroup(zone) twostage

{txt}      ({stata "dasp_examples ex_povul_02"    :example 2: click to run in command window})

{p 0 4} {cmd:Example 3:} Rural China: the vulnerability of 1999, and the poverty observed in 2001. {p_end}

sysuse china_rur, clear
povul pccon99 hs i.strata, pline(1) hsize(hs) test(pccon01)

{txt}      ({stata "dasp_examples ex_povul_03"    :example 3: click to run in command window})

{p 0 4} {cmd:Example 4:} As example 1, with the variance of the shock by a kernel on the expected
welfare. {p_end}

sysuse bkf98I, clear
povul exppc size i.sex i.zone i.gse, pline(80000) hsize(size) vmodel(kernel)

{txt}      ({stata "dasp_examples ex_povul_04"    :example 4: click to run in command window})

{title:Reference(s)}
{p 4 8} Chaudhuri, Shubham, Jyotsna Jalan, and Asep Suryahadi (2002). "Assessing Household
Vulnerability to Poverty from Cross-sectional Data: A Methodology and Estimates from
Indonesia", Discussion Paper 0102-52, Department of Economics, Columbia University.{p_end}

{title:See also}
{p 4 8} {help povsp}: poverty over time, counted by periods. {help dtcpov}: chronic and
transient poverty.{p_end}

{title:Authors}
Abdelkrim Araar

{title:Contact}
If you note any problems, please contact {bf:Abdelkrim Araar:} {browse "mailto:aabd@ecn.ulaval.ca"}
