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

   /* minimize maximum degree */
   /* want objective >= 2n */
   min objective = sum {j in PEOPLE} x[1,j];

   /* no self-loops */
   for {i in PEOPLE} fix x[i,i] = 0;

   /* undirected */
   con undirected {<i,j> in PAIRS: i < j}:
      x[i,j] = x[j,i];

   /* symmetry-breaking */
   con symmetry {i in 1..2*n}:
     sum {j in PEOPLE} x[i,j] >= sum {j in PEOPLE} x[i+1,j];

   con main {<i1 %do j = 2 %to &n;, i&j %end;> in NSUBSETS}:
      sum {i in PEOPLE diff {i1 %do j = 2 %to &n;, i&j %end;}} y[i, i1 %do j = 2 %to &n;, i&j %end;] >= 1;

   con link {<i1 %do j = 2 %to &n;, i&j %end;> in NSUBSETS, 
      i in PEOPLE diff {i1 %do j = 2 %to &n;, i&j %end;},
      j in {i1 %do j = 2 %to &n;, i&j %end;}}:
      y[i, i1 %do j = 2 %to &n;, i&j %end;] <= x[i,j];

/*   for {i in PEOPLE, <i1 %do j = 2 %to &n;, i&j %end;> in NSUBSETS} do;*/
/*      y[i, i1 %do j = 2 %to &n;, i&j %end;].priority = 0;*/
/*      y[i, i1 %do j = 2 %to &n;, i&j %end;].direction = 1;*/
/*   end;*/
/*   for {<i,j> in PAIRS} do;*/
/*      x[i,j].priority = 2*n + 2 - i;*/
/*      x[i,j].direction = -1;*/
/*   end;*/

   solve with milp / logfreq=1000 printlevel2=3;
   print x y;
quit;
%put &_OROPTMODEL_;
%mend solve;

%solve(1)
%solve(2)
%solve(3)
%solve(4)
