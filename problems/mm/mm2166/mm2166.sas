proc optmodel;
   num n = 10;
   var X {0..n-1} >= 0;
   con Sum:
      sum {j in 0..n-1} X[j] = 1;
   min Zmin = sum {j in 0..n-1} ((X[j]+X[mod(j+1,n)])/(1+X[j]*X[mod(j+1,n)]));
   max Zmax = Zmin;

/*   for {j in 0..1} fix X[j] = 1/2;*/
/*   for n = 2 yields 1.6, for n >= 3 yields 1.8*/

/*   for {j in 0..n-1} fix X[j] = 1/n;*/
/*   yields 2n^2/(n^2+1)*/

/*   for {j in 0..n-1} fix X[j] = (j=0);*/
/*   yields 2*/
   /* can also arbitrarily split 1 into odd j or into even j */

   expand;

   solve obj Zmin with nlp / ms;* algorithm=as;
   print X;

   solve obj Zmax with nlp / ms;* algorithm=as;
   print X;
quit;
