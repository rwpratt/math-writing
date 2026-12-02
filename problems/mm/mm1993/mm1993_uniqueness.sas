/* Mathematics Magazine (April 2016), Problem 1993 */
/* color faces of icosahedron (nodes of dodecahedron) blue and white */

data edges;
  input i j @@;
  datalines;
1 14  1 15  1 16  2 5  2 6  2 13
3 7  3 14  3 19  4 8  4 15  4 20
5 11  5 19  6 12  6 20  7 11  7 16
8 12  8 16  9 10  9 14  9 17  10 15
10 18  11 12  13 17  13 18  17 19  18 20
;

proc fcmp outlib=work.myfuncs.test;
   function mydet(x[*,*]);
      call det(x, result);
      return (result);
   endsub;
   subroutine mytranspose(x[*,*],y[*,*]);
      outargs y;
      call transpose(x,y);
   endsub;
   subroutine myinv(x[*,*],y[*,*]);
      outargs y;
      call inv(x,y);
   endsub;
   subroutine mymult(x[*,*],y[*,*],z[*,*]);
      outargs z;
      call mult(x,y,z);
   endsub;
quit;
options cmplib = work.myfuncs;

proc optmodel;
   set <num,num> EDGES;
   read data edges into EDGES=[i j];
   set NODES init union {<i,j> in EDGES} {i,j};
   NODES = 1..card(NODES) inter NODES;
   put NODES=;
   set NEIGHBORS {NODES} init {};
   for {<i,j> in EDGES} do;
      NEIGHBORS[i] = NEIGHBORS[i] union {j};
      NEIGHBORS[j] = NEIGHBORS[j] union {i};
   end;
   for {i in NODES} put NEIGHBORS[i]=;

   num distance {NODES, NODES} init 0;
   solve with network / shortpath links=(include=EDGES) out=(spweights=distance);
   print distance;

   var IsBlue {NODES} binary;
   max NumBlue = sum {i in NODES} IsBlue[i];
   /* minimizing and maximizing IsBlue[1] yields 3/4 */
/*   min IsBlue1 = IsBlue[1];*/
   /* if IsBlue[i] = 1 then sum {j in NEIGHBORS[i]} IsBlue[j] <= 2 */
   con AtMostTwo {i in NODES}:
      sum {j in NEIGHBORS[i]} IsBlue[j] - 2 
   <= (card(NEIGHBORS[i]) - 2) * (1 - IsBlue[i]);
/*   = (card(NEIGHBORS[i]) - 2) * (1 - IsBlue[i]);*/
   fix IsBlue[1] = 1;
   solve;
   print IsBlue AtMostTwo.body AtMostTwo.ub {i in NODES} distance[3,i];

   /* constraint matrix */
   num a {i in NODES, j in NODES} = (i = j or j in NEIGHBORS[i]);
   print a;
   print (mydet(a));
   /* nonzero determinant, so unique solution at equality */

   num ainv {NODES, NODES};
   call myinv(a, ainv);
   print ainv;

   num rhs {NODES, 1..1} = 3;
   num ainv_dot_rhs {NODES, 1..1};
   call mymult(ainv, rhs, ainv_dot_rhs);
   print ainv_dot_rhs;

/*   num infinity = constant('BIG');*/
/*   for {i in NODES} do;*/
/*      IsBlue[i].lb = -infinity;*/
/*      IsBlue[i].ub =  infinity;*/
/*   end;*/
/*   solve with LP relaxint / presolver=none;*/
/*   print IsBlue AtMostTwo.body AtMostTwo.ub AtMostTwo.dual {i in NODES} distance[1,i] IsBlue.dual;*/
/*   impvar DualCombination = */
/*      sum {i in NODES} (AtMostTwo[i].dual * (IsBlue[i] + sum {j in NEIGHBORS[i]} IsBlue[j])) */
/*    + sum {i in NODES} (if IsBlue[i].dual > 0 then IsBlue[i].dual else -IsBlue[i].dual) * IsBlue[i]*/
/*   ;*/
/*   expand DualCombination;*/
/*   num dual_rhs = sum {i in NODES} (AtMostTwo[i].dual * AtMostTwo[i].ub)*/
/*   + sum {i in NODES} (if IsBlue[i].dual > 0 then 0*IsBlue[i].dual else 1*IsBlue[i].dual)*/
/*   ;*/
/*   print dual_rhs;*/
quit;
