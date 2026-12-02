/* American Mathematical Monthly Problem 11071 */

/* www.research.att.com/projects/OEIS?Anum=A006013 */

%macro amm(n);
proc clp allsolns out=amm&n;
   %do j = 1 %to &n;
      var X&j = [1,%eval(2*&j)];
   %end;
   %do j = 1 %to &n - 1;
      lincon X&j <= X%eval(&j+1);
   %end;
run;
%put &_ORCLP_;
%mend amm;

%amm(1)
/* CLP returns 2 solutions in 0.09 seconds (03/03/04). */

%amm(2)
/* CLP returns 7 solutions in 0.09 seconds (03/03/04). */

%amm(3)
/* CLP returns 30 solutions in 0.09 seconds (03/03/04). */

%amm(4)
/* CLP returns 143 solutions in 0.12 seconds (03/03/04). */

%amm(5)
/* CLP returns 728 solutions in 0.18 seconds (03/03/04). */

%amm(6)
/* CLP returns 3876 solutions in 0.56 seconds (03/03/04). */

%amm(7)
/* CLP returns 21318 solutions in 2.70 seconds (03/03/04). */

%amm(8)
/* CLP returns 120175 solutions in 15.59 seconds (03/03/04). */

%amm(9)
/* CLP returns 690690 solutions in 1:43.53 (03/03/04). */
