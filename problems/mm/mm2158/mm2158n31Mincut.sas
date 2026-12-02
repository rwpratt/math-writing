libname lib '.';

proc optmodel printlevel=0;
   set <num,num> EDGES;
   read data lib.mm2158n31links into EDGES=[from to];
   EDGES = EDGES diff {<1,8>,<2,7>,<5,20>,<6,19>,<7,9>,<13,23>};
   set NODES init union {<i,j> in EDGES} {i,j};
   NODES = 1..card(NODES);

   /* find one minimum s-t cut for each s-t pair */
/*   set PAIRS = {s in NODES, t in NODES: s < t};*/
/*   set <num,num,num> CUTSETS init {};*/
/*   set CUTS = setof {<c,i,j> in CUTSETS} c;*/
/*   set <num,num> FORCED_EDGES init {};*/
/*   num source, sink;*/
/*   set SOURCES = {source};*/
/*   set SINKS = {sink};*/
/*   for {<s,t> in PAIRS} do;*/
/*      put s= t=;*/
/*      source = s;*/
/*      sink = t;*/
/*      solve with network / mincut=(source=SOURCES sink=SINKS maxweight=2) nodes=(include=NODES) links=(include=EDGES) out=(cutsets=CUTSETS);*/
/*      for {c in CUTS} do;*/
/*         put c=;*/
/*         put (slice(<c,*,*>,CUTSETS))=;*/
/*         FORCED_EDGES = FORCED_EDGES union slice(<c,*,*>,CUTSETS);*/
/*      end;*/
/*   end;*/
/*   put (card(FORCED_EDGES))=;*/
/*   put FORCED_EDGES=;*/

   /* find up to 100 minimum cuts (no specified source or sink) */
   set <num,num,num> CUTSETS init {};
   set CUTS = setof {<c,i,j> in CUTSETS} c;
   set <num,num> FORCED_EDGES init {};
   solve with network / mincut=(maxweight=2 maxcuts=100) nodes=(include=NODES) links=(include=EDGES) out=(cutsets=CUTSETS);
   for {c in CUTS} do;
      put c=;
      put (slice(<c,*,*>,CUTSETS))=;
      FORCED_EDGES = FORCED_EDGES union slice(<c,*,*>,CUTSETS);
   end;
   put (card(FORCED_EDGES))=;
   put FORCED_EDGES=;
quit;
