/* Mathematics Magazine, problem 1654 */

/* A traveling salesman must start at (0,0), visit each of n customers 
located at (i,0) for i = 1 to n, and return to (0,0).
The MAXIMUM tour length turns out to be floor((n+1)^2/2).
Find all maximum length tours.
For n = 2k, there are 2(k!)^2 maximum length tours.
For n = 2k + 1, there are k!(k+1)! maximum length tours. */

/* www.research.att.com/projects/OEIS?Anum=A092186 */

%macro tsp(n);
proc clp allsolns out=tsp&n;
  var (X0-X%eval(&n+1)) = [0,&n];
  var (DIFF0-DIFF&n) = [1,&n];
  var SUM = [0,%eval(&n*(&n+1))];
  var (Y0-Y&n) = [0,1];
  alldiff(X0-X&n);
  reify
  %do i = 0 %to &n;
     Y&i: (X&i > X%eval(&i+1))
  %end;
  ;
  lincon
      X0 = 0,  X%eval(&n+1) = 0,
  %do i = 0 %to &n;
      DIFF&i >= X&i - X%eval(&i+1),
      DIFF&i >= -X&i + X%eval(&i+1),
      DIFF&i - X&i + X%eval(&i+1) <= %eval(2*&n) - %eval(2*&n)*Y&i,
      DIFF&i + X&i - X%eval(&i+1) <= %eval(2*&n)*Y&i,
  %end;
      SUM = 0
      %do i = 0 %to &n;
         + DIFF&i
      %end;,
      SUM >= %eval((&n+1)*(&n+1)/2)
   ;
run;
%mend tsp;


%tsp(1)
/* CLP returns 0!(0+1)! = 1 solution in 0.01 seconds (03/13/03). */

%tsp(2)
/* CLP returns 2(1!)^2 = 2 solutions in 0.03 seconds (03/13/03). */

%tsp(3)
/* CLP returns 1!(1+1)! = 2 solutions in 0.04 seconds (03/13/03). */

%tsp(4)
/* CLP returns 2(2!)^2 = 8 solutions in 0.07 seconds (03/13/03). */

%tsp(5)
/* CLP returns 2!(2+1)! = 12 solutions in 0.21 seconds (03/13/03). */

%tsp(6)
/* CLP returns 2(3!)^2 = 72 solutions in 1.01 seconds (03/13/03). */

%tsp(7)
/* CLP returns 3!(3+1)! = 144 solutions in 4.84 seconds (03/13/03). */

%tsp(8)
/* CLP returns 2(4!)^2 = 1152 solutions in 31.76 seconds (03/13/03). */

%tsp(9)
/* CLP returns 4!(4+1)! = 2880 solutions in 3:39.15 (03/13/03). */
