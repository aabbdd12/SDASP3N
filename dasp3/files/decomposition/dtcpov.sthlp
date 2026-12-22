{smcl}
{* 22dec2026}{...}
{hline}
{hi:DASP 3.10: Distributive Analysis Stata Package}{right:{bf:PEP}}
help for {hi:dtcpov}{right:Dialog box: {bf:{dialog dtcpov}}}
{hline}

{title:Title}

{p2colset 5 15 17 2}{...}
{p2col:{bf:dtcpov} {hline 2}}Chronic and transient poverty{p_end}
{p2colreset}{...}


{marker syntax}{...}
{title:Syntax}

{p 8 15 2}
{cmd:dtcpov} {varlist}{cmd:,} {opt pl:ine(#)} {opt al:pha(#)} [{it:options}]

{p 4 4 2}
{it:varlist} is the living standard of each period (for example, inc_1998 inc_2000...), one row for each household: at least
two periods.{p_end}

{synoptset 24 tabbed}{...}
{synopthdr}
{synoptline}
{syntab:The variables}
{synopt:{opth hs:ize(varname)}}size of the household, to count persons{p_end}

{syntab:The decomposition}
{p2coldent:* {opt pl:ine(#)}}the poverty line{p_end}
{p2coldent:* {opt al:pha(#)}}the parameter of the FGT index{p_end}
{synopt:{opt appr:oach(jr|dag)}}Jalan and Ravallion, the default, or Duclos, Araar and Giles{p_end}
{synopt:{opt cbi:as(anal|boot)}}the correction of the bias of a few periods{p_end}
{synopt:{opt nr:ep(#)}}with {cmd:cbias(boot)} and more than 8 periods, the number of draws; default 100{p_end}
{synopt:{opt c:ens(yes|no)}}censored incomes; default {cmd:cens(no)}{p_end}

{syntab:The results}
{synopt:{opt dec(#)}}the number of decimals; default 3{p_end}
{synoptline}
{p 4 6 2}* These options are required.{p_end}
{p 4 6 2}The sampling weight comes from {help svyset}.{p_end}


{marker description}{...}
{title:Description}

{pstd}
A household can be poor in all the periods, or only in some of them. Its poverty is {it:chronic} when it would stay poor even if
its good and bad years were averaged out. It is {it:transient} when it comes from the moves of its living standard: a bad
harvest, a lost job. {cmd:dtcpov} splits the total poverty of a panel (the same households, visited in several periods) into
these two parts, with their standard errors.{p_end}

{pstd}
Section 6.1 of the {browse "https://aabbdd12.github.io/SDASP3N/manual/DASP_MANUAL_V310.pdf#page=98":DASP 3.10 manual} gives the
method and the examples. {help povsp} counts the periods spent in poverty; {help povul} estimates the vulnerability to poverty
from one survey.{p_end}


{marker options}{...}
{title:Options}

{dlgtab:The variables}

{phang}
{opth hsize(varname)} is the size of the household. For example, if the living standard is the income per person, each
household then counts as many times as it has members.{p_end}

{dlgtab:The decomposition}

{phang}
{opt pline(#)} is the poverty line. The same line serves all the periods: the living standards should be in the prices of the
same period. It is required.{p_end}

{phang}
{opt alpha(#)} is the parameter of the FGT index. It is required. With alpha below 1, the transient part of the approach of
Jalan and Ravallion may be negative: the authors use alpha = 2.{p_end}

{phang}
{opt approach(jr|dag)} is the decomposition.{p_end}
{phang2}{cmd:jr}, the default, the approach of Jalan and Ravallion (1998). The total is the FGT index of all the persons and
periods; the chronic part is the FGT index of the mean living standards of the households; the transient part is the
difference.{p_end}
{phang2}{cmd:dag}, the approach of Duclos, Araar and Giles (2010), with alpha of 1 or more. The total is the equally distributed
equivalent gap, the FGT index to the power 1/alpha; the transient part is the mean, over the persons, of the gap between the
mean of order alpha of their relative gaps over the periods and their simple mean; the chronic part is the difference. The
results also give Γ₁, the mean relative gap, and C(α), the chronic part minus Γ₁: what the inequality of the gaps
between the persons adds.{p_end}

{phang}
{opt cbias(anal|boot)} corrects the bias of a few periods: with few periods, the mean of each household is itself noisy, and
chronic poverty looks larger than it is. {cmd:anal} gives an analytical correction, {cmd:boot} a bootstrap correction. The bias
shown is the chronic poverty without the correction minus the chronic poverty with it: it is positive when the few periods make
chronic poverty look larger.{p_end}

{phang}
{opt nrep(#)} is the number of draws of each person, with {cmd:cbias(boot)} and more than 8 periods: 100 by default. Up to 8
periods, all the possible draws of the periods are used, with their probabilities: nothing is drawn at random, and the results
are the same at each run.{p_end}

{phang}
{opt cens(yes|no)}: with {cmd:cens(yes)}, a living standard above the line is set to the line before the mean of each household
is computed: a good period above the line no longer makes up for a bad one. All the results change, those without the bias
correction included.{p_end}

{dlgtab:The results}

{phang}
{opt dec(#)} is the number of decimals: 3 by default.{p_end}


{marker remarks}{...}
{title:Remarks}

{pstd}
The sampling design comes from {help svyset}: the weight, the strata and the primary sampling units. Without {cmd:svyset},
each observation has the same weight and the sample is a simple random sample.{p_end}

{pstd}
An observation with a missing value in a period or in {cmd:hsize()} is left out, with a message that gives the number of
observations left out.{p_end}


{marker examples}{...}
{title:Examples}

{p 4 4 2}Each example runs by a click on the blue links under it: in the Command window, or in the dialog box filled with the same options.{p_end}

{p 0 4}{cmd:Example 1:}  Chronic and transient poverty, four visits: the approach of Jalan and Ravallion.{p_end}

sysuse china_rur, clear
dtcpov pccon87 pccon89 pccon91 pccon93, pline(1.0) alpha(2.0) hsize(hs) dec(6)

{txt}      (Example 1: {stata "dasp_examples ex_dtcpov_01":Run in Command Window} || {stata "dasp_examples ex_dtcpov_db_01":Run in Dialog Box})


{p 0 4}{cmd:Example 2:}  The same, with the analytic correction of the bias of a few periods.{p_end}

sysuse china_rur, clear
dtcpov pccon87 pccon89 pccon91 pccon93, pline(1.0) alpha(2.0) hsize(hs) dec(6) cbias(anal)

{txt}      (Example 2: {stata "dasp_examples ex_dtcpov_02":Run in Command Window} || {stata "dasp_examples ex_dtcpov_db_02":Run in Dialog Box})


{p 0 4}{cmd:Example 3:}  The same, with censored incomes and the bootstrap correction.{p_end}

sysuse china_rur, clear
dtcpov pccon87 pccon89 pccon91 pccon93, pline(1.0) alpha(2.0) hsize(hs) dec(6) cbias(boot) cens(yes) nrep(100)

{txt}      (Example 3: {stata "dasp_examples ex_dtcpov_03":Run in Command Window} || {stata "dasp_examples ex_dtcpov_db_03":Run in Dialog Box})


{marker results}{...}
{title:Stored results}

{pstd}
{cmd:dtcpov} stores in {cmd:r()}:{p_end}

{synoptset 16 tabbed}{...}
{p2col 5 16 20 2: Scalars}{p_end}
{synopt:{cmd:r(tfgt)}}the total poverty{p_end}
{synopt:{cmd:r(cfgt)}}the chronic part{p_end}
{synopt:{cmd:r(trfgt)}}the transient part{p_end}
{synopt:{cmd:r(bias)}}with {cmd:cbias()}, the bias{p_end}
{synopt:{cmd:r(bcfgt)}}with {cmd:cbias()}, the corrected chronic part{p_end}
{synopt:{cmd:r(btrfgt)}}with {cmd:cbias()}, the corrected transient part{p_end}
{synopt:{cmd:r(gaanal)}}with {cmd:approach(dag)}, Γ₁, the mean relative gap{p_end}
{synopt:{cmd:r(calpha)}}with {cmd:approach(dag)}, C(α){p_end}
{synopt:{cmd:r(ccfgt)}}with {cmd:approach(dag)} and {cmd:cbias()}, the corrected chronic part{p_end}
{synopt:{cmd:r(ctrfgt)}}with {cmd:approach(dag)} and {cmd:cbias()}, the corrected transient part{p_end}

{pstd}
{cmd:dtcpov} stores in {cmd:e()} the estimates of its tables, in their order: {cmd:e(b)} and {cmd:e(se)}, the estimates and their standard errors, and {cmd:e(table)}, with the rows b, se, t, pvalue, ll, ul, df and crit, as the {cmd:r(table)} of Stata. The names come from the tables: the row, after the column as an equation when a table has several columns of estimates. After Example 1, the first one is {cmd:Transient}: {cmd:display _b[Transient]} gives the estimate, {cmd:display _se[Transient]} its standard error. Also {cmd:e(df_r)}, {cmd:e(level)}, {cmd:e(conf)}, {cmd:e(cmd)}, {cmd:e(cmdline)} and {cmd:e(title)}. The estimates of the user (a regression, for example) are put aside while {cmd:dtcpov} runs: they come back when it leaves no table of estimates.{p_end}


{marker references}{...}
{title:References}

{phang}
Duclos, J.-Y., Araar, A. and Giles, J. (2010). "Chronic and Transient Poverty: Measurement and Estimation, with Evidence from
China". {it:Journal of Development Economics}, 91(2), 266-277.{p_end}

{phang}
Jalan, J. and Ravallion, M. (1998). "Transient Poverty in Postreform Rural China". {it:Journal of Comparative Economics},
26(2), 338-357.{p_end}

{phang}
Jalan, J. and Ravallion, M. (2000). "Is Transient Poverty Different? Evidence for Rural China".
{it:Journal of Development Studies}, 36(6), 82-99.{p_end}


{marker authors}{...}
{title:Authors}

{pstd}
Abdelkrim Araar and Jean-Yves Duclos{p_end}

{pstd}
For a problem or a question, write to {browse "mailto:aabd@ecn.ulaval.ca":Abdelkrim Araar}.{p_end}
