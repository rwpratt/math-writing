/* Mathematics Magazine, problem 1633 */

/* Let a(n,k) = the number of palindromic ordered partitions of n into k parts. */
/* It turns out that sum [k = 1 to n] a(n,k) = 2^floor(n / 2). */

%macro a(n,k);
proc clp allsolns out=out_&n._&k;
    var (X1-X&k) = [1,&n];
    /* sum_i X(i) = n */
    lincon 0
	%do i = 1 %to &k;
       + X&i
	%end;
    = &n;  
    /* X(i) = X(k + 1 -i) for i = 1 to floor(k / 2) */
	%do i = 1 %to &k / 2;
       lincon X&i = X%eval(&k + 1 - &i);
	%end;
run;
%mend a;

%a(2,1)
/* CLP returns 1 solution in 0.01 seconds (03/13/03). */
%a(2,2)
/* CLP returns 1 solution in 0.01 seconds (03/13/03). */

%a(3,1)
/* CLP returns 1 solution in 0.01 seconds (03/13/03). */
%a(3,2)
/* CLP returns 0 solutions in 0.01 seconds (03/13/03). */
%a(3,3)
/* CLP returns 1 solution in 0.01 seconds (03/13/03). */

%a(4,1)
/* CLP returns 1 solution in 0.01 seconds (03/13/03). */
%a(4,2)
/* CLP returns 1 solution in 0.01 seconds (03/13/03). */
%a(4,3)
/* CLP returns 1 solution in 0.01 seconds (03/13/03). */
%a(4,4)
/* CLP returns 1 solution in 0.01 seconds (03/13/03). */

%a(5,1)
/* CLP returns 1 solution in 0.01 seconds (03/13/03). */
%a(5,2)
/* CLP returns 0 solutions in 0.01 seconds (03/13/03). */
%a(5,3)
/* CLP returns 2 solutions in 0.01 seconds (03/13/03). */
%a(5,4)
/* CLP returns 0 solutions in 0.01 seconds (03/13/03). */
%a(5,5)
/* CLP returns 1 solution in 0.01 seconds (03/13/03). */

%a(6,1)
/* CLP returns 1 solution in 0.01 seconds (03/13/03). */
%a(6,2)
/* CLP returns 1 solution in 0.01 seconds (03/13/03). */
%a(6,3)
/* CLP returns 2 solutions in 0.03 seconds (03/13/03). */
%a(6,4)
/* CLP returns 2 solutions in 0.01 seconds (03/13/03). */
%a(6,5)
/* CLP returns 1 solution in 0.01 seconds (03/13/03). */
%a(6,6)
/* CLP returns 1 solution in 0.01 seconds (03/13/03). */

%a(7,1)
/* CLP returns 1 solution in 0.01 seconds (03/13/03). */
%a(7,2)
/* CLP returns 0 solutions in 0.01 seconds (03/13/03). */
%a(7,3)
/* CLP returns 3 solutions in 0.01 seconds (03/13/03). */
%a(7,4)
/* CLP returns 0 solutions in 0.01 seconds (03/13/03). */
%a(7,5)
/* CLP returns 3 solutions in 0.01 seconds (03/13/03). */
%a(7,6)
/* CLP returns 0 solutions in 0.01 seconds (03/13/03). */
%a(7,7)
/* CLP returns 1 solution in 0.01 seconds (03/13/03). */

%a(8,1)
/* CLP returns 1 solution in 0.01 seconds (03/13/03). */
%a(8,2)
/* CLP returns 1 solution in 0.01 seconds (03/13/03). */
%a(8,3)
/* CLP returns 3 solutions in 0.01 seconds (03/13/03). */
%a(8,4)
/* CLP returns 3 solutions in 0.01 seconds (03/13/03). */
%a(8,5)
/* CLP returns 3 solutions in 0.01 seconds (03/13/03). */
%a(8,6)
/* CLP returns 3 solutions in 0.03 seconds (03/13/03). */
%a(8,7)
/* CLP returns 1 solution in 0.01 seconds (03/13/03). */
%a(8,8)
/* CLP returns 1 solution in 0.01 seconds (03/13/03). */

%a(9,1)
/* CLP returns 1 solution in 0.01 seconds (03/13/03). */
%a(9,2)
/* CLP returns 0 solution in 0.01 seconds (03/13/03). */
%a(9,3)
/* CLP returns 4 solutions in 0.03 seconds (03/13/03). */
%a(9,4)
/* CLP returns 0 solutions in 0.01 seconds (03/13/03). */
%a(9,5)
/* CLP returns 6 solutions in 0.03 seconds (03/13/03). */
%a(9,6)
/* CLP returns 0 solutions in 0.01 seconds (03/13/03). */
%a(9,7)
/* CLP returns 4 solutions in 0.03 seconds (03/13/03). */
%a(9,8)
/* CLP returns 0 solutions in 0.03 seconds (03/13/03). */
%a(9,9)
/* CLP returns 1 solution in 0.01 seconds (03/13/03). */
