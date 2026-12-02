proc optmodel printlevel=0;
   num nmax = 500;
   set NSET = 1..nmax;
   num n;
   var X;
   max Z = X;
   con X^4 - n * X^3 - n * X^2 - n * X + 1 = 0;
   num a {NSET};
   num infeas {NSET};
   do n = NSET;
      put n=;
      X = n + 1;
      solve;* with nlp / ms;
      a[n] = _OBJ_;
      infeas[n] = _OROPTMODEL_NUM_['INFEASIBILITY'];
   end;
   num b {nn in NSET} = (sum {i in 1..nn} a[i]) / nn^2;
/*   print a b;*/
   create data plotdata from [i] a b infeas;
quit;

proc sgplot data=plotdata;
/*   scatter x=i y=a;*/
   scatter x=i y=b;
run;
