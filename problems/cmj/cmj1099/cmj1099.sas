/* College Mathematics Journal (March 2017), Problem 1099 */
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

   var IsBlue {NODES} binary;
   max NumBlue = sum {i in NODES} IsBlue[i];
   /* cannot have IsBlue[i] = 1 and IsBlue[j] = 1 */
   con Conflict {<i,j> in EDGES}:
      IsBlue[i] + IsBlue[j] <= 1;
   expand;

   solve;
   print IsBlue;
   print Conflict.body Conflict.ub;
   for {i in NODES: IsBlue[i].sol > 0.5}
      put i ({j in NEIGHBORS[i]: IsBlue[j].sol > 0.5});
   /* optimal is 8 */

   solve with clp / findallsolns;
   /* optimal is 8, attained by 5 solutions */

   solve with LP relaxint;* / algorithm=ip;
   print IsBlue IsBlue.dual;
   print Conflict.body Conflict.ub Conflict.dual;
   /* LP upper bound is 10 */
   /* IsBlue[i] = 1/2 for all i */

   /* find all (12) cycles of length 5 */
   set <num,num,num> ID_ORDER_NODE;
   set CYCLES init {};
   set NODES_c {CYCLES} init {};
   solve with network / 
      cycle=(mode=all_cycles minlength=5 maxlength=5) links=(include=EDGES) out=(cycles=ID_ORDER_NODE);
   for {<c,order,i> in ID_ORDER_NODE} do;
      CYCLES = CYCLES union {c};
      NODES_c[c] = NODES_c[c] union {i};
   end;
   con Cycle {c in CYCLES}:
      sum {i in NODES_c[c]} IsBlue[i] <= 2;
   solve with LP relaxint;* / algorithm=ip;
   print IsBlue IsBlue.dual;
   print Conflict.body Conflict.ub Conflict.dual;
   print Cycle.body Cycle.ub Cycle.dual;
   /* LP upper bound is 8 */
   /* Cycle[c].dual = 1/3 for all c */
quit;
