proc optmodel printlevel=0;
   num lb = -1;
   num ub = 1;
   num n = 200; /* even */
   num h = (ub - lb) / n;
   num x {i in 0..n} = lb + i * h;
   var a, b, c;
   impvar fx {i in 0..n} = abs(x[i]^3 - a - b * x[i] - c * x[i]^2);
/*   impvar fx {i in 0..n} = (x[i]^3 - a - b * x[i] - c * x[i]^2)^2;*/
   /* Simpson's rule */
   min integral = 
      (h/3) * (fx[0] + 2 * sum {j in 1..n/2-1} fx[2*j] 
                     + 4 * sum {j in 1..n/2}   fx[2*j-1] + fx[n]);
   solve with NLP / ms=(maxstarts=5);
   print a b c n integral;
   create data fdata from [i] x fx;
   create data plotdata from [i] x cubic=(x[i]^3) quadratic=(a+b*x[i]+c*x[i]^2);
   submit;
      proc sgplot data=plotdata;
         series x=x y=cubic     / curvelabel;
         series x=x y=quadratic / curvelabel;
         yaxis display=(nolabel);
      run;
   endsubmit;

   min g = max {i in 0..n} abs(x[i]^3 - a - b * x[i] - c * x[i]^2);
   solve with NLP / ms=(maxstarts=5);
   print a b c n g;
   create data gdata from [i] x g=(abs(x[i]^3 - a - b * x[i] - c * x[i]^2));
   create data plotdata from [i] x cubic=(x[i]^3) quadratic=(a+b*x[i]+c*x[i]^2);
   submit;
      proc sgplot data=plotdata;
         series x=x y=cubic     / curvelabel;
         series x=x y=quadratic / curvelabel;
         yaxis display=(nolabel);
      run;
   endsubmit;

   var z >= 0;
   min g2 = z;
   con con1 {i in 0..n}: z >=   x[i]^3 - a - b * x[i] - c * x[i]^2; 
   con con2 {i in 0..n}: z >= -(x[i]^3 - a - b * x[i] - c * x[i]^2); 
   solve with NLP / ms=(maxstarts=5);
   print a b c n g2;
   create data g2data from [i] x g=(abs(x[i]^3 - a - b * x[i] - c * x[i]^2));
   create data plotdata from [i] x cubic=(x[i]^3) quadratic=(a+b*x[i]+c*x[i]^2);
   submit;
      proc sgplot data=plotdata;
         series x=x y=cubic     / curvelabel;
         series x=x y=quadratic / curvelabel;
         yaxis display=(nolabel);
      run;
   endsubmit;

   drop con1 con2;
   min sse = sum {i in 0..n} (x[i]^3 - a - b * x[i] - c * x[i]^2)^2;
   solve with QP;
   print a b c n sse;
   create data plotdata from [i] x cubic=(x[i]^3) quadratic=(a+b*x[i]+c*x[i]^2);
   submit;
      proc sgplot data=plotdata;
         series x=x y=cubic     / curvelabel;
         series x=x y=quadratic / curvelabel;
         yaxis display=(nolabel);
      run;
   endsubmit;
quit;
/*
proc sgplot data=fdata;
   series x=x y=fx;
run;

proc sgplot data=gdata;
   series x=x y=g;
run;

proc sgplot data=g2data;
   series x=x y=g;
run;
*/
