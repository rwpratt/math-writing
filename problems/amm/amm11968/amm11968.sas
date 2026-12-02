/* http://oeis.org/A214982 */

proc optmodel;
   num nmax = 100;
   num f {n in 0..nmax} = if n <= 1 then n else f[n-1] + f[n-2];
/*   print f;*/
   num r {n in 1..nmax/5} = f[5*n] / (5*f[n]);
   num q {n in 1..nmax/5} = (r[n] - 1) / 10;
   print r q;
quit;
