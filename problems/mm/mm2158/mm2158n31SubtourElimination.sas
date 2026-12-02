libname lib '.';

data fixed;
   input i j;
   datalines;
2 14
2 23
3 13
5 31
6 30
7 18
7 29
8 17
8 28
9 16
9 27
10 26
11 25
12 13
16 20
17 19
18 31
19 30
20 29
21 28
22 27
23 26
24 25
;

%let relobjgap = 1e-4;

%macro findConnectedComponents;
   put 'Finding connected components...';
   solve with network / concomp
      links=(include=EDGES_SOL) out=(concomp=component);
   COMPONENTS = setof {i in NODES} component[i];
   for {c in COMPONENTS} NODES_c[c] = {};
   for {i in NODES} do;
      ci = component[i];
      NODES_c[ci] = NODES_c[ci] union {i};
   end;
   num_components = _OROPTMODEL_NUM_['NUM_COMPONENTS'];
   if num_components > 1 then do;
      /* create subtour from each (small) component */
      for {c in COMPONENTS: card(NODES_c[c]) <= card(NODES)/2} do;
         put NODES_c[c]=;
         num_subtours = num_subtours + 1;
         SUBTOUR[num_subtours] = NODES_c[c];
         expand SubtourElimination[num_subtours];
      end;
   end;
%mend findConnectedComponents;

%macro findBiconnectedComponents;
   put 'Finding biconnected components...';
   solve with network / biconcomp
      links=(include=EDGES_SOL) out=(artpoints=ARTPOINTS);
%mend findBiconnectedComponents;

%macro findMinCut;
   put 'Finding minimum cut...';
   solve with network / mincut
      links=(weight=UseEdge) subgraph=(links=EDGES_SOL) out=(partitions=PARTITIONS);
%mend findMinCut;

%macro findBlossom;
   put 'Finding blossom...';
   solve with network / concomp
      links=(include=EDGES_SOL_FRAC) out=(concomp=component);
   COMPONENTS = setof {i in NODES_SOL_FRAC} component[i];
   for {c in COMPONENTS} NODES_c[c] = {};
   for {i in NODES_SOL_FRAC} do;
      ci = component[i];
      NODES_c[ci] = NODES_c[ci] union {i};
   end;
   /* find first component (if any) with odd number of teeth */
/*   is_blossom = 0;*/
/*   for {c in COMPONENTS} do;*/
/*      HANDLE_THIS = NODES_c[c];*/
/*      TEETH_THIS = {<i,j> in EDGES_SOL_ONE: card({i,j} inter HANDLE_THIS) = 1};*/
/*      if mod(card(TEETH_THIS), 2) = 1 then do;*/
/*         is_blossom = 1;*/
/*         leave;*/
/*      end;*/
/*   end;*/
/*   if is_blossom = 1 then do;*/
/*      do until (is_disjoint);*/
/*         is_disjoint = 1;*/
/*         for {<i1,j1> in TEETH_THIS, <i2,j2> in TEETH_THIS: i1 < i2 or (i1 = i2 and j1 < j2)} do;*/
/*            INTERSECTION = {i1,j1} inter {i2,j2} diff HANDLE_THIS;*/
/*            if card(INTERSECTION) = 1 then do;*/
/*               HANDLE_THIS = HANDLE_THIS union INTERSECTION;*/
/*               TEETH_THIS = TEETH_THIS diff {<i1,j1>,<i2,j2>};*/
/*               is_disjoint = 0;*/
/*               leave;*/
/*            end;*/
/*         end;*/
/*      end;*/
/*   end;*/
   /* find smallest component (if any) with odd number of teeth */
   is_blossom = 0;
   min_card = infinity;
   for {c in COMPONENTS} do;
      HANDLE_THIS = NODES_c[c];
      TEETH_THIS = {<i,j> in EDGES_SOL_ONE: card({i,j} inter HANDLE_THIS) = 1};
      if mod(card(TEETH_THIS), 2) = 1 then do;
         is_blossom = 1;
         do until (is_disjoint);
            is_disjoint = 1;
            for {<i1,j1> in TEETH_THIS, <i2,j2> in TEETH_THIS: i1 < i2 or (i1 = i2 and j1 < j2)} do;
               INTERSECTION = {i1,j1} inter {i2,j2} diff HANDLE_THIS;
               if card(INTERSECTION) = 1 then do;
                  HANDLE_THIS = HANDLE_THIS union INTERSECTION;
                  TEETH_THIS = TEETH_THIS diff {<i1,j1>,<i2,j2>};
                  is_disjoint = 0;
                  leave;
               end;
            end;
         end;
         card_this = card(HANDLE_THIS);
         if min_card > card_this then do;
            min_card = card_this;
            HANDLE_THIS_BEST = HANDLE_THIS;
            TEETH_THIS_BEST = TEETH_THIS;
         end;
      end;
   end;
   if is_blossom = 1 then do;
      HANDLE_THIS = HANDLE_THIS_BEST;
      TEETH_THIS = TEETH_THIS_BEST;
   end;
