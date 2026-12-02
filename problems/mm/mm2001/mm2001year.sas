%macro simulate(n,k,trials);
proc optmodel presolver=none printlevel=0;
   num n = &n;
   num k = &k;
   num trials = &trials;
   set NODES init 1..n;
   set EDGES init {i in 1..n-1, j in i+1..n};
   num c {EDGES};
   num round;
   num best init -1;

   var x {EDGES} binary;
   max z = sum {<i,j> in EDGES} c[i,j] * x[i,j];
   con matching {node in NODES}:
      sum {<i,j> in EDGES: node = i or node = j} x[i,j] <= 1;

   for {t in 1..trials} do;
      round = 0;
      EDGES = {i in 1..n-1, j in i+1..n};
      do while (card(EDGES) > 0);
         round = round + 1;
         for {<i,j> in EDGES} c[i,j] = (if i = 1 then 1e-5 else ranuni(-1));
         *print c;
         solve with milp / printlevel2=0;
         *print x;
         for {<i,j> in EDGES} x[i,j] = round(x[i,j].sol);
         EDGES = {<i,j> in EDGES: x[i,j] = 0};
      end;
      *print t round best;
      if best < round then best = round;
      put best=;
   end;
   print best;
quit;
%mend simulate;

/*
%simulate(7,6,100);
%simulate(8,7,10000);
*/
