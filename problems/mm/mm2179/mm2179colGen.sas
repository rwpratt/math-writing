/* dynamic column generation */
proc optmodel printlevel=0;
   set ROWS = 1..6;
   set COLS = 1..4;
   set CELLS = ROWS cross COLS;
   set <num,num> SUPPORT;

   var X {CELLS} binary;
   min Z = sum {<i,j> in CELLS} X[i,j];
   con RowSumUpperBound {i in ROWS}:
      sum {j in COLS} X[i,j] <= 2;
   con ColSumUpperBound {j in COLS}:
      sum {i in ROWS} X[i,j] <= 3;
   num numCuts init 0;
   set CUTS = 1..numCuts;
   set <num,num> SUPPORT_cut {CUTS};
   con FeasibilityCut {cut in CUTS}:
      sum {<i,j> in CELLS diff SUPPORT_cut[cut]} X[i,j] >= 1;

   /* too strong */
/*   con No_1001 {<i1,j1> in CELLS, <i2,j2> in CELLS: i1 < i2 and j1 < j2}:*/
/*      sum {<i,j> in {<i1,j1>,<i2,j2>}} (1 - X[i,j]) + sum {<i,j> in {<i1,j2>,<i2,j1>}} X[i,j] >= 1;*/
/*   con No_0110 {<i1,j1> in CELLS, <i2,j2> in CELLS: i1 < i2 and j1 < j2}:*/
/*      sum {<i,j> in {<i1,j1>,<i2,j2>}} X[i,j] + sum {<i,j> in {<i1,j2>,<i2,j1>}} (1 - X[i,j]) >= 1;*/

   var IsRowFull {ROWS} binary;
   con RowFullCon {i in ROWS}:
      sum {j in COLS} X[i,j] >= 2 * IsRowFull[i];
   var IsColFull {COLS} binary;
   con ColFullCon {j in COLS}:
      sum {i in ROWS} X[i,j] >= 3 * IsColFull[j];
   set ROW_PAIRS = {i1 in ROWS, i2 in ROWS: i1 < i2};
   set COL_PAIRS = {j1 in COLS, j2 in COLS: j1 < j2};
   /* too strong: yields 9 */
*   con AtLeastOneFull {<i1,i2> in ROW_PAIRS, <j1,j2> in COL_PAIRS}:
      sum {i in {i1,i2}} IsRowFull[i] + sum {j in {j1,j2}} IsColFull[j] >= 1;
   /* still too strong: yields 8 */
   con AtLeastOneFull {<i1,i2> in ROW_PAIRS, <j1,j2> in COL_PAIRS}:
      sum {i in {i1,i2}} IsRowFull[i] + sum {j in {j1,j2}} IsColFull[j]
    + sum {i in {i1,i2}, j in {j1,j2}} X[i,j]
   >= 1;

   con Test {<i,j> in CELLS}:
      X[i,j] = (i <= 3 and j <= 2);

   problem Master include
      X Z RowSumUpperBound ColSumUpperBound FeasibilityCut
/*      No_1001 No_0110*/
/*      IsRowFull RowFullCon IsColFull ColFullCon AtLeastOneFull*/
/*      Test*/
   ;

   var Y {CELLS} binary;
   con RowSum {i in ROWS}:
      sum {j in COLS} Y[i,j] = 2;
   con ColSum {j in COLS}:
      sum {i in ROWS} Y[i,j] = 3;
   con Fix {<i,j> in SUPPORT}:
      Y[i,j] = 1;

   problem Subproblem include
      Y RowSum ColSum Fix;

   do while (1);
      put numCuts=;
      put 'Solving master...';
      use problem Master;
      solve;
      print X;
      SUPPORT = {<i,j> in CELLS: X[i,j].sol > 0.5};
