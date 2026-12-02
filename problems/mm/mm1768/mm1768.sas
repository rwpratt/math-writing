/* Mathematics Magazine, Problem 1768, April 2007 */
/* For which positive integers n can the set {1, 2, ..., 2n} be partitioned into n 
two element subsets so that the sum of the two numbers in each subset is a perfect square? */

proc optmodel;
   num n;
   set SQUARES = setof {k in 2..sqrt(4*n+1)} k^2;
   set NODES = 1..2*n;
   set EDGES = {i in NODES, j in NODES: i < j and i + j in SQUARES};

   var x {EDGES} binary;
   min obj = 0;
   con matching {i in NODES}:
      sum {<(i),j> in EDGES} x[i,j] + sum {<j,(i)> in EDGES} x[j,i] = 1;

   do n = 1 to 26;
      put n=;
      solve;
      if (_solution_status_ = 'OPTIMAL') then do;
         print n {<i,j> in EDGES: x[i,j] > 0} (i + j);
      end;
      solve;
   end;
quit;

proc optmilp data=mpsdata pout=pout;
run;
