proc optmodel;
   num n = 10;
   set NSET = 1..n;
   num a {i in NSET} = (if i = 1 then 3 else (a[i-1]^2+1)/2);
   num s {i in NSET} = sum {j in 1..i} (1/(1+a[j]));
   print a s; 
quit;
