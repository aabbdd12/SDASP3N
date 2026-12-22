{smcl}
{* 22dec2026}{...}
{hline}
{hi:DASP 3.10: Distributive Analysis Stata Package}{right:{bf:PEP}}
help for {hi:DASP}{right:Package manager: {bf:{dialog dasp}}}
{hline}

{title:Title}

{p2colset 5 13 15 2}{...}
{p2col:{bf:DASP} {hline 2}}Distributive Analysis Stata Package, version 3.10{p_end}
{p2colreset}{...}


{marker description}{...}
{title:Description}

{pstd}
DASP estimates the indices and curves of poverty, inequality, polarization, progressivity, dominance and pro-poor
growth, with their standard errors. It takes into account the sampling design set by {help svyset}, and the size of
the households. Each command has a dialog box: type {cmd:db} and the name of the command, for example {cmd:db ipov}.{p_end}

{pstd}
The first result in two lines: the share of the persons who were poor in Burkina Faso in 1994.{p_end}

{phang2}{cmd:. sysuse bkf94I, clear}{p_end}
{phang2}{cmd:. ipov exppc, hsize(size) pline(41099)}{p_end}

{pstd}
The {browse "https://aabbdd12.github.io/SDASP3N/manual/DASP_MANUAL_V310.pdf":DASP 3.10 manual} explains the methods, the options and the examples of all the commands.
Chapter 1, {browse "https://aabbdd12.github.io/SDASP3N/manual/DASP_MANUAL_V310.pdf#page=5":Getting started}, goes from the installation to the first result.{p_end}


{marker commands}{...}
{title:The commands, by chapter of the manual}

{p2colset 7 20 22 2}{...}

{p 4 4 2}{bf:3. Poverty indices}  {browse "https://aabbdd12.github.io/SDASP3N/manual/DASP_MANUAL_V310.pdf#page=21":(manual, page 21)}{p_end}
{p2col:{helpb ipov}}poverty indices: FGT, EDE-FGT, Watts, Sen-Shorrocks-Thon{p_end}
{p2col:{helpb dipov}}the difference between the poverty indices of two distributions{p_end}
{p2col:{helpb imdpov}}multidimensional poverty indices, Alkire and Foster among them{p_end}
{p2col:{helpb imoda}}multiple overlapping deprivation analysis (MODA){p_end}

{p 4 4 2}{bf:4. Poverty and targeting}  {browse "https://aabbdd12.github.io/SDASP3N/manual/DASP_MANUAL_V310.pdf#page=50":(manual, page 50)}{p_end}
{p2col:{helpb itargetg}}the impact on poverty of a transfer to a population group{p_end}
{p2col:{helpb ogtpr}}sharing a fixed budget between groups to reduce poverty the most{p_end}
{p2col:{helpb itargetg2d}}targeting with two dimensions of well-being{p_end}
{p2col:{helpb itargetc}}the impact on poverty of a change in a source of income{p_end}

{p 4 4 2}{bf:5. Poverty elasticities}  {browse "https://aabbdd12.github.io/SDASP3N/manual/DASP_MANUAL_V310.pdf#page=77":(manual, page 77)}{p_end}
{p2col:{helpb efgtgr}}FGT elasticity with respect to growth of the mean{p_end}
{p2col:{helpb efgtgro}}FGT elasticity with respect to growth, four approaches{p_end}
{p2col:{helpb efgtineq}}FGT elasticity with respect to the Gini index{p_end}
{p2col:{helpb efgtine}}FGT elasticity with respect to inequality, three approaches{p_end}
{p2col:{helpb efgtg}}FGT elasticities with respect to inequality within and between groups{p_end}
{p2col:{helpb efgtc}}FGT elasticities with respect to the inequality of the sources of income{p_end}

