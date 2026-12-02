/* https://oeis.org/A164001 */

proc optmodel printlevel=0;
   num n;

   var X {1..n} binary;
   con No11 {i in 1..n-1}:
      X[i] + X[i+1] <= 1;
   con No000 {i in 1..n-2}:
      (1 - X[i]) + (1 - X[i+1]) + (1 - X[i+2]) <= 2;

   set NSET = 1..20;
   num a {NSET};
   num b {m in NSET} = (if m <= 3 then m+1 else b[m-2] + b[m-3]);
   num soltime {NSET};
   str solstatus {NSET};
   do n = NSET;
      put n=;
      solve with clp / findallsolns;
      a[n] = _NSOL_;
      soltime[n] = _OROPTMODEL_NUM_['SOLUTION_TIME'];
      solstatus[n] = _solution_status_;
      create data outdata from [n] a b soltime solstatus;
      submit;
         data _null_;
            file 'summary.dat';
            set outdata;
            put n a b soltime solstatus;
         run;
      endsubmit;
   end;
   put a[*];
   put b[*];
quit;
