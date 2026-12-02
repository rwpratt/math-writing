/* 0, 0, 1, 1, 2, 3, 4, 5, 7, 8, 10, 12 */
/* http://www.research.att.com/~njas/sequences/A001399 */

%macro solve(n);
proc clp allsolns out=out;
	var (X1-X3) = [1,&n];
	lincon
		X1 + X2 + X3 = &n,
		X1 <= X2,
		X2 <= X3
	;
run;
%mend solve;

%solve(1)
%solve(2)
%solve(3)
%solve(4)
%solve(5)
%solve(6)
%solve(7)
%solve(8)
%solve(9)
%solve(10)
%solve(11)
%solve(12)
