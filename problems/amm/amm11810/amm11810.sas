proc optmodel;
   num zeta3 = 1.2020569031595942853997;
   num nmax = 10^4;
   num h {n in 1..nmax} = sum {k in 1..n} (1/k);
   num a {n in 1..nmax} = h[n] * sum {k in n+1..nmax} (1/k^3);
/*   num a {n in 1..nmax} = h[n] * (zeta3 - sum {k in 1..n} (1/k^3));*/
   num s {n in 1..nmax} = sum {k in 1..n} a[k];
/*   print h a s;*/
   print s[nmax];
   print (2*zeta3 - constant('PI')^2/6);
quit;
