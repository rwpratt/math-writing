/* Mathematics Magazine, problem 931 */

/* In a list of n statements, the rth statement is: 
   "The number of false statements in this list is greater than r.",
   r = 1, 2, ..., n.  Determine the truth value of each statement. */

/* If n is even, then there is no solution.
   If n is odd, then the first floor(n/2) statements are true, and the last
   ceiling(n/2) statements are false.

   The two key observations are:

   1. If statement r is true, then statements 1, 2, ..., r are all true.
   2. If statement r is false, then statements r, r + 1, ..., n are all false.

   Suppose that all n statements are false.  Then the falsity of statement 1 implies that
   the number of false statements is not greater than 1, hence is exactly 1, a 
   contradiction unless n = 1.

   So suppose some statement is true, and let s be the index of the last true statement.
   Note that s < n since statement n is trivially false.  By observations 1 and 2 and the 
   choice of s, the first s statements are true and the last n - s statements are false.  
   But since statement s is true and statement s + 1 is false, the number of false 
   statements is both greater than s and not greater than s + 1, hence is exactly s + 1.
   So n - s = s + 1, which implies that n = 2 s + 1, an odd number. */

%macro prob931(n);
proc clp allsolns out=out&n;
   var (X1-X&n) = [0,1];
   var NUMFALSE = [0,&n];
   lincon NUMFALSE = &n
   %do r=1 %to &n;
      - X&r
   %end;
   ;
   %do r=1 %to &n;
      reify X&r: (NUMFALSE > &r);
   %end;
run;
%put &_ORCLP_;
proc print data=out&n;
run;
%mend prob931;

%prob931(1)
%prob931(2)
%prob931(3)
%prob931(4)
%prob931(5)
%prob931(6)
%prob931(7)
%prob931(8)
%prob931(9)
%prob931(10)


/* Two-Year College Mathematics Journal, problem 167 */

/* For each k <= n, the kth statement in a list of n statements is:
(a) "The number of false statements in this list is less than k."
(b) "The number of false statements in this list does not exceed k."
(c) "The number of false statements in this list is equal to k."
In each case determine the possible truth values of the n statements. */

/* For part (a), there are n + 1 solutions.

The two key observations are:

1. If statement k is false, then statements 1, 2, ..., k are all false.
2. If statement k is true, then statements k, k + 1, ..., n are all true.

Hence all possible truth assignments must be of the form F...FT...T
(first f statements are false and last n - f statements are true).
If f = 0, then all statements are true, which is consistent.
Now choose any f in {1, ..., n}.  Statements 1 through f are false,
and statements f + 1 through n are true, so the number of false statements
is both at least f and less than f + 1, hence is equal to f, which is consistent.
*/

%macro prob167a(n);
proc clp allsolns out=out&n;
   var (X1-X&n) = [0,1];
   var NUMFALSE = [0,&n];
   lincon NUMFALSE = &n
   %do k = 1 %to &n;
      - X&k
   %end;
   ;
   %do k = 1 %to &n;
      reify X&k: (NUMFALSE < &k);
   %end;
run;
%put &_ORCLP_;
proc print data=out&n;
run;
%mend prob167a;

%prob167a(1)
%prob167a(2)
%prob167a(3)
%prob167a(4)
%prob167a(5)
%prob167a(6)
%prob167a(7)
%prob167a(8)
%prob167a(9)
%prob167a(10)

/* For part (b), all statements must be true.

As in part (a), all possible truth assignments must be of the form 
F...FT...T (first f statements are false and last n - f statements are true).
If f = 0, then all statements are true, which is consistent.
Now choose any f in {1, ..., n}.  Statements 1 through f are false,
and statements f + 1 through n are true, so the number of false statements
is both greater than f and at most f + 1, hence is equal to f + 1, a contradiction.
*/

%macro prob167b(n);
proc clp allsolns out=out&n;
   var (X1-X&n) = [0,1];
   var NUMFALSE = [0,&n];
   lincon NUMFALSE = &n
   %do k = 1 %to &n;
      - X&k
   %end;
   ;
   %do k = 1 %to &n;
      reify X&k: (NUMFALSE <= &k);
   %end;
run;
%put &_ORCLP_;
proc print data=out&n;
run;
%mend prob167b;

%prob167b(1)
%prob167b(2)
%prob167b(3)
%prob167b(4)
%prob167b(5)
%prob167b(6)
%prob167b(7)
%prob167b(8)
%prob167b(9)
%prob167b(10)

/* For part (c), statement n - 1 is true and all others are false.

Since the statements are mutually exclusive, at most one can be true,
so at least n - 1 are false, so the first n - 2 are false.
If statement n is true, then exactly n statements are false, contradicting
statement n, which must therefore be false.  If statement n - 1 is also false,
then all n statements are false, contradicting statement n, so statement n - 1
must be true.  It is clear that this assignement is consistent.
*/

%macro prob167c(n);
proc clp allsolns out=out&n;
   var (X1-X&n) = [0,1];
   var NUMFALSE = [0,&n];
   lincon NUMFALSE = &n
   %do k = 1 %to &n;
      - X&k
   %end;
   ;
   %do k = 1 %to &n;
      reify X&k: (NUMFALSE = &k);
   %end;
run;
%put &_ORCLP_;
proc print data=out&n;
run;
%mend prob167c;

%prob167c(1)
%prob167c(2)
%prob167c(3)
%prob167c(4)
%prob167c(5)
%prob167c(6)
%prob167c(7)
%prob167c(8)
%prob167c(9)
%prob167c(10)
