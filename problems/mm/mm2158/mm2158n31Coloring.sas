libname lib '.';

proc optmodel;
   set <num,num> EDGES;
   read data lib.mm2158n31links into EDGES=[from to];
/*   EDGES = EDGES diff {<6,19>,<1,8>};*/
   set NODES init union {<i,j> in EDGES} {i,j};
   set COLORS = 1..card(NODES);

   for {<i,j> in EDGES} put (i||' -- '||j);

   var UseColor {COLORS} binary;
   var IsNodeColor {NODES, COLORS} binary;
   min NumUsedColors = sum {c in COLORS} UseColor[c];
   con OneColorPerNode {i in NODES}:
      sum {c in COLORS} IsNodeColor[i,c] = 1;
   con Conflict {<i,j> in EDGES, c in COLORS}:
      IsNodeColor[i,c] + IsNodeColor[j,c] <= UseColor[c];

   solve;
   print {c in COLORS: UseColor[c].sol > 0.5} UseColor;
   for {c in COLORS: UseColor[c].sol > 0.5} put ({i in NODES: IsNodeColor[i,c].sol > 0.5});
quit;
