/* http://oeis.org/A335560 */

proc optmodel printlevel=0;
   num n;
   set ROWS = 1..n;
   set COLS = ROWS;
   set CELLS = ROWS cross COLS;
   num numRectangles;
   set RECTANGLES = 1..numRectangles;
   set <num,num> CELLS_r {RECTANGLES} init {};

   var IsRectangle {RECTANGLES} binary;
   con Packing {<i,j> in CELLS}:
      sum {r in RECTANGLES: <i,j> in CELLS_r[r]} IsRectangle[r] <= 1;

   set NSET = 1..10;
   num a {NSET};
   num b {nn in NSET} = (if nn = 1 then 1 else if nn = 2 then 16 else 2*3^nn + 12*2^nn - 19);
   num soltime {NSET};
   str solstatus {NSET};
   do n = NSET;
      put n=;
      numRectangles = 0;
      if n > 1 then do;
         for {i in ROWS} do;
            numRectangles = numRectangles + 1;
            CELLS_r[numRectangles] = {i} cross 1..n-1;
            numRectangles = numRectangles + 1;
            CELLS_r[numRectangles] = {i} cross 2..n;
         end;
      end;
      if n > 2 then do;
         for {j in COLS} do;
            numRectangles = numRectangles + 1;
            CELLS_r[numRectangles] = 1..n-1 cross {j};
            numRectangles = numRectangles + 1;
            CELLS_r[numRectangles] = 2..n cross {j};
         end;
      end;
      solve with clp / findallsolns;
      a[n] = _NSOL_;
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
