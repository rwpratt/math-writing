proc optmodel;
   num nmax = 10;
   set NSET = 2..nmax;
   num n;

   var A {1..n};
   con ZeroSum:
      sum {j in 1..n} A[j] = 0;
   min Ratio = (sum {j in 1..n} A[j]^2)^3 / (sum {j in 1..n} A[j]^3)^2;

   num opt {NSET};
   do n = NSET;
      put n=;
      solve with NLP / ms;
      print A;
      opt[n] = _OBJ_.sol;
   end;
   print opt;
quit;
