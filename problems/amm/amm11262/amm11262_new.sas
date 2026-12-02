/* American Mathematical Monthly Problem 11262 (December 2006) */
/* In a certain town of population 2 n + 1, one knows those to whom one is known.  
For any set A of n citizens, there is some person amongst the other n + 1 who knows 
everyone in A.  Show that some citizen of the town knows all the others. */

%macro solve(n);
proc optmodel presolver=none;
   num n = &n;
   set PEOPLE = 1..2*n+1;
   set PAIRS = PEOPLE cross PEOPLE;
   set NSUBSETS = {i1 in 1..2*n+1 %do j = 2 %to &n;, i&j in i%eval(&j-1)+1..2*n+1 %end;};

   /* x[i,j] = 1 if i knows j */
   var x {PAIRS} binary;

   /* y[i,A] = 1 if i knows everyone in A */
   var y {PEOPLE, NSUBSETS} binary;

   /* z[i] = 1 if i knows everyone, equivalently sum_j x[i,j] = 2n */
   var z {PEOPLE} binary;

   /* minimize number of people who know everyone */
   /* want objective >= 1 */
   min objective = sum {i in PEOPLE} z[i];

   /* no self-loops */
   for {i in PEOPLE} fix x[i,i] = 0;

   /* undirected */
   con undirected {<i,j> in PAIRS: i < j}:
      x[i,j] = x[j,i];

   /* symmetry-breaking */
   con symmetry {i in 1..2*n}:
     sum {j in PEOPLE} x[i,j] >= sum {j in PEOPLE} x[i+1,j];

   con symmetry2 {i in 1..2*n}:
     z[i] >= z[i+1];

   con main {<i1 %do j = 2 %to &n;, i&j %end;> in NSUBSETS}:
      sum {i in PEOPLE diff {i1 %do j = 2 %to &n;, i&j %end;}} y[i, i1 %do j = 2 %to &n;, i&j %end;] >= 1;

   con link {<i1 %do j = 2 %to &n;, i&j %end;> in NSUBSETS, 
      i in PEOPLE diff {i1 %do j = 2 %to &n;, i&j %end;},
      j in {i1 %do j = 2 %to &n;, i&j %end;}}:
      y[i, i1 %do j = 2 %to &n;, i&j %end;] <= x[i,j];

   /* if sum_j x[i,j] = 2n, then z[i] = 1 */
   con z_def {i in PEOPLE}:
      sum {j in PEOPLE} x[i,j] - 2 * n + 1 <= z[i];

   solve;
   print x y;
quit;
%put &_OROPTMODEL_;
%mend solve;

%solve(1)
%solve(2)
%solve(3)
%solve(4)
