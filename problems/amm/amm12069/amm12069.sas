proc optmodel printlevel=0;
   num n;
   set ROWS = 1..n;
   set COLS = 1..n;
   num c {i in ROWS, j in COLS} = sqrt((i-(n+1)/2)^2 + (j-(n+1)/2)^2);
   var X {ROWS, COLS} binary;
   max Z = sum {i in ROWS, j in COLS} c[i,j] * X[i,j];
   con RowCon {i in ROWS}:
      sum {j in COLS} X[i,j] = 1;
   con ColCon {j in COLS}:
      sum {i in ROWS} X[i,j] = 1;

   set NSET = 1..10;
   num opt {NSET};
   num count {NSET};
   do n = NSET;
      put n=;
      solve with clp / findallsolns;
      opt[n] = _OBJ_;
      count[n] = _NSOL_;
      print X;
   end;
   print opt best20. count;
   print {i in NSET} (opt[i]^2) best20.;
quit;

/*
NOTE: PROCEDURE OPTMODEL used (Total process time):
      real time           1:29:56.01
      cpu time            1:29:52.43
*/
/*
[1] opt count 
1 0.0000 = 0 1 
2 1.4142 = sqrt(2) 2 
3 3.4142 = 2 + sqrt(2) 4 
4 6.3246 = sqrt(40) 4 
5 9.8863 16 
6 14.4407 8 
7 19.6251 64 
8 25.8040 16 
9 32.6103 256 
10 40.4134 32 
*/
/*
2^(n-1) if n is odd
2^(n/2) if n is even
*/