{p 4 4 2}{bf:6. Poverty over time}  {browse "https://aabbdd12.github.io/SDASP3N/manual/DASP_MANUAL_V310.pdf#page=98":(manual, page 98)}{p_end}
{p2col:{helpb dtcpov}}chronic and transient poverty{p_end}
{p2col:{helpb povsp}}the number of periods in poverty, the spells of poverty{p_end}
{p2col:{helpb povul}}vulnerability to poverty{p_end}

{p 4 4 2}{bf:7. Inequality indices}  {browse "https://aabbdd12.github.io/SDASP3N/manual/DASP_MANUAL_V310.pdf#page=114":(manual, page 114)}{p_end}
{p2col:{helpb ineq}}inequality indices: Gini, concentration, Atkinson, entropy, ratios of quantiles and shares{p_end}
{p2col:{helpb dineq}}the difference between the inequality indices of two distributions{p_end}
{p2col:{helpb imdi}}the multidimensional inequality index of Araar (2009){p_end}

{p 4 4 2}{bf:8. Polarization indices}  {browse "https://aabbdd12.github.io/SDASP3N/manual/DASP_MANUAL_V310.pdf#page=133":(manual, page 133)}{p_end}
{p2col:{helpb ipola}}polarization indices: DER, Foster-Wolfson, Esteban-Gradín-Ray, Permanyer{p_end}
{p2col:{helpb dipola}}the difference between the polarization indices of two distributions{p_end}

{p 4 4 2}{bf:9. Decompositions}  {browse "https://aabbdd12.github.io/SDASP3N/manual/DASP_MANUAL_V310.pdf#page=145":(manual, page 145)}{p_end}
{p2col:{helpb dfgtg}}FGT poverty by population groups{p_end}
{p2col:{helpb dfgts}}FGT poverty by sources of income (Shapley value){p_end}
{p2col:{helpb dfgtgr}}the change in FGT poverty: growth and redistribution{p_end}
{p2col:{helpb dfgtg2d}}the change in FGT poverty by groups: within groups and population shifts{p_end}
{p2col:{helpb dmdafg}}the Alkire and Foster index by population groups{p_end}
{p2col:{helpb dmdafs}}the Alkire and Foster index by dimensions (Shapley value){p_end}
{p2col:{helpb dentropyg}}generalised entropy indices by population groups{p_end}
{p2col:{helpb diginig}}the Gini index by population groups{p_end}
{p2col:{helpb dsineqg}}four inequality indices by population groups{p_end}
{p2col:{helpb diginis}}the Gini index by sources of income{p_end}
{p2col:{helpb dsineqs}}four inequality indices by sources of income{p_end}
{p2col:{helpb rbdineq}}regression-based decomposition of inequality{p_end}
{p2col:{helpb dprogress}}the redistribution of a system of taxes and transfers, tax by tax{p_end}
{p2col:{helpb dpolag}}the DER polarization index by population groups{p_end}
{p2col:{helpb dpolas}}the DER polarization index by sources of income{p_end}

{p 4 4 2}{bf:10. Curves}  {browse "https://aabbdd12.github.io/SDASP3N/manual/DASP_MANUAL_V310.pdf#page=219":(manual, page 219)}{p_end}
{p2col:{helpb cfgt}}FGT curves: a poverty index at every poverty line{p_end}
{p2col:{helpb dicfgt}}the difference between two FGT curves, with its confidence interval{p_end}
{p2col:{helpb clorenz}}Lorenz and concentration curves{p_end}
{p2col:{helpb diclorenz}}the difference between two Lorenz curves, with its confidence interval{p_end}
{p2col:{helpb cpoverty}}the curves of the poverty gaps{p_end}

{p 4 4 2}{bf:11. Progressivity}  {browse "https://aabbdd12.github.io/SDASP3N/manual/DASP_MANUAL_V310.pdf#page=243":(manual, page 243)}{p_end}
{p2col:{helpb iprog}}indices of progressivity of taxes and transfers{p_end}
{p2col:{helpb cprog}}progressivity curves{p_end}
{p2col:{helpb cprogtb}}a transfer or a tax: which is more progressive{p_end}
{p2col:{helpb hidja}}vertical equity, horizontal inequity and reranking{p_end}

