/* Let A be the unit ball in R^n.  Find max {a in A} min {1 <= i < j <= n} |a_i - a_j| */

proc optmodel;
   num n;
   var a {i in 1..n} >= -1 <= 1 init ranuni(-1);
   var maximin >= 0;
   max objective = maximin;
   con unit_ball:
      sum {i in 1..n} a[i]^2 <= 1;
   /*    con maximin_def {i in 1..n, j in i+1..n}:*/
   /*        maximin <= abs(a[i] - a[j]);*/

   /* wlog, a[i] <= a[j] */
   con increasing {i in 1..n-1}:
      a[i] <= a[i+1];
   con maximin_def {i in 1..n-1}:
      maximin <= a[i+1] - a[i];

/*   num b {i in 1..n} = (i-1)*sqrt(6/(n*(n-1)*(2*n-1)));*/

   do n = 2 to 10;
      put n=;
      print n;
      solve;
      /* n = 2 * k + 1: sqrt(3/(k*(k+1)*(2*k+1))) */
      if mod(n,2) = 1 then put (sqrt(3/(floor(n/2)*ceil(n/2)*n)))=;
      /* n = 2 * k: sqrt(6/(k*(2*k+1)*(2*k-1))) */
      else put (sqrt(12/(n*(n+1)*(n-1))))=;
      print a;
   end;
quit;
