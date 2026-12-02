proc optmodel printlevel=0;
   num n;
   set SLICE = 1..n cross 1..n;
   set CELLS = 1..n cross 1..n cross 1..n;

   var X {CELLS} binary;
   min Z = sum {<i,j,k> in CELLS} X[i,j,k];
   con Cover_ij {<i,j> in SLICE}:
      sum {k in 1..n} X[i,j,k] >= 1;
   con Cover_ik {<i,k> in SLICE}:
      sum {j in 1..n} X[i,j,k] >= 1;
   con Cover_jk {<j,k> in SLICE}:
      sum {i in 1..n} X[i,j,k] >= 1;

   /* TODO: enforce connectivity */

   set NSET = 1..10;
   num a {NSET};
   num soltime {NSET};
   str solstatus {NSET};
   do n = NSET;
      put n=;
      solve;
      a[n] = _OBJ_;
      soltime[n] = _OROPTMODEL_NUM_['SOLUTION_TIME'];
      solstatus[n] = _solution_status_;
      create data outdata from [n] a soltime solstatus;
      submit;
         data _null_;
            file 'summary.dat';
            set outdata;
            put n a soltime solstatus;
         run;
      endsubmit;
   end;
   put a[*];
quit;
