{smcl}
{* 22dec2026}{...}
{hline}
{hi:DASP 3.10: Distributive Analysis Stata Package}{right:{bf:PEP}}
help for {hi:dprogress}{right:Dialog box: {bf:{dialog dprogress}}}
{hline}

{title:Title}

{p2colset 5 15 17 2}{...}
{p2col:{bf:dprogress} {hline 2}}The decomposition of the progressivity of taxes by tax{p_end}
{p2colreset}{...}


{marker syntax}{...}
{title:Syntax}

{p 8 15 2}
{cmd:dprogress} {varlist}{cmd:,} {opth grossinc(varname)} [{it:options}]

{p 4 4 2}
{it:varlist} is the list of the taxes, one variable for each good or each tax, per person.{p_end}

{synoptset 26 tabbed}{...}
{synopthdr}
{synoptline}
{syntab:The data}
{p2coldent:* {opth grossinc(varname)}}the income before the taxes{p_end}
{synopt:{opth hs:ize(varname)}}size of the household; the results then count persons{p_end}

{syntab:The table}
{synopt:{opt dec(#)}}the number of decimals; default 4{p_end}
{synopt:{opt dste(0|1)}}the standard errors, the default, or not{p_end}
{synopt:{opt xfil(filename)}}save the table in an Excel file{p_end}
{synopt:{opt xshe(name)}}the sheet of the Excel file{p_end}
{synopt:{opt xtit(text)}}the title of the table in Excel{p_end}
{synopt:{opt xlan(fr)}}the titles in French{p_end}
{synopt:{opt modrep(replace|modify)}}write a new Excel file, the default, or add the sheet to the file{p_end}

{syntab:The graph}
{synopt:{opt dgra(1)}}draw the contribution of each tax; default: no graph{p_end}
{synopt:{opt gcol(soft|vivid|gray #)}}the colours, and their intensity from 1 to 100; default {cmd:soft}{p_end}
{synopt:{opt sgra(filename)}}save the graph{p_end}
{synopt:{opt egra(filename)}}export the graph as an image{p_end}
{synoptline}
{p 4 6 2}* This option is required.{p_end}
{p 4 6 2}The sampling weight comes from {help svyset}.{p_end}


{marker description}{...}
{title:Description}

{pstd}
Who pays a tax, the rich or the poor? A tax is {it:progressive} when the share of the income that goes to it rises with the
income. The index of Kakwani gives one number for the whole tax: above 0, the tax is progressive; below 0, it is
{it:regressive}. {cmd:dprogress} divides it between the taxes, for example the value added tax on ten groups of goods, with the
standard errors of each part.{p_end}

{pstd}
Look at the sign of the index before you read the relative contributions. When the index is negative, a positive relative
contribution means that the tax makes the whole tax more regressive.{p_end}

{pstd}
Section 9.14 of the {browse "https://aabbdd12.github.io/SDASP3N/manual/DASP_MANUAL_V310.pdf#page=208":DASP 3.10 manual} gives the method and the examples.{p_end}

{marker options}{...}
{title:Options}

{dlgtab:The data}

{phang}
{opth grossinc(varname)} is the income before the taxes, which ranks the persons. It is required.{p_end}

{phang}
{opth hsize(varname)} is the size of the household. The results then count persons, not households.{p_end}

{dlgtab:The table}

{phang}
{opt dec(#)} is the number of decimals: 4 by default.{p_end}

{phang}
{opt dste(0|1)}: with {cmd:dste(0)}, the standard errors are not displayed.{p_end}

{phang}
{opt xfil(filename)} saves the table in an Excel file, in the sheet {opt xshe(name)}, with the title {opt xtit(text)};
{opt xlan(fr)} writes the titles in French; {opt modrep(modify)} adds the sheet to the file, in the place of a new file.{p_end}

{dlgtab:The graph}

{phang}
{opt dgra(1)} draws the contribution of each tax to the index of Kakwani. By default, no graph.{p_end}

{phang}
{opt gcol(soft|vivid|gray #)} gives the colours: {cmd:soft}, the default; {cmd:vivid}; or {cmd:gray}, for printing. A number from
1 to 100 is their intensity: {cmd:gcol(soft 60)}; alone, it is for the vivid colours.{p_end}

{phang}
{opt sgra(filename)} saves the graph in the Stata format (*.gph); {opt egra(filename)} exports it (*.png, *.pdf, *.eps...).{p_end}

{phang}
With a graph, the options of {help twoway_options} are accepted, for example {cmd:title()}.{p_end}


{marker formula}{...}
{title:How it is calculated}

{pstd}
Let I(X) be the Gini index of the gross income X. Let Cⱼ be the concentration index of the tax j, when the persons are ranked
by their gross income, and sⱼ its share in the sum of the taxes T. The concentration index of the sum is C(T) = Σⱼ sⱼ Cⱼ. So
the index of Kakwani is{p_end}

      C(T) − I(X) = Σⱼ sⱼ [ Cⱼ − I(X) ]

{pstd}
The contribution of the tax j is sⱼ [ Cⱼ − I(X) ]: its size times its own index of Kakwani.{p_end}

{marker remarks}{...}
{title:Remarks}

{pstd}
The sampling design comes from {help svyset}: the weight, the strata and the primary sampling units. Without {cmd:svyset},
each observation has the same weight and the sample is a simple random sample. The standard errors are under the estimates.{p_end}

{pstd}
An observation with a missing value in a tax, in {cmd:grossinc()} or in {cmd:hsize()} is left out, with a message that gives the number of observations
left out.{p_end}


{marker results}{...}
{title:Stored results}

{pstd}
{cmd:dprogress} stores in {cmd:e()} the estimates of its tables, in their order: {cmd:e(b)} and {cmd:e(se)}, the estimates and their standard errors, and {cmd:e(table)}, with the rows b, se, t,
pvalue, ll, ul, df and crit, as the {cmd:r(table)} of Stata. The names come from the tables: the row, after the column as an equation when a table has several columns of estimates. After Example 1,
the first one is {cmd:Tax_Share:IVA_en_Comida_y_Bebidas_con_equi}: {cmd:display _b[Tax_Share:IVA_en_Comida_y_Bebidas_con_equi]} gives the estimate,
{cmd:display _se[Tax_Share:IVA_en_Comida_y_Bebidas_con_equi]} its standard error. Also {cmd:e(df_r)}, {cmd:e(level)}, {cmd:e(conf)}, {cmd:e(cmd)}, {cmd:e(cmdline)} and {cmd:e(title)}. The estimates of
the user (a regression, for example) are put aside while {cmd:dprogress} runs: they come back when it leaves no table of estimates.{p_end}

{marker examples}{...}
{title:Examples}

{p 4 4 2}Each example runs by a click on the blue links under it: in the Command window, or in the dialog box filled with the same options.{p_end}

{p 0 4}{cmd:Example 1:}  The progressivity of the value added tax, split between ten groups of goods.{p_end}

sysuse vat_source_mx_2012, clear
svyset _n [pweight=factor_hog]
dprogress iva1_eq iva2_eq iva3_eq iva4_eq iva5_eq iva6_eq iva7_eq iva8_eq iva9_eq iva10_eq, grossinc(Xeq_12) dste(0)

{txt}      (Example 1: {stata "dasp_examples ex_dprogress_01":Run in Command Window} || {stata "dasp_examples ex_dprogress_db_01":Run in Dialog Box})


{p 0 4}{cmd:Example 2:}  The same, with a graph.{p_end}

sysuse vat_source_mx_2012, clear
svyset _n [pweight=factor_hog]
dprogress iva1_eq-iva10_eq, grossinc(Xeq_12) dgra(1)

{txt}      (Example 2: {stata "dasp_examples ex_dprogress_02":Run in Command Window} || {stata "dasp_examples ex_dprogress_db_02":Run in Dialog Box})


{marker references}{...}
{title:References}

{phang}
Kakwani, N. C. (1977). "Measurement of Tax Progressivity: An International Comparison". {it:Economic Journal}, 87, 71-80.{p_end}


{marker authors}{...}
{title:Authors}

{pstd}
Abdelkrim Araar and Jean-Yves Duclos{p_end}

{pstd}
For a problem or a question, write to {browse "mailto:aabd@ecn.ulaval.ca":Abdelkrim Araar}.{p_end}