{p 4 4 2}{bf:12. Dominance}  {browse "https://aabbdd12.github.io/SDASP3N/manual/DASP_MANUAL_V310.pdf#page=261":(manual, page 261)}{p_end}
{p2col:{helpb dompov}}poverty dominance: where two FGT curves cross{p_end}
{p2col:{helpb domineq}}inequality dominance: where two Lorenz curves cross{p_end}
{p2col:{helpb dombdpov}}poverty dominance with two dimensions{p_end}
{p2col:{helpb cdomc}}consumption dominance curves{p_end}
{p2col:{helpb cdomc2d}}comparing the consumption dominance curves of two goods{p_end}

{p 4 4 2}{bf:13. Distributive tools}  {browse "https://aabbdd12.github.io/SDASP3N/manual/DASP_MANUAL_V310.pdf#page=285":(manual, page 285)}{p_end}
{p2col:{helpb imean}}means{p_end}
{p2col:{helpb dimean}}the difference between two means{p_end}
{p2col:{helpb iprop}}shares of the population{p_end}
{p2col:{helpb diprop}}the difference between two shares{p_end}
{p2col:{helpb quinsh}}the shares of the quantile groups{p_end}
{p2col:{helpb cdf}}cumulative distribution functions{p_end}
{p2col:{helpb c_quantile}}quantile curves{p_end}
{p2col:{helpb cdensity}}density curves{p_end}
{p2col:{helpb cnpe}}nonparametric regression curves{p_end}
{p2col:{helpb sjdensity}}joint density of two variables{p_end}
{p2col:{helpb sjdistrub}}joint distribution function of two variables{p_end}
{p2col:{helpb datest}}test of an estimate{p_end}
{p2col:{helpb decgraph}}the parts of a total, in a graph{p_end}
{p2col:{helpb indgraph}}an index across groups, in a graph{p_end}

{p 4 4 2}{bf:14. Pro-poor growth}  {browse "https://aabbdd12.github.io/SDASP3N/manual/DASP_MANUAL_V310.pdf#page=329":(manual, page 329)}{p_end}
{p2col:{helpb ipropoor}}pro-poor indices{p_end}
{p2col:{helpb gicur}}the growth incidence curve{p_end}
{p2col:{helpb cpropoorp}}primal pro-poor curves{p_end}
{p2col:{helpb cpropoord}}dual pro-poor curves{p_end}

{p 4 4 2}{bf:15. Benefit incidence}  {browse "https://aabbdd12.github.io/SDASP3N/manual/DASP_MANUAL_V310.pdf#page=346":(manual, page 346)}{p_end}
{p2col:{helpb bian}}benefit incidence analysis{p_end}
{p2col:{helpb imbi}}marginal benefit incidence{p_end}

{p 4 4 2}{bf:16. Grouped data}  {browse "https://aabbdd12.github.io/SDASP3N/manual/DASP_MANUAL_V310.pdf#page=361":(manual, page 361)}{p_end}
{p2col:{helpb ungroup}}from a table of shares, such as deciles, to a sample{p_end}
{p2colreset}{...}


{marker data}{...}
{title:The data of the examples}

{pstd}
The examples of the help files and of the manual use data files of DASP: {cmd:sysuse} opens them, for example
{cmd:sysuse bkf94I, clear}. Appendix A of the manual, {browse "https://aabbdd12.github.io/SDASP3N/manual/DASP_MANUAL_V310.pdf#page=370":The data files of the examples}, describes
each of them.{p_end}


{marker install}{...}
{title:Install and update}

{pstd}
The dialog box {dialog dasp} installs DASP, or updates it to the last version.{p_end}


{marker authors}{...}
{title:Authors}

{pstd}
Abdelkrim Araar, Jean-Yves Duclos{p_end}

{pstd}
For a problem or a question, write to {browse "mailto:aabd@ecn.ulaval.ca":Abdelkrim Araar}.{p_end}
