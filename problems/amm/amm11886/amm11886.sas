proc optmodel;
   num n;
   var Y {1..n};
   con Convex {k in 1..n-2}:
      -Y[k] + 2 * Y[k+1] - Y[k+2] <= 0;
   con SumZero:
      sum {k in 1..n} Y[k] = 0;
   max Z = sum {k in 1..n} (k*(n+1-k)) * Y[k];
   do n = 3 to 15;
/*      expand;*/
      solve with LP / algorithm=ip crossover=0;
      print _VAR_.name _VAR_.sol;
      print ((n+1)*(n+2)/6);
      print _CON_.name _CON_.dual;
   end;
quit;

proc optmodel;
   num n;
   var Pi {1..n-2} >= 0;
   var Alpha;
   con Y {k in 1..n}:
      (if k-2 in 1..n-2 then -1 * Pi[k-2])
    + (if k-1 in 1..n-2 then  2 * Pi[k-1])
    + (if k   in 1..n-2 then -1 * Pi[k])
    + Alpha = k*(n+1-k);
   min Z = 0;
   do n = 3 to 15;
/*      expand;*/
      solve with LP / algorithm=ip crossover=0;
      print _VAR_.name _VAR_.sol;
      print ((n+1)*(n+2)/6);
      print _CON_.name _CON_.dual;
   end;
quit;
