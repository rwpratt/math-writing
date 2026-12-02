proc optmodel;
   /* read the node location and demand data */
   set <num,num> EDGES;
   read data lib.mm2158n31links into EDGES=[from to];
/*   EDGES = EDGES diff {<1,8>,<2,7>,<5,20>,<6,19>,<7,9>,<13,23>};*/
   set NODES init union {<i,j> in EDGES} {i,j};

   /* UseEdge[i,j] = 1, if and only if edge (i,j) is traversed */
   var UseEdge {EDGES} binary;
/*   set <num,num> FIXED;*/
/*   read data fixed into FIXED=[i j];*/
/*   for {<i,j> in FIXED} fix UseEdge[i,j] = 1;*/

   /* each node uses two edges */
   con TwoMatching {i in NODES}:
      sum {<(i),j> in EDGES} UseEdge[i,j] + sum {<j,(i)> in EDGES} UseEdge[j,i] = 2;

/*   solve noobj with milp / maxpoolsols=100 soltype=best;*/
   solve with clp / findallsolns;
   put _NSOL_=;

   set SUPPORT {s in 1.._NSOL_} = {<i,j> in EDGES: UseEdge[i,j].sol[s] > 0.5};
   put (inter {s in 1.._NSOL_} SUPPORT[s])=;
   put (SUPPORT[1] diff SUPPORT[2])=;
   put (SUPPORT[2] diff SUPPORT[1])=;

/*   fix UseEdge[1,3] = 1;*/
/*   fix UseEdge[4,12] = 0;*/
   fix UseEdge[1,15] = 0;
   solve relaxint with lp / iis=1;
   expand / iis;
quit;
