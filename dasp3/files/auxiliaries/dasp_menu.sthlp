{smcl}
{* *! version 3.10}{...}
{vieweralsosee "[P] window menu" "help window menu"}{...}
{vieweralsosee "profile" "help profile"}{...}
{title:Title}

{p 4 4 2}{bf:dasp_menu} {hline 2} The menu of DASP, each time Stata is opened{p_end}

{title:Syntax}

{p 8 16 2}{cmd:dasp_menu} [{cmd:, off}]

{title:Description}

{p 4 4 2}{cmd:dasp_menu} shows the menu of DASP in the menu {bf:User}, now and each time Stata is opened.
It is run once, after the installation. To run it again changes nothing.{p_end}

{p 4 4 2}Stata keeps no menu from one session to the next. When it starts, it reads the file {bf:sysprofile.do}, then
{bf:profile.do}; see {help profile}. {cmd:dasp_menu} writes one line, {cmd:capture _daspmenu}, in {bf:sysprofile.do}, in the
folder {bf:PLUS}, where DASP is installed ({help sysdir} shows this folder). Your own {bf:profile.do} is not used.{p_end}

{title:Option}

{p 4 8 2}{cmd:off} removes this line: the menu does not come back when Stata is opened again.{p_end}

{title:Remarks}

{p 4 4 2}{bf:The line is never written twice}, whatever the number of installations. The lines that earlier versions of DASP
wrote in {bf:profile.do} are removed; a copy of the file, {bf:profile_before_dasp.do}, is kept beside it. The lines of the other
packages do not change.{p_end}

{p 4 4 2}{bf:Windows, Mac and Linux.} The command finds the folders of Stata on the three systems. If the folder {bf:PERSONAL} of Stata
does not exist yet, as on a new computer, it is created.{p_end}

{p 4 4 2}{bf:If the menu is not there}, type {cmd:_daspmenu}: it comes at once, for this session. The dialog boxes also open
without the menu, for example {cmd:db ipov}.{p_end}

{title:Stored results}

{p 4 4 2}{cmd:r(status)}: {bf:written}, {bf:present} (nothing to add), {bf:failed} or {bf:off}; {cmd:r(file)}: the file that holds the line.{p_end}

{title:Examples}

{p 4 4 2}{cmd:. dasp_menu}{p_end}
{p 4 4 2}{cmd:. dasp_menu, off}{p_end}

{title:Author}

{p 4 4 2}Araar Abdelkrim{p_end}
