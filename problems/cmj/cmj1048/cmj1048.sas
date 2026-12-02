/* The College Mathematics Journal 46 (March 2015), Problem 1048 */
/* minimize sum a_k - prod a_k subject to
   1 <= a_1 <= 1/a_2 <= a_3 <= 1/a_4 <= ... <= a_n^((-1)^(n+1)) */
/* Observation 1: optimal objective appears to be n - 1, attained by a_k = 1 for all k */
/* Observation 2: if a_k = 1 for all k < n, then a_n does not contribute to objective */
/* Observation 3: prod a_k >= 1 if n is odd and <= 1 if n is even (group pairs of consecutive variables) */
/* Observation 4: sum a_k >= n if n is odd since a_{2k} + a_{2k+1} >= a_{2k} + 1/a_{2k} >= 2 */
proc optmodel;
   num n;
   var A {1..n} >= 0;
   min Z = sum {k in 1..n} A[k] - prod {k in 1..n} A[k];
   con A1AtLeastOne:
      A[1] >= 1;
   con Mycon {k in 2..n}:
      A[k-1]^((-1)^k) <= A[k]^((-1)^(k+1));

   set NSET = 1..10;
   num opt {NSET};
   do n = NSET;
      put n=;
/*      for {k in 1..n} A[k] = 1;*/
      solve with NLP / ms;
      opt[n] = Z.sol;
      print A;
   end;
   print opt;
quit;
