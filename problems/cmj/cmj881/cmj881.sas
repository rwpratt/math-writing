proc optmodel;
   set NSET = 0..10;
   num a {n in NSET} = sum {k in 0..n-1} comb(2*k,k);
   num pi = constant('PI');
   num b {n in NSET} = sum {i in 1..n} (2*sin(2*i*pi/3)/sqrt(3))*comb(2*n,n+i);
   print a b;
quit;
