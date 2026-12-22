{smcl}
{* December 2026}{...}
{hline}
{hi:DASP 3.10 : Distributive Analysis Stata Package}{right:{bf:PEP}}
help for {hi:hidja }{right:Dialog box:  {bf:{dialog hidja}}}
{hline}

{title:Horizontal inequity and reranking (Duclos, Jalbert and Araar 2003)}

{title:Description}
{p 4 4}
Taxes and transfers change gross incomes X into net incomes N. Their redistributive effect is the
inequality that they remove, dI = I(X) - I(N). The module {cmd:hidja} splits it into three parts: {p_end}
{p 8 12}V, {it:vertical equity}: the inequality removed if all those with the same gross income received the same net income; {p_end}
{p 8 12}H, {it:horizontal inequity}: what is lost because equals are treated unequally; {p_end}
{p 8 12}R, {it:reranking}: what is lost because the order of the persons changes between X and N. {p_end}
{p 4 4}
Thus dI = V - H - R. The same effect is also given in income units: dC = V* - H* - R*. {p_end}

{title:Syntax}

{p 8 10}{cmd:hidja}  {it:X} {it:N} [{cmd:if}] [{cmd:in}] [{cmd:,}
{cmd:HSize(}{it:varname}{cmd:)}
{cmd:HGroup(}{it:varname}{cmd:)}
{cmd:RHO(}{it:real}{cmd:)}
{cmd:EPSilon(}{it:real}{cmd:)}
{cmd:BANDwidth(}{it:real}{cmd:)}
{cmd:DEGree(}{it:0|1|2|3}{cmd:)}
{cmd:RELAX(}{it:real}{cmd:)}
{cmd:SE(}{it:boot|none}{cmd:)}
{cmd:NREP(}{it:int}{cmd:)}
{cmd:SEED(}{it:int}{cmd:)}
{cmd:LEVEL(}{it:real}{cmd:)}
{cmd:CONF(}{it:ts|lb|ub}{cmd:)}
{cmd:DEC(}{it:int}{cmd:)}
{cmd:NODOTS}
]

{p}where {it:X} is the gross income and {it:N} the net income. {p_end}

{title:Version} 15.0 and higher.

{title:Remark(s)}
{p 4 4}Set the sampling design of the survey before using this module (see {help svyset}). Without a design, simple random sampling is assumed. {p_end}

{title:The method}
{p 4 4}{ul:The index.} Inequality is measured by the Gini-Atkinson index of Araar and Duclos (2003): I = 1 - EDE/mean, where EDE is the
equally-distributed-equivalent income. It has two parameters: {cmd:rho()}, the aversion to inequality of the ranks, and {cmd:epsilon()}, the
aversion to inequality of the incomes. With rho = 2 and epsilon = 0, it is the Gini index; with rho = 1, the Atkinson index. {p_end}
{p 4 4}{ul:The four indices.} I(X) and I(N) are the inequality of the gross and of the net incomes. I(N|rank of X) uses the net incomes with the
ranks of the gross incomes; persons with the same gross income share the same rank (Urban 2013). I(E[N|X]) uses the expected net incomes:
the net income that a person would receive, on average, given the gross income. Then V = I(X) - I(E[N|X]), H = I(N|rank of X) - I(E[N|X]), and
R = I(N) - I(N|rank of X). {p_end}
{p 4 4}{ul:The expected net income} is estimated by a local polynomial regression of N on X, of degree 3 (as in Urban 2013), with a Gaussian
kernel and the bandwidth of Silverman's rule. With {cmd:degree(1)}, it is the local linear regression, as in DAD. The local mean, {cmd:degree(0)},
flattens the relation between N and X: V and H are then too large, and they increase with the bandwidth. {p_end}
{p 4 4}{ul:The check.} With epsilon = 0, H is 0 when the expected net incomes are right (Urban 2013). The module computes H with
epsilon = 0 and shows it under the table. If it is not small compared to H, try another bandwidth or degree. {p_end}
{p 4 4}{ul:The income units.} The mean of N is set to 1. mu_F is the mean income that would give the welfare of N with the inequality of X:
mu_F = (1 - I(N))/(1 - I(X)). mu_NR is the same for the net incomes with the ranks of the gross incomes: mu_NR = (1 - I(N))/(1 - I(N|rank of X)). To find
mu_NH, the net incomes of those who have the same gross income are also replaced by one income, their equally-distributed-equivalent income
xi: mu_NH = mu_NR times the mean, over the 100 percentiles of X, of xi divided by the local mean of the net incomes. One minus this mean is the average
percentage of income that horizontal inequity costs. Then dC = mu_F - 1, V* = mu_F - mu_NH, H* = mu_NR - mu_NH and R* = 1 - mu_NR. {p_end}
{p 4 4}{ul:H* and the software DAD.} H* follows the program of DAD 4.6: the distribution of the net incomes at each percentile of X is given by the kernel, and it is
lightly smoothed. DAD draws 200 incomes at random in each of these distributions, so that its H* changes a little from one run to the next. Here the mean over all
the possible draws is computed: the result is the same at each run. With epsilon = 0, H* = 0. {p_end}
{p 4 4}{ul:The standard errors} come from a bootstrap of the sampling design (Rao and Wu): in each stratum, n - 1 of the n primary sampling units
are drawn with replacement, and the weights are multiplied by n/(n - 1). The whole calculation, bandwidth included, is made again for
each replication. Use {cmd:seed()} to find the same results again. {p_end}

