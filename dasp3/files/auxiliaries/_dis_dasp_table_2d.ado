*! _dis_dasp_table_2d: the table of the results of dipov and dineq (DASP 3.10), drawn by _dasp_tab, and the test of the difference
capture program drop _dis_dasp_table_2d
program define _dis_dasp_table_2d, rclass
version 15
syntax namelist(min=1) [, DF(string) LEVEL(string) CONF(string) hgroup(string) dec1(int 4) dec2(int 4) pop(int 1) gro(int 1) FILE1(string) FILE2(string) test(string) index(string) *]
preserve
if (`"`file1'"' != "" & `"`file1'"' != `"`file2'"') qui _dasp_use "`file1'"
if "`level'" == "" local level 95
_dasp_tabest `namelist', kind(two) df(`df') level(`level') conf(`conf') hgroup(`hgroup') dec1(`dec1') dec2(`dec2') pop(`pop') gro(`gro') popm(_mss_pop)
local slevel = 100-`level'
local dif  = el(_ms_pop, 1, 5)
local sdif = el(_ms_pop, 1, 6)
#delimit ;
if ("`test'" ~= "") {;
       local _ft = cond(max(abs(`dif'), `sdif') >= 1000, "%14.2f", "%10.6f");
       local name1 = upper("D2_`index'");
       local name2 = upper("D1_`index'");

        local t  = (`dif'-`test')/`sdif';
        local se = `sdif';

        local p = tprob(`df',`t');
        if `t' < 0 { ;
                local pl = `p'/2;
                local pr = 1 - `pl';
        };
        else {;
                local pr = `p'/2;
                local pl = 1 - `pr';
        };

/*
        return scalar pvl= `pl';
        return scalar pvu= `pr';
    */    
	     di in smcl in gr "{dup 81:=}";
	    di as txt _col(2) "Statistical Inferences  "  ;
		 di in smcl in gr "{hline 9}{hline 72}";
		 
        di as txt _col(2) "- The statistic" _col(44) " = (" as res /// 
                abbrev(`"`name1'"',16) as txt ///
                " - " as res abbrev(`"`name2')"',16)  ;   
						 
                dis  _col(2) as txt  "- The estimate   (ma)       " as res _col(44) " =" `_ft'  `dif'  ; 
				dis  _col(2) as txt  "- The test value (m0)       " as res _col(44) " =" `_ft'  `test'  ; 
				dis  _col(2) as txt  "- The STE             " as res _col(44) " =" `_ft'  `sdif'  ; 
				dis  _col(2) as txt  "- The t-student -(ma-m0)/ste- of the test" as res _col(44)" =  "%10.4f  `t' ;
			    dis  _col(2) as txt  "- The degree of freedom " as res _col(44)" =  "%10.0f  `df' ;



/* Display Ho. */

 di in smcl in gr "{hline 9}{hline 72}";
        di  as txt "  Results of the three potential tests with a significance level of `slevel'% :";
di in smcl in gr "{hline 9}{hline 72}";

    di;

/* Display Ha. */

        local tt : di %8.4f `t';
        local p1 : di %6.4f `pr';
        local p2 : di %6.4f `p';
        local p3 : di %6.4f `pl';

		        _ttest center2 " H0: est.(diff) <= `test'"  /*
        */             " H0: est.(diff) == `test'" /*
        */             " H0: est.(diff) >= `test'";

		
				        _ttest center2 " Against"  /*
        */                     " Against"  /*
        */                     " Against" ;

        
        _ttest center2 " H1: est.(diff) >  `test'"  /*
        */             " H1: est.(diff) != `test'" /*
        */             " H1: est.(diff) <  `test'";


   di;
        _ttest center2 "Pr(T > t) = @`p1'@"   /*
        */             "Pr(|T| > |t|) = @`p2'@" /*
        */             "Pr(T < t) = @`p3'@";
		
		          forvalues i=1/3{;
                 if (`slevel'/100 < `p`i'') {;
                 local dec`i' = "H0 is not rejected."; 
                 };
                 else {;
                 local dec`i' = "  H0 is rejected. ";
                 };
                 };
                 
        _ttest center2 " `dec1'"  /*
        */             " `dec2'" /*
                */             " `dec3'"  /*
        */ ;            


   di in smcl in gr "{dup 81:=}";
 };
end;
