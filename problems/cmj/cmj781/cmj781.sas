 /***************************************************************
  *  REFERENCE: College Mathematics Journal
  *             Vol. 35, No. 4 (September 2004)
  *             Problem 781
  ****************************************************************/

/* At a dinner party, n wives arrive, each accompanied by her 
husband and a girlfriend.  The 3n people are seated around a 
circular table.  Each wife insists on being seated next to her
girlfriend.  If they are randomly seated subject only to this
restriction, let p_n denote the probability that no wife is
sitting next to her husband.  Find lim [n -> infinity] p_n.  
(Without the girlfriends, this is the "relaxed menage problem.") 
*/

*OPTIONS NODATE NOSTIMER LS=78 PS=66;

/* denominator is (2n - 1)! 2^n */

/* Represent the husbands by odd numbers 2k - 1 for k = 1 to n.
Represent the women by signed even numbers: 
 2k indicates girlfriend then wife for husband 2k - 1,
-2k indicates wife then girlfriend for husband 2k - 1,
for k = 1 to n.  A wife sits next to her husband if and only if
some consecutive pair sums to -1. */

option nomprint;

%macro seatings(n);
proc clp allsolns out=out&n(keep= X:);
   var (X1-X%eval(2*&n)) = [%eval(-2*&n),%eval(2*&n)];
   /* no zero or odd negative */
   %do j = 1 %to 2*&n;
      lincon X&j <> 0;
      %do k = 1 %to 2*&n - 1 %by 2;
         lincon X&j <> -&k;
      %end;
   %end;
   alldiff(X1-X%eval(2*&n));
   /* no wife next to her husband */
   %do j = 1 %to 2*&n - 1;
      lincon X&j + X%eval(&j+1) <> -1;
   %end;
   /* symmetry */
   lincon X1 = 1, X%eval(2*&n) <> 2;
   /* not both 2k and -2k */
   %do j = 1 %to 2*&n;
      %do k = 1 %to 2*&n;
         %put j = &j;
         %put k = &k;
         %put 2k = %eval(2*&k);
         %put -2k = %eval(-2*&k);
         var P_&j._&k = [0,1];
         reify P_&j._&k: (X&j = %eval(2*&k));
         var M_&j._&k = [0,1];
         reify M_&j._&k: (%eval(2*&k)+ X&j = 0);
      %end;
   %end;
   %do k = 1 %to 2*&n;
      lincon 0
      %do j = 1 %to 2*&n;
         + P_&j._&k + M_&j._&k
      %end;
      <= 1;
   %end;
run;
%put &_ORCLP_;
%mend seatings;

%seatings(1)
/* CLP returns 1 solution in 0.01 seconds. */

%seatings(2)
/* CLP returns 12 solutions in 0.06 seconds. */

%seatings(3)
/* CLP returns 512 solutions in 2.03 seconds. */

%seatings(4)
/* CLP returns 44640 solutions in 3:36.85. */

%seatings(5)
