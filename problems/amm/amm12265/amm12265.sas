proc optmodel;
   set KSET = 1..10;
   set NSET = 0..10;
   num a {k in KSET, n in NSET} = if n in {0,1} then 1 else a[k,n-1] + (k-n)^2 * a[k,n-2];
   print a;
quit;
