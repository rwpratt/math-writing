%let nmin = 0;
%let nmax = 20;
proc optmodel printlevel=0;
   num n;

   var X {1..3} >= 0 <= 4*n integer;
   con TriangleCon {i in 1..3}:
      sum {j in 1..3} X[j] <= 6*X[i];
   con SumCon:
      sum {j in 1..3} X[j] <= 6*n;

   set NSET = &nmin...&nmax;
   num a         {NSET};
   str solstatus {NSET};
   num soltime   {NSET};

   /*co*/for {nn in NSET} do;
      n = nn;
      put n=;
      solve with clp / findallsolns;
/*      solve noobj with milp / maxpoolsols=(2^31-1) soltype=best;*/
/*      for {s in 1.._NSOL_} print {j in 1..3} X[j].sol[s];*/
      create data solutions from [s]=(1.._NSOL_) {j in 1..3} <col('X'||j)=X[j].sol[s]>;
      a[n] = _NSOL_;
      solstatus[n] = _solution_status_;
      soltime[n] = _OROPTMODEL_num_['SOLUTION_TIME'];
      create data summary from [n] a b=((6*n+1)*(3*n^2+n+2)/2) solstatus soltime;
      submit;
         data _null_;
            set summary;
            file 'summary_cmj1148.txt';
            put n a b solstatus soltime;
         run;
      endsubmit;
   end;
   print a;
   create data solution from [n] a;
quit;

/*data _null_;*/
/*   set solution;*/
/*   put a @;*/
/*run;*/
/**/
/*data solutions;*/
/*   set solutions;*/
/*   sum = sum(of X:);*/
/*run;*/
/**/
/*proc freq data=solutions;*/
/*   tables sum / out=freqout;*/
/*run;*/
