proc optmodel printlevel=0;
   num nmax = 5;
   num kmax = 5;
   set NSET = 1..nmax;
   set KSET = 1..kmax;
   num n;
   num k;
   var X {1..n} >= 1 <= 2*k integer;
   var Q {1..n} >= 0 <= k integer;
   var R {1..n} binary;
   con Division {i in 1..n}:
      X[i] = 2*Q[i] + R[i];

   /* no two odd adjacent */
   con NoAdjacentOdd {i in 1..n-1}:
      R[i] + R[i+1] ne 2;

   num a {NSET, KSET};
   do n = NSET;
      do k = KSET;
         put n= k=;
         solve with clp / findallsolns;
         a[n,k] = _NSOL_;
      end;
   end;
   num f {i in 0..nmax+3} = (if i <= 1 then i else f[i-2] + f[i-1]);
   num b {nn in NSET, kk in KSET} = f[nn+2] * kk^nn;
   print a b;
quit;
