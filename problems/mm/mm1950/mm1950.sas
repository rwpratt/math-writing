/* if n >= 3, unique optimal solution is A[1] = A[2] = A[3] = 1/3, A[j] = 0 for j > 3 */

proc optmodel;
   num n;
   var A {1..n} >= 0;
   con Nonincreasing {j in 1..n-1}:
      A[j] >= A[j+1];
   con SumToOne:
      sum {j in 1..n} A[j] = 1;
   max Objective = 
      sum {i in 1..n-1, j in i+1..n} A[i]*A[j]*(A[i]+A[j])*(2-A[i]-A[j]);
   cofor {nn in 1..10} do;
      n = nn;
      put n=;
      solve;* with nlp / ms algorithm=as;
      put (8/27)=;
      print A;
   end;
quit;
