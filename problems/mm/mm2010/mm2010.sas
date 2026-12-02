/* Mathematics Magazine Problem 2010 (Dec. 2016) */
/* Compute the expected value of N 2^N, where random variable N is the 
   number of cycles in a k-permutation chosen uniformly from among all k!. */

proc optmodel;
   num kmax = 9;
   set KSET = 0..kmax;

   /* (unsigned) Stirling number of first kind =
      number of permutations of k-set with n cycles */
   num s {k in KSET, n in KSET} = 
      if k < n then 0
      else if n = 0 then (k = 0) 
      else s[k-1,n-1] + (k-1)*s[k-1,n];
   print s;

   num a {k in KSET} = (1/fact(k)) * sum {n in 1..k} s[k,n] * n * 2^n;
   num h {k in 1..kmax+1} = (if k = 1 then 1 else h[k-1]+1/k);
   num b {k in KSET} = 2*(k+1)*(h[k+1]-1);
   print a b;
quit;
