/* Mathematics Magazine, problem 1684 */

/* Let S = {0,1}^n.  Regard two words in S as equivalent if they are reverses, complements, or reverse complements.
Count the number of equivalence classes containing no palindromes. */

/* First count total number of equivalence classes, with or without palindromes. */
/* Using Polya enumeration theory, formula is 
(2^n + 2^ceiling(n/2) + 0 + [n even] 2^(n/2)) / 4 = 2^(n-2) + 2^(floor(n/2)-1). */
/* www.research.att.com/projects/OEIS?Anum=A005418 */

%macro t(n);
proc clp allsolns out=t&n;
   var (X1-X&n) = [0,1];
   /* W <= reverse(W) */
   lincon 0
   %do i = 1 %to &n;
      + %eval(2**(&n-&i))*X&i - %eval(2**(&n-&i))*X%eval(&n+1-&i)
   %end;
   <= 0;
   /* W <= complement(W) */
   lincon 0
   %do i = 1 %to &n;
      + %eval(2**(&n-&i))*X&i - %eval(2**(&n-&i)) + %eval(2**(&n-&i))*X&i
   %end;
   <= 0;
   /* W <= reversecomplement(W) */
   lincon 0
   %do i = 1 %to &n;
      + %eval(2**(&n-&i))*X&i - %eval(2**(&n-&i)) + %eval(2**(&n-&i))*X%eval(&n+1-&i)
   %end;
   <= 0;
run;
%mend t;


%t(1)
/* CLP returns 1 solution in 0.07 seconds (12/03/03). */

%t(2)
/* CLP returns 2 solutions in 0.03 seconds (12/03/03). */

%t(3)
/* CLP returns 3 solutions in 0.03 seconds (12/03/03). */

%t(4)
/* CLP returns 6 solutions in 0.04 seconds (12/03/03). */

%t(5)
/* CLP returns 10 solutions in 0.04 seconds (12/03/03). */

%t(6)
/* CLP returns 20 solutions in 0.04 seconds (12/03/03). */

%t(7)
/* CLP returns 36 solutions in 0.06 seconds (12/03/03). */

%t(8)
/* CLP returns 72 solutions in 0.06 seconds (12/03/03). */

%t(9)
/* CLP returns 136 solutions in 0.09 seconds (12/03/03). */

%t(10)
/* CLP returns 272 solutions in 0.12 seconds (12/03/03). */


/* Now count equivalence classes for palindromes. */
/* Using Polya enumeration theory, formula is 
(2^ceiling(n/2) + 2^ceiling(n/2) + 0 + 0) / 4 = 2^(ceiling(n/2)-1). */
/* www.research.att.com/projects/OEIS?Anum=A016116 */

%macro p(n);
proc clp allsolns out=p&n;
   var (X1-X&n) = [0,1];
   /* W <= reverse(W) */
   lincon 0
   %do i = 1 %to &n;
      + %eval(2**(&n-&i))*X&i - %eval(2**(&n-&i))*X%eval(&n+1-&i)
   %end;
   <= 0;
   /* W <= complement(W) */
   lincon 0
   %do i = 1 %to &n;
      + %eval(2**(&n-&i))*X&i - %eval(2**(&n-&i)) + %eval(2**(&n-&i))*X&i
   %end;
   <= 0;
   /* W <= reversecomplement(W) */
   lincon 0
   %do i = 1 %to &n;
      + %eval(2**(&n-&i))*X&i - %eval(2**(&n-&i)) + %eval(2**(&n-&i))*X%eval(&n+1-&i)
   %end;
   <= 0;
   /* palindrome */
   %do i = 1 %to &n;
      lincon X&i = X%eval(&n+1-&i);
   %end;
run;
%mend p;


%p(1)
/* CLP returns 1 solution in 0.03 seconds (12/03/03). */

%p(2)
/* CLP returns 1 solutions in 0.03 seconds (12/03/03). */

%p(3)
/* CLP returns 2 solutions in 0.04 seconds (12/03/03). */

%p(4)
/* CLP returns 2 solutions in 0.03 seconds (12/03/03). */

%p(5)
/* CLP returns 4 solutions in 0.04 seconds (12/03/03). */

%p(6)
/* CLP returns 4 solutions in 0.04 seconds (12/03/03). */

%p(7)
/* CLP returns 8 solutions in 0.04 seconds (12/03/03). */

%p(8)
/* CLP returns 8 solutions in 0.06 seconds (12/03/03). */

%p(9)
/* CLP returns 16 solutions in 0.06 seconds (12/03/03). */

%p(10)
/* CLP returns 16 solutions in 0.06 seconds (12/03/03). */


/* difference t(n) - p(n) = 2^(n-2) + 2^(floor(n/2)-1) - 2^(ceiling(n/2)-1) 
yields 0, 1, 1, 4, 6, 16, 28, 64, 120, 256 */ 
/* www.research.att.com/projects/OEIS?Anum=A007179 */


/* twice the difference 2(t(n) - p(n)) = 2^(n-1) + 2^floor(n/2) - 2^ceiling(n/2) 
yields 0, 2, 2, 8, 12, 32, 56, 128, 240, 128 */
/* www.research.att.com/projects/OEIS?Anum=A014236 */
