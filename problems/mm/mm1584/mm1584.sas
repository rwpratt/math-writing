 /***************************************************************
  *  REFERENCE: Mathematics Magazine, Vol. 72, No. 5 (Dec. 1999)
  *             Problem 1584
  *             www.research.att.com/projects/OEIS?Anum=A008795
  ****************************************************************/

/* Let n be a positive integer, and let delta_n be the set of
   ordered triples of positive integers which are the side lengths
   of a nondegenerate triangle of perimeter n.  Show that the
   cardinality of delta_n is a triangular number. */

/* In fact the cardinality is binom((n + 1) / 2, 2) if n is odd,
   binom(n / 2 - 1, 2) if n is even. */

OPTIONS NODATE NOSTIMER LS=78 PS=66;

%macro triangles(n);
proc clp allsolns out=out&n;
    var (A B C) = [1,%eval(&n-2)];
    lincon A + B + C = &n;
    lincon A < B + C, B < A + C, C < A + B;
run;
%put &_ORCLP_;
%mend triangles;

%triangles(1)
/* CLP detects infeasibility in 0.00 seconds (07/12/04). */

%triangles(2)
/* CLP detects infeasibility in 0.01 seconds (07/12/04). */

%triangles(3)
/* CLP returns 1 solution in 0.01 seconds (07/12/04). */

%triangles(4)
/* CLP detects infeasibility in 0.01 seconds (07/12/04). */

%triangles(5)
/* CLP returns 3 solutions in 0.01 seconds (07/12/04). */

%triangles(6)
/* CLP returns 1 solution in 0.01 seconds (07/12/04). */

%triangles(7)
/* CLP returns 6 solutions in 0.01 seconds (07/12/04). */

%triangles(8)
/* CLP returns 3 solution in 0.03 seconds (07/12/04). */

%triangles(9)
/* CLP returns 10 solutions in 0.01 seconds (07/12/04). */

%triangles(10)
/* CLP returns 6 solutions in 0.06 seconds (07/12/04). */

%triangles(11)
/* CLP returns 15 solutions in 0.03 seconds (07/12/04). */

%triangles(12)
/* CLP returns 10 solutions in 0.03 seconds (07/12/04). */

%triangles(13)
/* CLP returns 21 solutions in 0.03 seconds (07/12/04). */

%triangles(14)
/* CLP returns 15 solutions in 0.03 seconds (07/12/04). */

%triangles(15)
/* CLP returns 28 solutions in 0.04 seconds (07/12/04). */

%triangles(16)
/* CLP returns 21 solutions in 0.03 seconds (07/12/04). */

%triangles(17)
/* CLP returns 36 solutions in 0.04 seconds (07/12/04). */

%triangles(18)
/* CLP returns 28 solutions in 0.04 seconds (07/12/04). */

%triangles(19)
/* CLP returns 45 solutions in 0.04 seconds (07/12/04). */

%triangles(20)
/* CLP returns 36 solutions in 0.04 seconds (07/12/04). */
