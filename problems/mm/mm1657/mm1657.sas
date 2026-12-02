/* Mathematics Magazine, problem 1657 */

/* Let f(j) denote the jth Fibonacci number: f(0) = 0, f(1) = 1, f(j) = f(j-1) + f(j-2).
Express n as sum [j = 1 to k] a(j) * f(j) for some k, where each a(j) is 1 or 2. */


%macro prob(n);
data fib&n;
   array A{&n};
   A(1) = 1;
   if &n >= 2 then A(2) = 1;
   do i = 3 to &n;
      A(i) = A(i-1) + A(i-2);
   end;
   drop i;
run;
data in&n;
   set fib&n;
   _TYPE_ = 'eq';
   _RHS_ = &n;
run;
proc clp allsolns data=in&n out=out&n;
   var (A1-A&n) = [0,2];
   /* A(j) = 0 implies A(j + 1) = 0 */
   %do j = 1 %to &n - 1;
      lincon A%eval(&j + 1) <= 2 * A&j;
   %end;
run;
%mend prob;


%prob(1)
/* CLP returns 1 solution in 0.01 seconds (09/08/03). */

%prob(2)
/* CLP returns 2 solutions in 0.01 seconds (09/08/03). */

%prob(3)
/* CLP returns 2 solutions in 0.01 seconds (09/08/03). */

%prob(4)
/* CLP returns 2 solutions in 0.01 seconds (09/08/03). */

%prob(5)
/* CLP returns 2 solutions in 0.01 seconds (09/08/03). */

%prob(6)
/* CLP returns 2 solutions in 0.01 seconds (09/08/03). */

%prob(7)
/* CLP returns 3 solutions in 0.01 seconds (09/08/03). */

%prob(8)
/* CLP returns 3 solutions in 0.01 seconds (09/08/03). */

%prob(9)
/* CLP returns 2 solutions in 0.01 seconds (09/08/03). */

%prob(10)
/* CLP returns 3 solutions in 0.01 seconds (09/08/03). */

%prob(11)
/* CLP returns 3 solutions in 0.01 seconds (09/08/03). */

%prob(12)
/* CLP returns 3 solutions in 0.03 seconds (09/08/03). */

%prob(13)
/* CLP returns 4 solutions in 0.03 seconds (09/08/03). */

%prob(14)
/* CLP returns 3 solutions in 0.03 seconds (09/08/03). */

%prob(15)
/* CLP returns 3 solutions in 0.03 seconds (09/08/03). */

%prob(16)
/* CLP returns 3 solutions in 0.03 seconds (09/08/03). */

%prob(17)
/* CLP returns 3 solutions in 0.03 seconds (09/08/03). */

%prob(18)
/* CLP returns 4 solutions in 0.03 seconds (09/08/03). */

%prob(19)
/* CLP returns 3 solutions in 0.03 seconds (09/08/03). */

%prob(20)
/* CLP returns 4 solutions in 0.03 seconds (09/08/03). */


%prob(100)
/* CLP returns 8 solutions in 0.53 seconds (09/08/03). */