/*      solve relaxint with lp / iis=1;*/
/*      expand / iis;*/
/*      leave;*/

      put 'Solving subproblem...';
      use problem Subproblem;
      solve with clp / maxsolns=2;
      for {s in 1.._NSOL_} print {<i,j> in CELLS} Y[i,j].sol[s];
      if _NSOL_ = 2 then do;
         numCuts = numCuts + 1;
/*         SUPPORT_cut[numCuts] = SUPPORT;*/
         SUPPORT_cut[numCuts] = {<i,j> in CELLS: and {s in 1.._NSOL_} (Y[i,j].sol[s] > 0.5)};
      end;
      else leave;
   end;
   create data CutData from [cut i j]={cut in CUTS, <i,j> in SUPPORT_cut[cut]};
quit;

/* numCuts=2155

NOTE: Optimal.
NOTE: Objective = 6.

X 
  1 2 3 4 
1 1 1 0 0 
2 1 1 0 0 
3 1 1 0 0 
4 0 0 0 0 
5 0 0 0 0 
6 0 0 0 0 

Y.SOL 
  1 2 3 4 
1 1 1 0 0 
2 1 1 0 0 
3 1 1 0 0 
4 0 0 1 1 
5 0 0 1 1 
6 0 0 1 1 
*/

/* static column generation */
proc optmodel;
   set ROWS = 1..6;
   set COLS = 1..4;
   set CELLS = ROWS cross COLS;

   var X {CELLS} binary;
   con RowSum {i in ROWS}:
      sum {j in COLS} X[i,j] = 2;
   con ColSum {j in COLS}:
      sum {i in ROWS} X[i,j] = 3;

   solve with clp / findallsolns;
/*   solve noobj with milp / maxpoolsols=10000 soltype=best;*/
   put _NSOL_=;
   /* 1860 */

   set SOLS;
   SOLS = 1.._NSOL_;
   num Xsol {CELLS, SOLS};
   for {s in SOLS} for {<i,j> in CELLS} Xsol[i,j,s] = X[i,j].sol[s];

   var Y {CELLS} binary;
   var IsConsistent {SOLS} binary;
   min NumConsistent = sum {s in SOLS} IsConsistent[s];
/*   max NumConsistent = sum {s in SOLS} IsConsistent[s];*/
   con RowSumUpperBound {i in ROWS}:
      sum {j in COLS} Y[i,j] <= 2;
   con ColSumUpperBound {j in COLS}:
      sum {i in ROWS} Y[i,j] <= 3;
   /* (and {<i,j> in CELLS} (Y[i,j] <= Xsol[i,j,s])) implies IsConsistent[s] = 1 */
   con Consistent {s in SOLS}:
      sum {<i,j> in CELLS: Xsol[i,j,s] < 0.5} Y[i,j] + IsConsistent[s] >= 1;
   /* IsConsistent[s] = 1 implies (and {<i,j> in CELLS} (Y[i,j] <= Xsol[i,j,s])) */
   con Consistent2 {s in SOLS, <i,j> in CELLS: Xsol[i,j,s] < 0.5}:
      Y[i,j] + IsConsistent[s] <= 1;
   con Cardinality:
/*      sum {<i,j> in CELLS} Y[i,j] <= 5;*/
      sum {<i,j> in CELLS} Y[i,j] = 5;
/*      sum {<i,j> in CELLS} Y[i,j] <= 6;*/
   problem Master include
      Y IsConsistent
      NumConsistent
      RowSumUpperBound ColSumUpperBound Consistent
/*      Consistent2 */
      Cardinality;

   use problem Master;
   solve;
   print Y;
   for {s in SOLS: IsConsistent[s].sol > 0.5} print s {<i,j> in CELLS} Xsol[i,j,s];
   print {<i,j> in CELLS} (sum {s in SOLS: IsConsistent[s].sol > 0.5} Xsol[i,j,s]);
quit;
/*
NOTE: Optimal.
NOTE: Objective = 7.
*/
/* That is, if you fix at most 5 cells to 1, there are at least 7 ways to complete the matrix. */
/* max NumConsistent = 81, so the objective is not constant */
