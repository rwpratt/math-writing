/* Mathematics Magazine Problem 2175 */

/* find nontrivial black-white coloring of n x n grid so that every W-pentomino has even number of black cells */

proc optmodel;* sessref=sascas1;
   num numRows = 5;
   num numCols = numRows;
/*   num numCols = 4;*/
   call symputx('aspect', numRows/numCols);
   set ROWS = 1..numRows;
   set COLS = 1..numCols;
   set CELLS = ROWS cross COLS;
   num numPentominoes;
/*   set PENTOMINOES = 1..numPentominoes;*/
   set PENTOMINOES init {};
   set <num,num> CELLS_p {PENTOMINOES};
   set PENTOMINOES_ij {CELLS} init {};

   var IsBlack {CELLS} binary;
/*   var IsBlack {CELLS} >= 0 <= 1;*/
   var Quotient {PENTOMINOES} >= 0 <= 2 integer;
/*   var IsQuotient {PENTOMINOES, 0..2} binary;*/
/*   con OneQuotient {p in PENTOMINOES}:*/
/*      sum {q in 0..2} IsQuotient[p,q] = 1;*/
/*   impvar Quotient {p in PENTOMINOES} =*/
/*      sum {q in 0..2} q * IsQuotient[p,q];*/
/*   var Remainder {PENTOMINOES} binary;*/

/*   con Even {p in PENTOMINOES}:*/
/*      sum {<i,j> in CELLS_p[p]} IsBlack[i,j] = 2*Quotient[p] + Remainder[p];*/
   con Even {p in PENTOMINOES}:
      sum {<i,j> in CELLS_p[p]} IsBlack[i,j] = 2*Quotient[p];
*   con Odd {p in PENTOMINOES}:
      sum {<i,j> in CELLS_p[p]} IsBlack[i,j] = 2*Quotient[p] + 1;
*   con EvenAggregate:
      sum {p in PENTOMINOES}
      sum {<i,j> in CELLS_p[p]} IsBlack[i,j] 
      = 
      sum {p in PENTOMINOES}
      2*Quotient[p];
*   con EvenAggregate {m in 0..31}:
      sum {p in PENTOMINOES: mod(p,32) = m}
      sum {<i,j> in CELLS_p[p]} IsBlack[i,j] 
      = 
      sum {p in PENTOMINOES: mod(p,32) = m}
      2*Quotient[p];
/*   var Surplus {PENTOMINOES} >= 0;*/
/*   var Slack {PENTOMINOES} >= 0;*/
/*   min Infeasibility = sum {p in PENTOMINOES} (Surplus[p] + Slack[p]);*/
/*   con Even {p in PENTOMINOES}:*/
/*      sum {<i,j> in CELLS_p[p]} IsBlack[i,j] = 2*Quotient[p] + Surplus[p] - Slack[p];*/
*   con AtMostFour {p in PENTOMINOES}:
      sum {<i,j> in CELLS_p[p]} IsBlack[i,j] <= 4;
   con Bichromatic:
      1 <= sum {<i,j> in CELLS} IsBlack[i,j] <= card(CELLS) - 1;

/*   drop Bichromatic;*/
*   min NumOddPentominoes = sum {p in PENTOMINOES} Remainder[p];
   max NumBlack = sum {<i,j> in CELLS} IsBlack[i,j];

   numPentominoes = 0;

   for {i in ROWS: i+2 in ROWS} do;
      for {j in COLS: j+2 in COLS} do;
         numPentominoes = numPentominoes + 1;
         PENTOMINOES = PENTOMINOES union {numPentominoes};
         CELLS_p[numPentominoes] = {<i,j>,<i+1,j>,<i+1,j+1>,<i+2,j+1>,<i+2,j+2>};
         numPentominoes = numPentominoes + 1;
         PENTOMINOES = PENTOMINOES union {numPentominoes};
         CELLS_p[numPentominoes] = {<i,j>,<i,j+1>,<i+1,j+1>,<i+1,j+2>,<i+2,j+2>};
         numPentominoes = numPentominoes + 1;
         PENTOMINOES = PENTOMINOES union {numPentominoes};
         CELLS_p[numPentominoes] = {<i+2,j>,<i+1,j>,<i+1,j+1>,<i,j+1>,<i,j+2>};
         numPentominoes = numPentominoes + 1;
         PENTOMINOES = PENTOMINOES union {numPentominoes};
         CELLS_p[numPentominoes] = {<i+2,j>,<i+2,j+1>,<i+1,j+1>,<i+1,j+2>,<i,j+2>};
      end;
   end;
