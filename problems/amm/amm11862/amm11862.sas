/* https://oeis.org/A178756 */

proc optmodel;
   num nmax = 10;
   num kmax = 10;
   set NSET = 1..nmax;
   set KSET = 1..kmax;
   num a {n in NSET, k in KSET} = 
      sum {i in 0..k} (-1)^i * comb(k,i) * (if k*n-i*n >= k+1 then comb(k*n-i*n,k+1));
   print a;
   num b {n in NSET, k in KSET} = (if n >= 2 then comb(n,2))*k*n^(k-1);
   print b;
   print {n in NSET, k in KSET} (a[n,k] - b[n,k]);
quit;
