/* American Mathematical Monthly, Problem 11060 (January 2004) */

/* Let [n] denote the set of integers {1, 2, ..., n}.  Let G_n be the union 
of all closed line segments joining any two elements of [n] x [n] along a 
vertical or horizontal line, or along a line with slope +/- 1.  Determine 
the combined total F_n of the number of (nondegenerate) triangles and 
rectangles for which all edges are subsets of G_n.  (The vertices of these 
figures need not be in [n] x [n].) */

/* There are binom(n,2)^2 "vertical" rectangles (choose two different rows and
two different columns).  Now count the number of "diagonal" rectangles. */

%macro dr(n);
proc clp allsolns out=dr&n;
   var (I1-I2 J1-J2) = [1,%eval(2*&n-3)];
   lincon I1 < I2, J1 < J2;
   /* corners in figure */
   %do ii = 1 %to 2;
      %do jj = 1 %to 2;
         lincon  %eval(&n - 1) <= I&ii + J&jj,
                                  I&ii + J&jj <= %eval(3*&n - 3);
         lincon -%eval(&n - 1) <= I&ii - J&jj, 
                                  I&ii - J&jj <= %eval(&n - 1);
      %end;
   %end;
run;
%put &_ORCLP_;
%mend dr;

%dr(1)
%dr(2)
%dr(3)
%dr(4)
%dr(5)
%dr(6)
%dr(7)
%dr(8)
%dr(9)
%dr(10)

/* The number of diagonal rectangles appears to be 
(n - 1) (n - 2) (4n^2 - 4n + 3) / 6. */
/* 0, 0, 9, 51, 166, 410, 855, 1589, 2716, 4356 */
