proc optmodel printlevel=0;
   num n, k;

   var X {1..2*n} >= 1 <= 2*n integer;
   var R {1..n} binary;
   con Alldiff:
      alldiff(X);
   con Reify {i in 1..n}:
      reify(R[i], X[i] > X[i+n]);
   con Cardinality:
      sum {i in 1..n} R[i] = k;

   set NSET = 1..6;
   set KSET = 0..n;
   num a {NSET, KSET};
   num soltime {NSET, KSET};
   str solstatus {NSET, KSET};
   do n = NSET;
      do k = KSET;
         put n= k=;
         solve with clp / findallsolns;
         a[n,k] = _NSOL_;
         soltime[n,k] = _OROPTMODEL_NUM_['SOLUTION_TIME'];
         solstatus[n,k] = _solution_status_;
         create data outdata from [n k] a soltime solstatus;
         submit;
            data _null_;
               file 'summary.dat';
               set outdata;
               put n k a soltime solstatus;
            run;
         endsubmit;
      end;
   end;
   print a;
   put a[*];
quit;