/*   for {p in PENTOMINOES} print {<i,j> in CELLS} (<i,j> in CELLS_p[p]);*/
   for {p in PENTOMINOES, <i,j> in CELLS_p[p]} PENTOMINOES_ij[i,j] = PENTOMINOES_ij[i,j] union {p};
   print {<i,j> in CELLS} (card(PENTOMINOES_ij[i,j]));

/*   numPentominoes = floor(numPentominoes/1.5);*/
/*   PENTOMINOES = {2,5,8,10,11,12,14,17} union 20..27 union 29..48;*/
/*   PENTOMINOES = 2..4 union 6..8 union 10..12 union 14..16 union 18..20 union 22..24 union 26..28 union 30..32;*/

/*   for {<i,j> in {<1,1>,<1,2>}} fix IsBlack[i,j] = 1;*/
/*   for {i in ROWS inter COLS} fix IsBlack[i,i] = 0;*/
   
/*   set EDGES = {p in PENTOMINOES, q in PENTOMINOES: p < q and card(CELLS_p[p] inter CELLS_p[q]) = 4};*/
/*   put EDGES=;*/
/*   num component {PENTOMINOES};*/
/*   solve with network / concomp links=(include=EDGES) out=(concomp=component);*/
/*   print component;*/

   set NODES init {};
   num id init 0;
   num nodeId {CELLS};
   num iNode {NODES};
   num jNode {NODES};
   for {<i,j> in CELLS} do;
      NODES = NODES union {id};
      nodeId[i,j] = id;
      iNode[id] = i;
      jNode[id] = j;
      id = id + 1;
   end;
   print nodeId;
   set <num,num> EDGES init {};
   set <num,num> SYMDIFF;
   num from, to;
   for {p in PENTOMINOES, q in PENTOMINOES: p < q and card(CELLS_p[p] inter CELLS_p[q]) = 4} do;
      SYMDIFF = CELLS_p[p] symdiff CELLS_p[q];
      put SYMDIFF=;
      for {<i,j> in SYMDIFF} do;
         from = nodeId[i,j];
         SYMDIFF = SYMDIFF diff {<i,j>};
         leave;
      end;
      for {<i,j> in SYMDIFF} do;
         to = nodeId[i,j];
         leave;
      end;
      put from= to=;
      EDGES = EDGES union {<from,to>};
   end;
   put EDGES=;
   num component {NODES};
   solve with network / concomp links=(include=EDGES) out=(concomp=component);
   print component;
   create data plotdata from [node] iNode jNode;
   create data sganno from [tail head]=EDGES 
      function='line' drawspace='datavalue'
      x1=jNode[tail] y1=iNode[tail] x2=jNode[head] y2=iNode[head];
   submit;
      proc sgplot data=plotdata aspect=&aspect noautolegend noborder sganno=sganno;
         text x=jNode y=iNode text=node;
         xaxis display=none;
         yaxis display=none reverse;
      run;
   endsubmit;

   solve;
/*   solve relaxint;*/
/*   solve with milp / iis=1;*/
/*   expand / iis;*/
/*   solve with clp;*/
/*   solve with milp / maxpoolsols=1000 soltype=best;*/
/*   put _NSOL_=;*/
/*   print IsBlack;*/
/*   print Quotient Remainder;*/
   create data plotdata from [i j]=CELLS sol=IsBlack;*=(round(IsBlack[i,j]));
   submit;
      proc sgplot data=plotdata aspect=&aspect noautolegend noborder;
         heatmapparm x=j y=i colorresponse=sol / colormodel=(white black) outline;
         xaxis display=none;
         yaxis display=none reverse;
      run;
   endsubmit;
quit;

/* all even if n in {3,4,5} */
/* at least two odd if n >= 6 */
