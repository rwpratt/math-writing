proc optmodel;
   num nmax = 4;
   num n;
   num m = 0;
   var X {0..n} integer <= m;
   var IsUp {1..n} binary;
   con Initial:
      X[0] = 0;
   con Transition {k in 1..n}:
      X[k] = X[k-1] + 1 * IsUp[k] - 2 * (1 - IsUp[k]);

   set NSET = 1..nmax;
   num a {NSET};
   do n = NSET;
      put n=;
      solve with clp / findallsolns;
      a[n] = _NSOL_;
      put a[n]=;
      for {s in 1.._NSOL_} print {k in 0..n} X[k].sol[s] {k in 1..n} IsUp[k].sol[s];
   end;
   print a;
   for {nn in NSET} put (a[nn]||',') @;
   put;
quit;
