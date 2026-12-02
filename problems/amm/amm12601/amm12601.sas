/* American Mathematical Monthly, Problem 12601 */
/* How many subsets of {1, ..., n} contain exactly one pair {a,b} of distinct elements satisfying n <= a + b <= n + 1? */
/* https://oeis.org/A001629 */
/* Self-convolution of Fibonacci numbers. */
/* Number of binary sequences of length n with exactly one pair of consecutive 1's. - George J. Schaeffer (gschaeff(AT)andrew.cmu.edu), Sep 02 2004 */

proc optmodel printlevel=0;
   num n; /* Change this value to compute for different n */
   set ELEMENTS = 1..n;
   /* Define the pairs <a,b such that n <= a + b <= n + 1 */
   set PAIRS = {a in ELEMENTS, b in ELEMENTS: a < b and n <= a + b <= n + 1};

   /* Decision variables: x[i] = 1 if i is in the subset, 0 otherwise */
   var x{ELEMENTS} binary;

   /* Constraint: Exactly one pair <a,b> is in the subset */
   con PairConstraint:
      sum{<a,b> in PAIRS} x[a] * x[b] = 1;

/*   set NSET = 1..10;*/
   set NSET = {5};
   num a {NSET};
   do n = NSET;
      put n=;
      expand;
      solve noobj with milp linearize / maxpoolsols=1e6 soltype=best;
      a[n] = _NSOL_;
      for {s in 1.._NSOL_} print s x.sol[s];
   end;
   put a[*]=;
   put a[*];
   print a;
quit;
