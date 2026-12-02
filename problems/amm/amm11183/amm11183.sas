/* American Mathematical Monthly (November 2005), Problem 11183 */

/* www.research.att.com/projects/OEIS?Anum=A008806 */

%macro a(n);
proc clp out=out&n allsolns;
   var (L1 L2 R1 R2) = [0,&n];
   lincon L1 + L2 + R1 + R2 = &n;
   lincon L1 + 2*L2 = R1 + 2*R2;
run;
%put &_ORCLP_;
%mend a;

%a(0)
%a(1)
%a(2)
%a(3)
%a(4)
%a(5)
%a(6)
%a(7)
%a(8)
%a(9)
%a(10)
%a(11)
%a(12)
%a(13)
%a(14)
%a(15)
%a(16)
%a(17)
%a(18)
%a(19)
%a(20)