%mend findBlossom;

proc optmodel printlevel=0;
/*   profile stmtdepth=all;*/
   /* read the node location and demand data */
   set <num,num> EDGES;
   read data lib.mm2158n31links into EDGES=[from to];
   EDGES = EDGES diff {<1,8>,<2,7>,<5,20>,<6,19>,<7,9>,<13,23>};
   set NODES init union {<i,j> in EDGES} {i,j};

   /* define the edge cost as the rounded Euclidean distance */
   num cost {<i,j> in EDGES} = 1;*round(sqrt((x[i]-x[j])^2 + (y[i]-y[j])^2));

   /* UseEdge[i,j] = 1, if and only if edge (i,j) is traversed */
   var UseEdge {EDGES} binary;
   set <num,num> FIXED;
   read data fixed into FIXED=[i j];
   for {<i,j> in FIXED} fix UseEdge[i,j] = 1;

   /* minimize the total distance traversed */
   min TotalCost = sum {<i,j> in EDGES} cost[i,j] * UseEdge[i,j];

   /* each node uses two edges */
   con TwoMatching {i in NODES}:
      sum {<(i),j> in EDGES} UseEdge[i,j] + sum {<j,(i)> in EDGES} UseEdge[j,i] = 2;

   num num_subtours init 0;

   /* subset of nodes */
   set SUBTOUR {1..num_subtours};

   /* must use at least two edges across partition induced by SUBTOUR[s] */
*   con Subtour_elimination
      {s in 1..num_subtours}:
      sum {i in NODES diff SUBTOUR[s], j in SUBTOUR[s]: <i,j> in EDGES}
         UseEdge[i,j]
    + sum {i in SUBTOUR[s], j in NODES diff SUBTOUR[s]: <i,j> in EDGES}
         UseEdge[i,j]
   >= 2;
   /* sparser version using TwoMatching constraints */
   con SubtourElimination {s in 1..num_subtours}:
      sum {i in SUBTOUR[s], j in SUBTOUR[s]: <i,j> in EDGES} UseEdge[i,j]
   <= card(SUBTOUR[s]) - 1;

   /* blossom inequalities */
   num num_blossoms init 0;
   set HANDLE {1..num_blossoms};
   set <num,num> TEETH {1..num_blossoms};
   con Blossom {b in 1..num_blossoms}:
      sum {i in NODES diff HANDLE[b], j in HANDLE[b]: <i,j> in EDGES}
         UseEdge[i,j]
    + sum {i in HANDLE[b], j in NODES diff HANDLE[b]: <i,j> in EDGES}
         UseEdge[i,j]
/*    + sum {<ti,tj> in TEETH[b], <i,j> in EDGES: card({ti,tj} inter {i,j}) = 1} UseEdge[i,j]*/
    + sum {<ti,tj> in TEETH[b]} (
         sum {i in NODES diff {ti,tj}, j in {ti,tj}: <i,j> in EDGES} UseEdge[i,j]
       + sum {i in {ti,tj}, j in NODES diff {ti,tj}: <i,j> in EDGES} UseEdge[i,j]
      )
   >= 3 * card(TEETH[b]) + 1;

   /* declare sets and parameters needed for subtour elimination loop */
   num epsilon = 1e-4;
   num num_components;
   set <num,num> EDGES_SOL;
   num component {NODES};
   set COMPONENTS;
   set NODES_c {COMPONENTS};
   num ci;
   set ARTPOINTS;
   num artpoint;
   set <num,num> PARTITIONS;
   set NODES_SOL_FRAC;
   set <num,num> EDGES_SOL_FRAC;
   set <num,num> EDGES_SOL_ONE;
   set HANDLE_THIS;
   set <num,num> TEETH_THIS;
   set INTERSECTION;
   num is_blossom, is_disjoint;
   num card_this, min_card;
   set HANDLE_THIS_BEST;
   set <num,num> TEETH_THIS_BEST;

   num infinity = constant('BIG');
   num lower_bound, upper_bound;
   num best_lower_bound init 0;
   num best_upper_bound init infinity;
   num gap = (if best_lower_bound ne 0 and best_upper_bound < infinity
             then (best_upper_bound - best_lower_bound) / abs(best_lower_bound) 
             else .);

   num iter init 0;
   str type {1..iter};
   num blb {1..iter};
   num bub {1..iter};
   /* loop until optimality gap is small enough */
   do until (gap ne . and gap <= &relobjgap);
      /* concomp */
      do until (num_components = 1);
         put 'Solving LP master...';
