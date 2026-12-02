proc optmodel printlevel=0;
   num nmax = 10;
   num n;
   set COLORS = {'E','R','B'};
   var Assign {1..n, COLORS} binary;
   con Assign_con {i in 1..n}:
      sum {j in COLORS} Assign[i,j] = 1;
/* con RImpliesB_con1 {i in 1..n}:*/
/*    -(1 - Assign[i,'R']) <= sum {k in {i-1,i+1} inter 1..n} Assign[k,'B'] - 1;*/
/* con RImpliesB_con2 {i in 1..n}:*/
/*    sum {k in {i-1,i+1} inter 1..n} Assign[k,'B'] - 1 <= 1 - Assign[i,'R'];*/
   var OneB {1..n} binary;
   con RImpliesB_con1 {i in 1..n}:
/*    reify(OneB[i], sum {k in {i-1,i+1} inter 1..n} Assign[k,'B'] = 1);*/
      reify(OneB[i], (if i > 1 then Assign[i-1,'B']) + (if i < n then Assign[i+1,'B']) = 1);
   con RImpliesB_con2 {i in 1..n}:
      Assign[i,'R'] <= OneB[i];
   con NoBB_con {i in 1..n-1}:
      sum {k in i..i+1} Assign[k,'B'] <= 1;

   str sol {1.._NSOL_};
   num a {0..nmax};
   num b {i in 0..nmax} = 
      if      i = 0 then 1
      else if i = 1 then 2
      else if i = 2 then 5 
      else    b[i-1] + b[i-2] + 3*b[i-3];
   cofor {nn in 0..nmax} do;
      n = nn;
      put n=;
      solve with CLP / allsolns;
      a[n] = _NSOL_;
      for {s in 1..a[n]} do;
         sol[s] = '';
         for {i in 1..n} do;
            for {j in COLORS: Assign[i,j].sol[s] > 0.5} do;
               sol[s] = sol[s]||j;
               leave;
            end;
         end;
      end;
      print sol;
   end;
   print a b;
quit;