{title:Options}

{p 0 4} {cmdab:hsize}    Household size. For example, to compute inequality at the level of individuals, households are weighted by their size (in addition to the sampling weight, set with {help svyset}).{p_end}

{p 0 4} {cmdab:hgroup}    Variable that captures a group. The decomposition is then also made within each group. {p_end}

{p 0 4} {cmdab:rho}    Parameter of aversion to the inequality of ranks, 1 or more. By default, rho = 2. {p_end}

{p 0 4} {cmdab:epsilon}    Parameter of aversion to the inequality of incomes, 0 or more. By default, epsilon = 0.5. With epsilon = 0, horizontal inequity has no cost: H = 0. With epsilon of 1 or
more, all the incomes must be positive. {p_end}

{p 0 4} {cmdab:bandwidth}    Bandwidth of the regression, as a share of the mean of X. By default, Silverman's rule: 0.9 min(sd, interquartile range/1.34) n^(-1/5). {p_end}

{p 0 4} {cmdab:degree}    Degree of the local polynomial of the expected net income: 0 (local mean), 1, 2 or 3 (the default). {p_end}

{p 0 4} {cmdab:relax}    A share between 0 and 1 (1 not included). With {cmd:relax(}{it:s}{cmd:)}, the share {it:s} of the difference between the net income and the expected net income is seen as
legitimate: it is not counted as horizontal inequity. By default, relax = 0: every difference between equals counts. Only V and H change, by the same amount (and V* and H*). {p_end}

{p 0 4} {cmdab:se}    {cmd:boot} (the default) or {cmd:none}, for the estimates only. {p_end}

{p 0 4} {cmdab:nrep}    Number of replications of the bootstrap (200 by default). {p_end}

{p 0 4} {cmdab:seed}    Seed of the random numbers. {p_end}

{p 0 4} {cmdab:level}    Confidence level, in percent (95 by default). {p_end}

{p 0 4} {cmdab:conf}    Type of confidence interval: {cmd:ts} (two-sided, the default), {cmd:lb} (lower-bounded) or {cmd:ub} (upper-bounded). {p_end}

{p 0 4} {cmdab:dec}    Number of decimals used in the display of results (6 by default). {p_end}

{p 0 4} {cmdab:nodots}    Does not show the progress of the bootstrap. {p_end}

{title:Stored results}
{p 4 8}Scalars: {cmd:r(dI)}, {cmd:r(V)}, {cmd:r(H)}, {cmd:r(R)}; {cmd:r(I_X)}, {cmd:r(I_N)}, {cmd:r(I_NP)}, {cmd:r(I_NE)}; {cmd:r(muF)}, {cmd:r(muNR)}, {cmd:r(muNH)}; {cmd:r(dC)}, {cmd:r(Vs)}, {cmd:r(Hs)}, {cmd:r(Rs)};
the standard errors with the prefix se_, for example {cmd:r(se_H)}; {cmd:r(band)}, {cmd:r(check)}, {cmd:r(N)}. {p_end}
{p 4 8}Matrices: {cmd:r(est)} and {cmd:r(ste)}, one row per group and the population in the last row. {p_end}

{pstd}
{cmd:hidja} stores in {cmd:e()} the estimates of its tables, in their order: {cmd:e(b)} and {cmd:e(se)}, the estimates and their standard errors, and {cmd:e(table)}, with the rows b, se, t, pvalue, ll, ul, df and crit, as the {cmd:r(table)} of Stata. The names come from the tables: the row, after the column as an equation when a table has several columns of estimates. After Example 1, the first one is {cmd:Inequality_Gini_Atkinson_index:I_X}: {cmd:display _b[Inequality_Gini_Atkinson_index:I_X]} gives the estimate, {cmd:display _se[Inequality_Gini_Atkinson_index:I_X]} its standard error. Also {cmd:e(df_r)}, {cmd:e(level)}, {cmd:e(conf)}, {cmd:e(cmd)}, {cmd:e(cmdline)} and {cmd:e(title)}. The estimates of the user (a regression, for example) are put aside while {cmd:hidja} runs: they come back when it leaves no table of estimates.{p_end}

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

{title:References}

{p 4 8}Araar, A. and Duclos, J.-Y. (2003), An Atkinson-Gini family of social evaluation functions, {it:Economics Bulletin}, 3(19), 1-16. {p_end}
{p 4 8}Duclos, J.-Y., Jalbert, V. and Araar, A. (2003), Classical horizontal inequity and reranking: an integrating approach, in Y. Amiel and J. A. Bishop (eds.), {it:Research on Economic Inequality}, 10, 65-100. {p_end}
{p 4 8}Urban, I. (2013), Implementation issues in the Duclos-Jalbert-Araar decomposition of redistributive effect, {it:Public Finance Review}, 41(1), 121-143. {p_end}

{title:Authors}
Abdelkrim Araar
Jean-Yves Duclos

{title:Contact}
If you note any problems, please contact {bf:Abdelkrim Araar:} {browse "mailto:aabd@ecn.ulaval.ca"}
