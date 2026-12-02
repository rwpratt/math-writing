/* optimal objective value is n + 1 */

%macro solve1(n);
proc optmodel;
   num n = &n;
   set SUBSETS = 0..2^n-1;
   set ELEMENTS = 1..n;

   /* x[s] = 1 if subset s is selected */
   var x {SUBSETS}  binary;

   /* y[i] = 1 if i appears at most once, 0 if i appears at least z - 1 times */
   var y {ELEMENTS} binary;

   /* maximize number of subsets selected */
   max z = sum {s in SUBSETS} x[s];

   /* if y[i] = 1 then i appears at most once */
   num M = 2^(n-1) - 1;
   con ydef1 {i in ELEMENTS}:
      sum {s in SUBSETS: band(s,2^(n-i)) > 0} x[s] - 1 <= M * (1 - y[i]);

   /* if y[i] = 0 then i is omitted at most once */
   con ydef2 {i in ELEMENTS}:
      sum {s in SUBSETS: band(s,2^(n-i)) = 0} x[s] - 1 <= M * y[i];

   con symmetry {i in ELEMENTS diff {n}}:
      sum {s in SUBSETS: band(s,2^(n-i)) > 0} x[s]
   >= sum {s in SUBSETS: band(s,2^(n-(i+1))) > 0} x[s];

   /* trivial feasible solution: empty set and singletons */
   x[0] = 1;
   for {i in ELEMENTS} do;
      x[2^(n-i)] = 1;
      y[i] = 1;
   end;

   solve with milp / primalin;
   for {s in SUBSETS} x[s] = round(x[s].sol);
   print {s in SUBSETS: x[s] = 1} x;
   print {i in ELEMENTS} (sum {s in SUBSETS: band(s,2^(n-i)) > 0} x[s]);
quit;
%mend solve1;



%macro solve2(n);
proc optmodel;
   num n = &n;
   set SUBSETS = 0..2^n-1;
   set ELEMENTS = 1..n;
   set PAIRS = {s in SUBSETS, t in SUBSETS: s < t};

   /* x[s] = 1 if subset s is selected */
   var x {SUBSETS}  binary;

   /* maximize number of subsets selected */
   max z = sum {s in SUBSETS} x[s];

   /* cannot have i in s1, i in s2, i not in s3, and i not in s4 */
   con not_splitting {i in ELEMENTS, <s1,s2> in PAIRS, <s3,s4> in PAIRS:
      band(s1,2^(n-i)) > 0 and band(s2,2^(n-i)) > 0 and band(s3,2^(n-i)) = 0 and band(s4,2^(n-i)) = 0}: 
      x[s1] + x[s2] + x[s3] + x[s4] <= 3;

   con symmetry {i in ELEMENTS diff {n}}:
      sum {s in SUBSETS: band(s,2^(n-i)) > 0} x[s]
   >= sum {s in SUBSETS: band(s,2^(n-(i+1))) > 0} x[s];

   /* trivial feasible solution: empty set and singletons */
   x[0] = 1;
   for {i in ELEMENTS} do;
      x[2^(n-i)] = 1;
   end;

   *expand;
   solve with milp / primalin;
   for {s in SUBSETS} x[s] = round(x[s].sol);
   print {s in SUBSETS: x[s] = 1} x;
   print {i in ELEMENTS} (sum {s in SUBSETS: band(s,2^(n-i)) > 0} x[s]);
quit;
%mend solve2;

%solve1(5)
%solve2(5)
