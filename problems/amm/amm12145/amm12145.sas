/* American Mathematical Monthly (October 2023), Problem 12145 */
/* typo: floor->ceil */

proc optmodel;
/*   set MYSET = setof {n in 0..10, j in 0..2*n, k in ceil(j/2)..j: 2*n+2 >= 2*k+1 and n+1 >= 2*k-j}*/
/*      <n,j,k,comb(2*n+2,2*k+1),comb(n+1,2*k-j)>;*/
/*   put MYSET=;*/
   num nmax = 10;
   num a {n in 0..nmax} = sum {j in 0..2*n, k in ceil(j/2)..j: 2*n+2 >= 2*k+1 and n+1 >= 2*k-j} comb(2*n+2,2*k+1) * comb(n+1,2*k-j);
   num b {n in 0..nmax} = 2^(3*n+1);
   print a b;
   put a[*];
   put b[*];
quit;
