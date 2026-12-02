proc optmodel printlevel=0;
   num n = 4; /* n >= 4 and mod(n,3) ne 0 */
   set ROWS = 0..n-1;
   set COLS = ROWS;
   set CELLS = ROWS cross COLS;
   num numTrominoes init 0;
   set TROMINOES = 1..numTrominoes;
   set <num,num> CELLS_t {TROMINOES} init {};
   set TROMINOES_ij {CELLS} init {};
   set <num,num> CELLS_THIS;
   /* horizontal */
   for {i in ROWS} do;
      for {j in COLS: j+2 in COLS} do;
         numTrominoes = numTrominoes + 1;
         CELLS_THIS = {i} cross j..j+2;
         CELLS_t[numTrominoes] = CELLS_THIS;
         for {<ii,jj> in CELLS_THIS} TROMINOES_ij[ii,jj] = TROMINOES_ij[ii,jj] union {numTrominoes};
      end;
   end;
   /* vertical */
   for {j in COLS} do;
      for {i in ROWS: i+2 in ROWS} do;
         numTrominoes = numTrominoes + 1;
         CELLS_THIS = i..i+2 cross {j};
         CELLS_t[numTrominoes] = CELLS_THIS;
         for {<ii,jj> in CELLS_THIS} TROMINOES_ij[ii,jj] = TROMINOES_ij[ii,jj] union {numTrominoes};
      end;
   end;

   var IsTromino {TROMINOES} >= 0 integer;
   num iThis, jThis;
*   con Partition {<i,j> in CELLS diff {<iThis,jThis>}}:
      sum {t in TROMINOES_ij[i,j]} IsTromino[t] = 1;
   var Slack {CELLS diff {<iThis,jThis>}} >= 0;
   min Infeasibility = sum {<i,j> in CELLS diff {<iThis,jThis>}} Slack[i,j];
   con Partition {<i,j> in CELLS diff {<iThis,jThis>}}:
      sum {t in TROMINOES_ij[i,j]} IsTromino[t] + Slack[i,j] = 1;

   num feasible {CELLS} init .;
   num sol {CELLS};
   num count;
   for {<i,j> in CELLS: i <= j <= ceil(n/2)-1} do;
      iThis = i;
      jThis = j;
      put iThis= jThis=;
/*      solve noobj;*/
      solve;
/*      if _NSOL_ > 0 then do;*/
      if Infeasibility < 1e-3 then do;
         feasible[i,j] = 1;
         count = 0;
         sol[iThis,jThis] = .;
         for {t in TROMINOES: IsTromino[t].sol > 0.5} do;
            count = count + 1;
            for {<ii,jj> in CELLS_t[t]} sol[ii,jj] = count;
         end;
         print sol;
      end;
      else do;
         feasible[i,j] = 0;
/*         solve noobj relaxint;*/
         solve relaxint;* with lp / algorithm=ip crossover=0;
         print Slack;
         print Partition.dual;
      end;
   end;
   print feasible;
quit;
