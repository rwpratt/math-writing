proc optmodel;
   num nmax = 20;
   set NSET = 1..nmax;
   num a {n in NSET} = 
      sum {k in 0..2*n-1} comb(2*n-1+k,k) * comb(2*n-1,k) * (-1)^k/2^k / (k + 1);
   print a;
quit;
