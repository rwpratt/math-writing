proc optmodel;
   num nmax = 10;
   set NSET = 1..nmax;
   num glb {NSET};
   num lub {NSET};

   num n;
   num epsilon = 1e-5;
   var X {1..n} >= epsilon;
/*   var Y >= epsilon;*/
/*   impvar X {1..n} = Y;*/
   impvar Ratio = 
      (n - sum {i in 1..n} (1/(1+X[i]))) 
    / (1 - sum {i in 1..n} (1/(n+X[i])));
   min MinObj = Ratio;
   max MaxObj = Ratio;

   cofor {nn in NSET} do;
      n = nn;
      put n=;
      solve obj MinObj with NLP / ms;
      glb[n] = MinObj.sol;
      print X;
      put X[*]=;
      solve obj MaxObj with NLP / ms;
      lub[n] = MaxObj.sol;
      print X;
      put X[*]=;
   end;
   print glb lub;
quit;
