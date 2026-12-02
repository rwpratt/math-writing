%let nmin = 0;
%let nmax = 2;
proc optmodel printlevel=0;
   num n;

   var X {1..3} >= 0 <= n integer;
   con TriangleCon {i in 1..3}:
      sum {j in 1..3} X[j] - 2*X[i] >= 0;
   con SumCon:
      sum {j in 1..3} X[j] <= 2*n;

   set NSET = &nmin...&nmax;
   num a         {NSET};
   str solstatus {NSET};
   num soltime   {NSET};

   /*co*/for {nn in NSET} do;
      n = nn;
      put n=;
/*      expand;*/
      solve with clp / findallsolns;
      for {s in 1.._NSOL_} print {j in 1..3} X[j].sol[s];
      a[n] = _NSOL_;
      solstatus[n] = _solution_status_;
      soltime[n] = _OROPTMODEL_num_['SOLUTION_TIME'];
      create data summary from [n] a b=((n+1)*(n^2+2*n+3)/3) solstatus soltime;
      submit;
         data _null_;
            set summary;
            file 'summary_mm2013.txt';
            put n a b solstatus soltime;
         run;
      endsubmit;
   end;
   print a;
   create data solution from [n] a;
quit;

data _null_;
   set solution;
   put a @;
run;

proc sgplot data=summary;
   scatter x=n y=a;
run;

proc sgplot data=summary;
   scatter x=n y=soltime;
run;
