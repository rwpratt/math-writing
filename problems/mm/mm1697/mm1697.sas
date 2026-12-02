 /***************************************************************
  *  REFERENCE: Mathematics Magazine, Vol. 77, No. 3 (June 2004)
  *             Problem 1697
  *             www.research.att.com/projects/OEIS?Anum=A003319
  ****************************************************************/

/* A permutation pi on [n] = {1, 2, ..., n} is connected if
   for each k, 1 <= k <= n - 1, there is a j, 1 <= j <= k
   with pi(j) > k.  Let a_n denote the number of connected
   permutations on [n].  Show that for n >= 2,
   a_n = sum [k = 1 to n - 1] k (n - k - 1)! a_k. */

OPTIONS NODATE NOSTIMER LS=78 PS=66;

%macro connected(n);
proc clp allsolns out=out&n(keep= X:);
   var (X_1-X_&n) = [1,&n];
   alldiff(X_1-X_&n);
   /* R_k_j = 1 if X_j > k, 0 otherwise */
   %do k = 1 %to &n - 1;
      %do j = 1 %to &k;
         var R_&k._&j = [0,1];
         reify R_&k._&j: (X_&j > &k);
      %end;
   %end;
   /* for each k, sum_j R_k_j >= 1 */
   %do k = 1 %to &n - 1;
      lincon 0
      %do j = 1 %to &k;
         + R_&k._&j
      %end;
      >= 1;
   %end;
run;
%put &_ORCLP_;
%mend connected;

%connected(1)
/* CLP returns 1 solution in 0.01 seconds. */

%connected(2)
/* CLP returns 1 solution in 0.01 seconds. */

%connected(3)
/* CLP returns 3 solutions in 0.01 seconds. */

%connected(4)
/* CLP returns 13 solutions in 0.03 seconds. */

%connected(5)
/* CLP returns 71 solutions in 0.09 seconds. */

%connected(6)
/* CLP returns 461 solutions in 0.42 seconds. */

%connected(7)
/* CLP returns 3447 solutions in 3.09 seconds. */

%connected(8)
/* CLP returns 29093 solutions in 43.46 seconds. */
