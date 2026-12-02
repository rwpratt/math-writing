/* Mathematics Magazine, Problem 1990 (February 2016) */

proc optmodel;
   var a >= 0, b >= 0, c >= 0;
   for {j in 1.._NVAR_} _VAR_[j].lb = 1e-6;
   con a / (b + c) + b / (c + a) + c / (a + b) = 2;
   impvar z = (a*b + b*c + c*a) / (a^2 + b^2 + c^2);

   min zmin = z;
   solve with nlp / ms;
   print a b c z (1/2);

   max zmax = z;
   solve with nlp / ms;
   print a b c z (7/11);
quit;
