libname lib '.';

proc optmodel;
   set <num,num> EDGES;
   read data lib.mm2158n31links into EDGES=[from to];
   EDGES = EDGES diff {<1,8>,<2,7>,<5,20>,<6,19>,<7,9>,<13,23>};
   set NODES init union {<i,j> in EDGES} {i,j};
   NODES = 1..card(NODES);

   set PAIRS = {i in NODES, j in NODES: i < j};
   num d {PAIRS};
   num diameter = max {<i,j> in PAIRS} d[i,j];
   solve with network / shortpath nodes=(include=NODES) links=(include=EDGES) out=(spweights=d);
   print d;
   put diameter=;
   put ({<i,j> in PAIRS: d[i,j] = diameter})=;

   set <num,num,num,num,num> PATHSNODES; /* source, sink, path id, order, node */
   num source, sink;
   set SOURCES = {source};
   set SINKS = {sink};
   source = 7;
   sink = 17;
/*   source = 18;*/
/*   sink = 19;*/
/*   source = 19;*/
/*   sink = 29;*/
   solve with network / path=(source=SOURCES sink=SINKS) links=(include=EDGES) out=(pathsnodes=PATHSNODES);
   set PATHS init {};
   set NODES_p {PATHS} init {};
   for {<s,t,p,o,i> in PATHSNODES} do;
      PATHS = PATHS union {p};
      NODES_p[p] = NODES_p[p] union {i};
   end;

   /* find two node-disjoint s-t paths to cover as many nodes as possible */
   var UsePath {PATHS} binary;
   var UseNode {NODES} binary;
   max NumUsedNodes = sum {i in NODES} UseNode[i];
   con TwoPaths:
      sum {p in PATHS} UsePath[p] = 2;
   con Disjoint {i in NODES diff {source,sink}}:
      sum {p in PATHS: i in NODES_p[p]} UsePath[p] = UseNode[i];

   solve;* relaxint;
   /* all 3 source-sink pairs yield LP upper bound 30.75 < card(NODES) */
   for {p in PATHS: UsePath[p].sol > 0.5} put NODES_p[p];
   put ({i in NODES: UseNode[i].sol < 0.5})=;
quit;