/*         save mps mpsdata;*/
         solve with LP relaxint / logfreq=0 presolver=none basis=warmstart;
         put UseEdge[*]=;
         lower_bound = _OROPTMODEL_NUM_['OBJECTIVE'];
         best_lower_bound = max(best_lower_bound, lower_bound);
         put "BOUNDS: " best_lower_bound= best_upper_bound= gap=;
         iter = iter + 1;
         type[iter] = 'LP';
         blb[iter] = best_lower_bound;
         bub[iter] = best_upper_bound;
         create data bounds from [iter] lb=blb ub=bub type;
         /* plot LP solution */
         create data solution_data from [i j]=
            {<i,j> in EDGES: UseEdge[i,j].sol > epsilon}
            cost UseEdge group=(2-(UseEdge[i,j]>1-epsilon));
         EDGES_SOL = {<i,j> in EDGES: UseEdge[i,j].sol > epsilon};
         %findConnectedComponents;
      end;
      /* biconcomp */
      %findBiconnectedComponents;
      if card(ARTPOINTS) > 0 then do;
         for {i in ARTPOINTS} do;
            artpoint = i;
            leave;
         end;
         put artpoint=;
         EDGES_SOL = {<i,j> in EDGES_SOL: artpoint not in {i,j}};
         %findConnectedComponents;
         continue;
      end;
      /* mincut */
      EDGES_SOL = {<i,j> in EDGES: UseEdge[i,j].sol > epsilon};
      %findMinCut;
      if _OROPTMODEL_NUM_['OBJECTIVE'] <= 2 - 2 * epsilon then do;
         num_subtours = num_subtours + 1;
         SUBTOUR[num_subtours] = slice(<1,*>, PARTITIONS);
         continue;
      end;
      /* fast blossoms (odd-component heuristic) */
      EDGES_SOL_FRAC = {<i,j> in EDGES_SOL: UseEdge[i,j].sol < 1 - epsilon};
      NODES_SOL_FRAC = union {<i,j> in EDGES_SOL_FRAC} {i,j};
      EDGES_SOL_ONE = EDGES_SOL diff EDGES_SOL_FRAC;
      %findBlossom;
      if is_blossom = 1 then do;
         if card(TEETH_THIS) = 1 then do;
            num_subtours = num_subtours + 1;
            SUBTOUR[num_subtours] = HANDLE_THIS;
            continue;
         end;
         else do;
            num_blossoms = num_blossoms + 1;
            HANDLE[num_blossoms] = HANDLE_THIS;
            TEETH[num_blossoms] = TEETH_THIS;
            continue;
         end;
      end;
      /* MILP with stopping criterion */
      put 'Solving MILP master with relobjgap...';
      solve with MILP / relobjgap=0.1 target=(best_lower_bound) primalin;
      lower_bound = _OROPTMODEL_NUM_['BEST_BOUND'];
      best_lower_bound = max(best_lower_bound, lower_bound);
      EDGES_SOL = {<i,j> in EDGES: UseEdge[i,j].sol > epsilon};
      %findConnectedComponents;
      upper_bound = _OBJ_.sol;
      if num_components = 1 and best_upper_bound > upper_bound then do;
         best_upper_bound = upper_bound;
      end;
      put "BOUNDS: " best_lower_bound= best_upper_bound= gap=;
      iter = iter + 1;
      type[iter] = 'MILP_gap';
      blb[iter] = best_lower_bound;
      bub[iter] = best_upper_bound;
      create data bounds from [iter] lb=blb ub=bub type;
      /* plot MILP solution */
      create data solution_data from [i j]=
         {<i,j> in EDGES: UseEdge[i,j].sol > epsilon}
         cost UseEdge;
      if num_components > 1 then continue;
      /* MILP to optimality */
      put 'Solving MILP master...';
      solve with MILP / relobjgap=&relobjgap target=(best_lower_bound) primalin;
      lower_bound = _OROPTMODEL_NUM_['BEST_BOUND'];
      best_lower_bound = max(best_lower_bound, lower_bound);
      EDGES_SOL = {<i,j> in EDGES: UseEdge[i,j].sol > epsilon};
      %findConnectedComponents;
      upper_bound = _OBJ_.sol;
      if num_components = 1 and best_upper_bound > upper_bound then do;
         best_upper_bound = upper_bound;
      end;
      put "BOUNDS: " best_lower_bound= best_upper_bound= gap=;
      iter = iter + 1;
      type[iter] = 'MILP_opt';
      blb[iter] = best_lower_bound;
      bub[iter] = best_upper_bound;
      create data bounds from [iter] lb=blb ub=bub type;
      /* plot MILP solution */
      create data solution_data from [i j]=
         {<i,j> in EDGES: UseEdge[i,j].sol > epsilon}
         cost UseEdge;
   end;
quit;
title;

proc sgplot data=bounds(firstobs=2);
   scatter x=iter y=lb / group=type;* grouporder=ascending;
   series x=iter y=lb;
run;

proc sgplot data=bounds(where=(ub < constant('BIG')));
   scatter x=iter y=lb / group=type;* grouporder=ascending;
   series x=iter y=lb;
   series x=iter y=ub;
run;
