*! version 3.10
*! Conceived and programmed by Dr. Araar Abdelkrim, Universite Laval, Quebec, Canada (2006-2026)
* dasp_menu: shows the menu of DASP, and brings it back each time Stata is opened.
* Stata keeps no menu from one session to the next. When it starts, it runs sysprofile.do, then profile.do.
* One line, "capture _daspmenu", is written in sysprofile.do, in the folder PLUS, where DASP itself is installed:
* this folder always exists and the user can write in it. The line is never written twice, and the lines that
* earlier versions of DASP wrote in profile.do are removed (a copy of the file is kept).
capture program drop dasp_menu
program define dasp_menu, rclass
version 11.0
syntax [, OFF]

* the folders where Stata looks for these files, in its order
local home : environment USERPROFILE
if "`c(os)'" != "Windows" {
    local h : environment HOME
    local home `"`h'/Documents/Stata"'
}
local n = 0
foreach d in `"`c(sysdir_stata)'"' `"`home'"' `"`c(sysdir_site)'"' `"`c(sysdir_personal)'"' `"`c(sysdir_plus)'"' `"`c(sysdir_oldplace)'"' {
    local d = subinstr(`"`d'"', "\", "/", .)
    if substr(`"`d'"', -1, 1) == "/" local d = substr(`"`d'"', 1, length(`"`d'"') - 1)
    if `"`d'"' != "" {
        local ++n
        local dir`n' `"`d'"'
    }
}
local plus = subinstr(`"`c(sysdir_plus)'"', "\", "/", .)
if substr(`"`plus'"', -1, 1) == "/" local plus = substr(`"`plus'"', 1, length(`"`plus'"') - 1)

* the file that receives the line: a sysprofile.do that already exists hides the later ones, so the line goes there
local file `"`plus'/sysprofile.do"'
forvalues i = 1/`n' {
    capture confirm file `"`dir`i''/sysprofile.do"'
    if _rc == 0 {
        local file `"`dir`i''/sysprofile.do"'
        continue, break
    }
}

local status "present"
local removed = 0
local others = 0
forvalues i = 1/`n' {
    foreach name in sysprofile profile {
        local f `"`dir`i''/`name'.do"'
        capture confirm file `"`f'"'
        local there = (_rc == 0)
        local want = (`"`f'"' == `"`file'"' & "`off'" == "")
        if `there' {
            tempfile new
            mata: _dasp_menu_lines(`"`f'"', `"`new'"', `want')
            if "`name'" == "profile" local others = `others' + `other'
            if `change' {
                if "`name'" == "profile" {
                    local b `"`dir`i''/profile_before_dasp.do"'
                    local k = 1
                    capture confirm new file `"`b'"'
                    while _rc {
                        local ++k
                        local b `"`dir`i''/profile_before_dasp`k'.do"'
                        capture confirm new file `"`b'"'
                    }
                    capture copy `"`f'"' `"`b'"'
                }
                if `empty' & "`name'" == "sysprofile" capture erase `"`f'"'
                else capture copy `"`new'"' `"`f'"', replace
                if _rc == 0 {
                    local ++removed
                    if `want' local status "written"
                    if "`name'" == "profile" dis as txt `"(`old' earlier line(s) of DASP removed from `f'; copy: `b')"'
                }
                else if `want' local status "failed"
            }
        }
    }
}
if "`off'" == "" {
    capture confirm file `"`file'"'
    if _rc {
        capture {
            tempname h
            file open `h' using `"`file'"', write text replace
            file write `h' "capture _daspmenu" _n
            file close `h'
        }
        local status = cond(_rc == 0, "written", "failed")
    }
}

if "`off'" != "" {
    dis as txt "The menu of DASP will not come back when Stata is opened again." _n "(type " as input "dasp_menu" as txt " to have it again)"
    return local status "off"
    exit
}
return local status "`status'"
return local file `"`file'"'
if "`status'" == "present" {
    dis as txt "The menu of DASP is already set: nothing to add." _n `"(file: `file'; if you do not see the menu now, type "' as input "_daspmenu" as txt ")"
    exit
}
capture _daspmenu
if "`status'" == "failed" {
    dis as err `"Stata cannot write in `file'."'
    dis as txt "The menu of DASP is in the menu " as res "User" as txt " for this session only; type " as input "_daspmenu" as txt " in each session."
    exit 603
}
dis as txt "The menu of DASP is in the menu " as res "User" as txt ", now and each time Stata is opened." _n `"(file: `file')"'
if `others' dis as txt "The menus of your other packages come back when Stata is opened again."
end

version 11.0
mata:
// reads file f and writes in g the same lines without those of DASP; with want, "capture _daspmenu" is the first line
void _dasp_menu_lines(string scalar f, string scalar g, real scalar want)
{
    string colvector L, K
    string scalar s, p
    real scalar i, h, old, other, good
    L = cat(f); K = J(0, 1, ""); old = 0; other = 0; good = 0
    for (i = 1; i <= rows(L); i++) {
        s = strtrim(subinstr(L[i], char(9), " "))
        if (substr(s, 1, 1) == "*" | substr(s, 1, 2) == "//") K = K \ L[i]
        else if (regexm(s, "^((cap|capt|captu|captur|capture|qui|quie|quiet|quietl|quietly|noi|nois|noisily) +)*_daspmenu$")) {
            old = old + 1
            if (s == "capture _daspmenu") good = good + 1
        }
        else if (strlen(s) > 9 & substr(s, -9, 9) == "_daspmenu" & substr(s, -10, 1) != " ") {      // glued to the line before it
            p = strrtrim(L[i]); K = K \ substr(p, 1, strlen(p) - 9); old = old + 1
        }
        else {
            K = K \ L[i]
            if (regexm(s, "^((cap|capture|qui|quietly) +)*_[a-zA-Z0-9]+_menu$")) other = other + 1
        }
    }
    st_local("old", strofreal(old)); st_local("other", strofreal(other))
    if (want) K = "capture _daspmenu" \ K
    st_local("change", strofreal(want ? !(old == 1 & good == 1) : old > 0))
    st_local("empty", strofreal(rows(K) == 0 ? 1 : (sum(strtrim(K) :!= "") == 0)))
    h = fopen(g, "w")
    for (i = 1; i <= rows(K); i++) fput(h, K[i])
    fclose(h)
}
end
