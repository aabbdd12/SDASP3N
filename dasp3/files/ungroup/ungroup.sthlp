{smcl}
{* 22dec2026}{...}
{hline}
{hi:DASP 3.10: Distributive Analysis Stata Package}{right:{bf:PEP}}
help for {hi:ungroup}{right:Dialog box: {bf:{dialog ungroup}}}
{hline}

{title:Title}

{p2colset 5 13 15 2}{...}
{p2col:{bf:ungroup} {hline 2}}From a table of shares to a sample of incomes{p_end}
{p2colreset}{...}


{marker syntax}{...}
{title:Syntax}

{p 8 13 2}
{cmd:ungroup} {it:p} {it:L} [{cmd:,} {it:options}]

{p 4 4 2}
{it:p} is the cumulative share of the population, and {it:L} the point of the Lorenz curve L(p) (or the share of each class, with
{cmd:share}). One observation is one point of the table.{p_end}

{synoptset 26 tabbed}{...}
{synopthdr}
{synoptline}
{syntab:The table}
{synopt:{opt share}}the second variable gives the share of each class, not the cumulative shares{p_end}
{synopt:{opt mean(#)}}the mean of the generated incomes; default 1{p_end}

{syntab:The sample}
{synopt:{opt nobs(#)}}the number of observations; default 1000{p_end}
{synopt:{opt pbot(#)} {opt bnobs(#)}}the bottom group, in % of the population, and its observations{p_end}
{synopt:{opt ptop(#)} {opt tnobs(#)}}the top group, in % of the population, and its observations{p_end}
{synopt:{opt dist(name)}}the form: {cmd:lnorm}, {cmd:norm}, {cmd:unif}, {cmd:belc}, {cmd:gqlc}, {cmd:sima}; default {cmd:lnorm}{p_end}
{synopt:{opt adj:ust(0|1)}}the adjustment of Shorrocks and Wan; default 1{p_end}

{syntab:The results}
{synopt:{opt fname(filename)}}the file of the generated sample; default {it:ungroup_data}{p_end}
{synopt:{opt dtab(0|1)}}the table of the Lorenz curve, given and generated; default 1{p_end}
{synopt:{opt lor:enz(0|1)}}the graph of the two Lorenz curves; default 0{p_end}
{synoptline}


{marker description}{...}
{title:Description}

{pstd}
A table often gives the shares of the income of the deciles, and not the incomes of the households. {cmd:ungroup} reads the
cumulative shares of the population p and the points of the Lorenz curve L(p), and writes a new file with a sample of incomes, in
the variable {cmd:_y}, whose Lorenz curve passes by these points. The indices of poverty and of inequality can then be
estimated on this sample.{p_end}

{pstd}
The method of Shorrocks and Wan (2008) has two steps. A first distribution of a chosen form ({cmd:dist()}) gives the incomes; then,
with {cmd:adjust(1)}, the incomes of each class are adjusted, so that the Lorenz curve of the sample passes exactly by the points of
the table.{p_end}

{pstd}
Section 16.1 of the {browse "https://aabbdd12.github.io/SDASP3N/manual/DASP_MANUAL_V310.pdf#page=363":DASP 3.10 manual} gives the method and the examples.{p_end}

{marker options}{...}
{title:Options}

{dlgtab:The table}

{phang}
{opt share}: the second variable gives the share of each class, not the cumulative shares; the command adds them up. They
can be in percent.{p_end}

{phang}
{opt mean(#)} is the mean of the generated incomes, taken from another source: 1 by default. With it, the incomes are in
money, and a poverty line can be used.{p_end}

{dlgtab:The sample}

{phang}
{opt nobs(#)} is the number of observations: 1000 by default.{p_end}

{phang}
{opt pbot(#)} and {opt bnobs(#)} give more observations to the bottom of the distribution: {cmd:bnobs()} observations for
the poorest {cmd:pbot()} percent. {opt ptop(#)} and {opt tnobs(#)} do the same for the top. The sample is then not self-weighted: the
variable {cmd:_w} gives the weight of each observation.{p_end}

{phang}
{opt dist(name)} is the form of the first distribution: {cmd:lnorm}, the default, the logarithm of the income is normal;
{cmd:norm}, the income is normal; {cmd:unif}, it is uniform; {cmd:gqlc}, the generalised quadratic Lorenz curve of Villaseñor and
Arnold (1989); {cmd:belc}, the Beta Lorenz curve of Kakwani (1980); {cmd:sima}, the distribution of Singh and Maddala (1976).{p_end}

{phang}
{opt adjust(0|1)}: with {cmd:adjust(1)}, the default, the adjustment of Shorrocks and Wan; with {cmd:adjust(0)}, the sample
keeps the first distribution, and its Lorenz curve passes only near the points of the table.{p_end}

{dlgtab:The results}

{phang}
{opt fname(filename)} is the file of the generated sample: {it:ungroup_data} by default.{p_end}

{phang}
{opt dtab(0)} hides the table of the Lorenz curve, given and generated. {opt lorenz(1)} draws the two Lorenz curves.{p_end}


{marker remarks}{...}
{title:Remarks}

{pstd}
The poverty and the inequality depend much on the two ends of the distribution, where a table of deciles says little: the options
{cmd:pbot()} and {cmd:ptop()} give them more observations.{p_end}


{marker results}{...}
{title:Stored results}

{pstd}
{cmd:ungroup} writes the generated sample in the file of {cmd:fname()}: the incomes in {cmd:_y}, and their weights in {cmd:_w}.{p_end}

{marker examples}{...}
{title:Examples}

{p 4 4 2}Each example runs by a click on the blue links under it: in the Command window, or in the dialog box filled with the same options.{p_end}

{p 0 4}{cmd:Example 1:}  A sample from the Lorenz curve at the ten deciles.{p_end}

clear
set obs 10
gen p = _n/10
matrix L = (0.024152, 0.060375, 0.104297, 0.155698, 0.214394, 0.282915, 0.363893, 0.464582, 0.603820, 1)
gen lp = L[1,_n]
ungroup p lp, fname(mydata.dta) lorenz(1)

{txt}      (Example 1: {stata "dasp_examples ex_ungroup_01":Run in Command Window} || {stata "dasp_examples ex_ungroup_db_01":Run in Dialog Box})


{p 0 4}{cmd:Example 2:}  The same from the shares of the deciles, with a mean of 41,000 and the quadratic Lorenz curve.{p_end}

clear
set obs 10
gen p = _n/10
matrix L = (0.024152, 0.060375, 0.104297, 0.155698, 0.214394, 0.282915, 0.363893, 0.464582, 0.603820, 1)
gen lp = L[1,_n]
gen share = 100*(lp - cond(_n == 1, 0, lp[_n-1]))
ungroup p share, share mean(41000) dist(gqlc) fname(mydata2.dta)

{txt}      (Example 2: {stata "dasp_examples ex_ungroup_02":Run in Command Window} || {stata "dasp_examples ex_ungroup_db_02":Run in Dialog Box})


{marker references}{...}
{title:References}

{phang}
Shorrocks, A. and G. Wan (2008). "Ungrouping Income Distributions: Synthesising Samples for Inequality and Poverty Analysis". Research Paper 2008/16, UNU-WIDER.{p_end}

{phang}
Aitchison, J. and J. A. C. Brown (1957). {it:The Lognormal Distribution}. Cambridge University Press.{p_end}

{phang}
Datt, G. (1998). "Computational Tools for Poverty Measurement and Analysis". FCND Discussion Paper 50, International Food Policy Research Institute.{p_end}

{phang}
Jenkins, S. P. (1999). "Analysis of Income Distributions". {it:Stata Technical Bulletin}, 48.{p_end}

{phang}
Kakwani, N. (1980). "On a Class of Poverty Measures". {it:Econometrica}, 48(2), 437-446.{p_end}

{phang}
Singh, S. K. and G. S. Maddala (1976). "A Function for Size Distribution of Incomes". {it:Econometrica}, 44(5), 963-970.{p_end}

{phang}
Villaseñor, J. A. and B. C. Arnold (1989). "Elliptical Lorenz Curves". {it:Journal of Econometrics}, 40(2), 327-338.{p_end}


{marker authors}{...}
{title:Authors}

{pstd}
Abdelkrim Araar and Jean-Yves Duclos{p_end}

{pstd}
For a problem or a question, write to {browse "mailto:aabd@ecn.ulaval.ca":Abdelkrim Araar}.{p_end}
