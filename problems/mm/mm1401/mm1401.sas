/* Mathematics Magazine, problem 1401 */

/* Determine the number of permutations p of 1, 2, ..., 2n with 
   the property that |p(i+1) - p(i)| = n for some i, 
   1 <= i <= 2n - 1.  Express your answer in the form 
   sum [k = 1 to n] A_k. */
/* Using the principle of inclusion-exclusion, we find that there
   are sum [k = 1 to n] (-1)^k binom(n,k) 2^k (2n - k)! such
   permutations. */
/* The first few values are 2, 16, 480, 26496, 2365440. */

%macro prob1401(n);
proc clp allsolns out=out&n;
    var (P1-P%eval(2*&n)) = [1,%eval(2*&n)];
    alldiff(P1-P%eval(2*&n));
	/* Xi = 1 if P(i+1) - P(i) = n, 0 otherwise */
    var (X1-X%eval(2*&n-1)) = [0,1];
	/* Yi = 1 if P(i) - P(i+1) = n, 0 otherwise */
    var (Y1-Y%eval(2*&n-1)) = [0,1];
	%do i = 1 %to 2*&n - 1;
       reify X&i: (P%eval(&i+1) - P&i = &n);
       reify Y&i: (P&i - P%eval(&i+1) = &n);
	%end;
	lincon 0
	%do i = 1 %to 2*&n - 1;
       + X&i + Y&i
    %end;
	>= 1;
run;
%put &_ORCLP_;
%mend prob1401;

%prob1401(1)
/* CLP returns 2 solutions in 0.04 seconds (04/08/04). */

%prob1401(2)
/* CLP returns 16 solutions in 0.06 seconds (04/08/04). */

%prob1401(3)
/* CLP returns 480 solutions in 0.98 seconds (04/08/04). */

%prob1401(4)
/* CLP returns 26496 solutions in 1:04.36 (04/08/04). */
