proc optmodel;
   set NSET = setof {p in 0..9} 10^p;
   num s {n in NSET} = n^2 * sum {k in 1..n-1} (1/(k*(n-k))^2);
   for {n in NSET} put s[n]= (constant('PI')^2/3);
   create data sdata from [n] s;
quit;

proc sgplot data=sdata;
   scatter x=n y=s;
run;
