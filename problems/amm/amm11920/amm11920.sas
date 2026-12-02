proc optmodel;
   num kmax = 10;
   num nmax = 10;

   num f {k in 1..kmax, n in 0..2*nmax+1} = if n in {0,1} then n else k * f[k,n-1] + f[k,n-2];
   num s {k in 1..kmax, n in 0..nmax} = sum {i in 0..n} comb(2*n+1,i) * f[k,2*n+1-2*i];
   num s2 {k in 1..kmax, n in 0..nmax} = (k^2+4)^n;

   print f;
   print s;
   print s2;
quit;
