/* http://oeis.org/A110679 */

/* American Mathematical Monthly Problem 11996 */
/* tile 2-by-n rectangle with unit squares, dominoes, and right trominoes */

proc optmodel;
   num nmax = 450;
   set NSET = 0..nmax;
   /* number of fault-free tilings */
   num b {1..3} = [2,7,8];
   /* number of tilings */
   num a {n in NSET} = 
      (if n = 0 then 1 else sum {k in 1..n} b[min(k,3)]*a[n-k]);
   /* number of unit squares */
   num u {n in NSET} = 
      (if n = 0 then 0
      else if n = 1 then 2
      else 2*(a[n-1] + u[n-1]) 
      + 8*a[n-2] + 7*u[n-2] 
      + 8*sum {k in 3..n} (a[n-k] + u[n-k]));
   /* number of unit tiles */
   num t {n in NSET} = 
      (if n = 0 then 0
      else if n = 1 then 3
      else 3*a[n-1] + 2*t[n-1] 
      + 16*a[n-2] + 7*t[n-2] 
      + 8*sum {k in 3..n} (k*a[n-k] + t[n-k]));
   num f {n in NSET} = u[n] / t[n];
   num a2 {n in NSET} = (3+sqrt(5))*(2+sqrt(5))^n/(4*sqrt(5));
   num u2 {n in NSET} = n*(5+sqrt(5))*(2+sqrt(5))^n/20;
   num t2 {n in NSET} = n*(17+5*sqrt(5))*(2+sqrt(5))^n/40;
   num f2 {n in NSET} = u2[n] / t2[n];
   print a a2 u u2 t t2 f f2;
   print a[nmax] a2[nmax] u[nmax] u2[nmax] t[nmax] t2[nmax] f[nmax] f2[nmax];
quit;
