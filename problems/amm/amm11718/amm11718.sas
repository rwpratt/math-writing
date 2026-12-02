proc optmodel;
   num n = 2;
/*   num a {1..n} init rand('uniform');*/
   num a {i in 1..n} init i;
   num X_star {j in 1..n} = (n * prod {k in 1..n} a[k])^(1/(n-1)) / a[j]; 

   var X {j in 1..n} >= 0.1 init X_star[j];
   min Z = sum {j in 1..n} X[j];
   con Mycon:
      prod {j in 1..n} X[j] = sum {j in 1..n} a[j] * X[j];

   expand;
   solve with NLP / ms;

   print a X X_star;
   print (sum {j in 1..n} X_star[j]);
quit;
