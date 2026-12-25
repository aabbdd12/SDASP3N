*! version 3.10
*! Conceived and programmed by Dr. Araar Abdelkrim, Universite Laval, Quebec, Canada (2006-2026)
* _dasp_personal: the folders of Stata, written in the same way on Windows, Mac and Linux: with /, without / at the end,
* and with the home folder in the place of ~. The folder PERSONAL is created when it does not exist yet (a new computer),
* with the folders above it: mkdir creates one folder at a time.
* r(start): the folder of the user where Stata looks for profile.do; r(stata) r(site) r(personal) r(plus) r(oldplace);
* r(exists): 1 if PERSONAL is there at the end
capture program drop _dasp_personal
program define _dasp_personal, rclass
version 11.0
if "`c(os)'" == "Windows" {
    local user : environment USERPROFILE
    local start `"`user'"'
}
else if "`c(os)'" == "MacOSX" {
    local user : environment HOME
    local start `"`user'/Documents/Stata"'
}
else {                                                  // Unix: Linux
    local user : environment HOME
    local start `"`user'/bin"'
}
local sysdir_start `"`start'"'
foreach w in stata site personal plus oldplace {
    local sysdir_`w' `"`c(sysdir_`w')'"'
}
foreach w in start stata site personal plus oldplace {
    local d `"`sysdir_`w''"'
    if "`c(os)'" == "Windows" local d = subinstr(`"`d'"', "\", "/", .)
    if substr(`"`d'"', 1, 1) == "~" local d = `"`user'"' + substr(`"`d'"', 2, .)
    while substr(`"`d'"', -1, 1) == "/" & length(`"`d'"') > 1 {
        local d = substr(`"`d'"', 1, length(`"`d'"') - 1)
    }
    if "`c(os)'" == "Windows" local d = subinstr(`"`d'"', "\", "/", .)
    return local `w' `"`d'"'
    if "`w'" == "personal" local personal `"`d'"'
}
mata: st_local("there", strofreal(direxists(st_local("personal"))))
if `there' == 0 & `"`personal'"' != "" {
    local p = cond(substr(`"`personal'"', 1, 1) == "/", "/", "")
    tokenize `"`personal'"', parse("/")
    while `"`1'"' != "" {
        if `"`1'"' != "/" {
            local p `"`p'`1'"'
            if substr(`"`1'"', -1, 1) != ":" capture mkdir `"`p'"'      // C: is a drive, not a folder
            local p `"`p'/"'
        }
        macro shift
    }
    mata: st_local("there", strofreal(direxists(st_local("personal"))))
    if `there' dis as txt `"(the personal folder of Stata was missing; it is created: `personal')"'
}
return scalar exists = `there'
end
