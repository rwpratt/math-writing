/* Mathematics Magazine Problem 2158 (March 2023) */

/* part a: arrange 1..15 in a row (add dummy 0 and find cycle) */
proc optmodel;
   num n = 15;
   set SQUARES = setof {k in 1..n} k^2;
   put SQUARES=;
   set NODES = 0..n;
   set LINKS = {i in NODES, j in NODES: i < j and (i = 0 or i+j in SQUARES)};
   put LINKS=;

   set <num,num> TOUR;
   solve with network / tsp links=(include=LINKS) out=(tour=TOUR);
   put TOUR=;

   set <num,num,num,num> CYCLESLINKS; /* cycle, order, from, to */
   solve with network / cycle=(minlength=(n+1) maxcycles=10) links=(include=LINKS) out=(cycleslinks=CYCLESLINKS);
   for {<c,o,i,j> in CYCLESLINKS} put c o i j;
quit;

/* part b: find smallest positive n with 1..n in a cycle */
proc optmodel printlevel=0;
   num n init 1;
   set SQUARES = setof {k in 1..n} k^2;
   set NODES = 1..n;
   set LINKS = {i in NODES, j in NODES: i < j and i+j in SQUARES};
   set NEIGHBORS {i in NODES} = slice(<i,*>, LINKS) union slice(<*,i>, LINKS);
   num degree {i in NODES} = card(NEIGHBORS[i]);
   num min_degree = min {i in NODES} degree[i];

   num component {NODES};
   num bicomponent {LINKS};
   set ARTPOINTS;
   set <num,num> PARTITIONS; /* cut id, node */
   set <num,num> TOUR;
   set <num,num,num,num> CYCLESLINKS; /* cycle id, order, from, to */

   num isSmallDegree {1..n, NODES} init 0;

   do until (_OROPTMODEL_NUM_['NUM_CYCLES'] > 0);
      n = n + 1;
      put n=;
      put LINKS=;
      for {<i,j> in LINKS} put (i||' -- '||j||';');
      create data LinksData from [from to]=LINKS;
      if card(NODES) > card(LINKS) then put 'Not enough links.';
      solve with network / concomp nodes=(include=NODES) links=(include=LINKS) out=(concomp=component);
      if _OROPTMODEL_NUM_['NUM_COMPONENTS'] > 1 then do;
         put 'Disconnected';
         put component[*];
      end;
      solve with network / biconcomp nodes=(include=NODES) links=(include=LINKS) out=(biconcomp=bicomponent artpoints=ARTPOINTS);
      put bicomponent[*];
      put ARTPOINTS=;
      put min_degree=;
      if min_degree < 2 then do;
         for {i in NODES: degree[i] = min_degree} do;
            put NEIGHBORS[i]=;
            leave;
         end;
      end;
      for {i in NODES} isSmallDegree[n,i] = (degree[i] < 2);
      solve with network / mincut nodes=(include=NODES) links=(include=LINKS) out=(partitions=PARTITIONS);
      if _OROPTMODEL_NUM_['OBJECTIVE'] < 2 then put (slice(<1,*>,PARTITIONS))=;
      solve with network / tsp nodes=(include=NODES) links=(include=LINKS) out=(tour=TOUR);
      solve with network / cycle=(minlength=(n) maxcycles=10) nodes=(include=NODES) links=(include=LINKS) out=(cycleslinks=CYCLESLINKS);
      put;
   end;
   put TOUR=;
   for {<c,o,i,j> in CYCLESLINKS} put c o i j;
   create data isSmallDegree(rename=(nn=n)) from [nn i] isSmallDegree;
quit;

proc optmodel;
   set <num,num> NSET_NODES;
   read data isSmallDegree(where=(IsSmallDegree=1)) into NSET_NODES=[n i];
   set NSET = setof {<n,i> in NSET_NODES} n;
   set NODES = setof {<n,i> in NSET_NODES} i;

   var UseNode {NODES} binary;
   min NumUsedNodes = sum {i in NODES} UseNode[i];
   con Cover {n in NSET}:
      sum {<(n),i> in NSET_NODES} UseNode[i] >= 1;

   solve;
   put ({i in NODES: UseNode[i].sol > 0.5})=;
quit;

/* remove nodes in decreasing order of betweenness centrality */
data sascas1.LinksData;
   set LinksData;
run;
proc network Links=sascas1.LinksData(where=((from ne 6 or to ne 19) and (from ne 1 or to ne 8))) outnodes=sascas1.outNodes3;
   centrality between=unweight;
run;
proc optmodel;
   set <num,num> LINKS;
   read data LinksData into LINKS=[from to];
   LINKS = LINKS diff {<6,19>,<1,8>};
   set NODES init union {<i,j> in LINKS} {i,j};
*   NODES = NODES diff {5,3,4,21,6,22,2,7,23,28,15};*,1,8,13,14};
   solve with network / concomp links=(include=LINKS) subgraph=(nodes=NODES);

   set NEIGHBORS {i in NODES} = slice(<i,*>, LINKS) union slice(<*,i>, LINKS);
   num degree {i in NODES} = card(NEIGHBORS[i]);
   num min_degree = min {i in NODES} degree[i];
   print degree;
   put ({i in NODES: degree[i] = 2});

/*   set PAIRS = {i in NODES, j in NODES: i < j};*/
/*   num d {PAIRS};*/
/*   num diameter = max {<i,j> in PAIRS} d[i,j];*/
/*   solve with network / shortpath nodes=(include=NODES) links=(include=LINKS) out=(spweights=d);*/
/*   print d;*/
/*   put diameter=;*/

   var IsLink {LINKS} binary;
   con TwoMatch {k in NODES}:
      sum {<i,j> in LINKS: k in {i,j}} IsLink[i,j] = 2;
   solve noobj;
   set SUPPORT = {<i,j> in LINKS: IsLink[i,j].sol > 0.5};
   put SUPPORT=;
   solve with network / concomp links=(include=SUPPORT);
quit;

data Links;
   input i j;
   datalines;
1 3
1 15
1 24
3 6
3 13
12 13
3 22
4 5
4 12
4 21
5 11
5 31187292016927
22 31187292016927
6 10
6 301917828
21 301917828
10 15
10 26232
14 26232
11 14
11 25
24 25
12 24
14 22
15 21
;

proc optmodel;
   set <num,num> LINKS;
   read data Links into LINKS=[i j];
   set <num,num> PARTITIONS; /* cut id, node */
   set NODES = union {<i,j> in LINKS} {i,j};
   num n = card(NODES);
   set <num,num,num,num> CYCLESLINKS; /* cycle id, order, from, to */

   solve with network / mincut links=(include=LINKS) out=(partitions=PARTITIONS);
   if _OROPTMODEL_NUM_['OBJECTIVE'] < 2 then put (slice(<1,*>,PARTITIONS))=;

   solve with network / cycle=(minlength=(n) maxcycles=10) nodes=(include=NODES) links=(include=LINKS) out=(cycleslinks=CYCLESLINKS);
   for {<c,o,i,j> in CYCLESLINKS} put c o i j;
quit;
