

#delimit ;
capture program drop dipola;
program define dipola, eclass;
version 9.2;
_dasp_h1 `0';
syntax  namelist(min=2 max=2) [, FILE1(string) FILE2(string) 
HSize1(string) HSize2(string)
COND1(string)  COND2(string)  
CONF(string) LEVEL(real 95) DEC(int 6)
INDEX(string)  TEST(string)
 INISAVE(string) *
ALpha(real 0.5)  BAND(string)

];



 if "`index'" == ""  local index = "der" ;
 if (!inlist("`index'", "der", "fw")) {;
  di as err "index(`index') is not an index of dipola: write der or fw";
  exit 198;
 };
 if (`alpha' < 0) {;
  di as err "alpha(`alpha'): the parameter alpha is a number, 0 or more";
  exit 198;
 };
 if ("`inisave'" ~="") {;
  qui asdbsave_di_dasp `0' diabox(dipola);
  };


  
  
  
if "`index'" == "der"  {;;
dipolder   `0' ;
};


if "`index'" == "fw" {;
dipolfw   `0';
};
if ("`index'" == "der") ereturn scalar alpha = `alpha';
ereturn local cmdline `"dipola `0'"';




end;