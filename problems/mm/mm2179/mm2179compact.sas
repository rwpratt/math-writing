proc optmodel printlevel=0;
   num numRows = 6;
   num numCols = 4;
   set ROWS = 1..numRows;
   set COLS = 1..numCols;
   set CELLS = ROWS cross COLS;

   var On {CELLS} binary;
   var Off {CELLS} binary;
   var Optional {CELLS} binary;
   var SlackRow {ROWS} >= 0;
   var SlackCol {COLS} >= 0;

   min Z = sum {<i,j> in CELLS} On[i,j];

   con OneRole {<i,j> in CELLS}:
      On[i,j] + Off[i,j] + Optional[i,j] = 1;
   con RowOnOrOptional {i in ROWS}:
      sum {j in COLS} (On[i,j] + Optional[i,j]) >= 2;
   con ColOnOrOptional {j in COLS}:
      sum {i in ROWS} (On[i,j] + Optional[i,j]) >= 3;
/*   con RowOffOrOptional {i in ROWS}:*/
/*      sum {j in COLS} (Off[i,j] + Optional[i,j]) <= numCols - 1;*/
/*   con ColOffOrOptional {j in COLS}:*/
/*      sum {i in ROWS} (Off[i,j] + Optional[i,j]) <= numRows - 1;*/
   con RowSumUpperBound {i in ROWS}:
      sum {j in COLS} On[i,j] <= 2;
   con ColSumUpperBound {j in COLS}:
      sum {i in ROWS} On[i,j] <= 3;
*   con NoQuad {<i1,j1> in CELLS, <i2,j2> in CELLS: i1 < i2 and j1 < j2}:
      sum {i in {i1,i2}, j in {j1,j2}} Optional[i,j] <= 3;
   con RowOffSlack {i in ROWS}:
      sum {j in COLS} Off[i,j] + SlackRow[i] = numCols - 2;
   con ColOffSlack {j in COLS}:
      sum {i in ROWS} Off[i,j] + SlackCol[j] = numRows - 3;

   /* TODO: Optional cannot use full slack in row or column */
   /* infeasible */
   con RowOptional {i in ROWS}:
      sum {j in COLS} Optional[i,j] <= SlackRow[i] - 1;
   con ColOptional {j in COLS}:
      sum {i in ROWS} Optional[i,j] <= SlackCol[j] - 1;

   con Test {<i,j> in CELLS}:
      On[i,j] = (i <= 3 and j <= 2);

   solve relaxint with lp / iis=1;
   expand / iis;

/*   solve;*/
/*   print On;*/
/*   print Off;*/
/*   print Optional;*/

/*   solve relaxint;*/
/*   print On;*/
/*   print Off;*/
/*   print Optional;*/
/*   print _CON_.name _CON_.dual;*/
quit;
