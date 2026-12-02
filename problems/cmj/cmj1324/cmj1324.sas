/* College Mathematics Journal, Problem 1324 */
/* Count the ways to assign 1, ..., 2n to a 2 x n matrix such that no column contains consecutive integers */
/* https://oeis.org/A007060 */
/* https://oeis.org/A278990 */

proc optmodel printlevel=0;
   num n;
   set ELEMENTS = 1..2*n;
   set ROWS = 1..2;
   set COLUMNS = 1..n;
   set CELLS = ROWS cross COLUMNS;
   set VALUES = ELEMENTS;

   /* X[i,j,k] = 1 if cell (i,j) contains value k */
   var X {CELLS, VALUES} binary; 
   con OneValuePerCell {<i,j> in CELLS}:
      sum {k in VALUES} X[i,j,k] = 1;
   con OneCellPerValue {k in VALUES}:
      sum {<i,j> in CELLS} X[i,j,k] = 1;
   con NoConsecutive {j in COLUMNS, k in VALUES: k+1 in VALUES}:
      X[1,j,k] + X[1,j,k+1] + X[2,j,k+1] + X[2,j,k] <= 1;
   impvar Y {<i,j> in CELLS} = sum {k in VALUES} k * X[i,j,k];
   con Symmetry1 {j in COLUMNS}:
      Y[1,j] < Y[2,j];
   con Symmetry2 {j in 1..n-1}:
      Y[1,j] < Y[1,j+1];

   set NSET = 1..5;
   num a {NSET};
   num b {NSET};
   num soltime {NSET};
   str solstatus {NSET};
   do n = NSET;
      put n=;
      solve noobj with clp / findallsolns;
      a[n] = _NSOL_;
      /* b[n] = a[n]/fact(n)/2^n; */
      b[n] = a[n]*fact(n)*2^n;
      soltime[n] = _OROPTMODEL_NUM_['SOLUTION_TIME'];
      solstatus[n] = _solution_status_;
      create data outdata from [n] a b soltime solstatus;
      submit;
         data _null_;
            file 'summary.dat';
            set outdata;
            put n a b soltime solstatus;
         run;
      endsubmit;
   end;
   put a[*];
   put b[*];
quit;
