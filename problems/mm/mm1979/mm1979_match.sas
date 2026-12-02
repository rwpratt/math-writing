proc optmodel printlevel=0;
   num n1 = 7, n2 = n1 + 1;
   set NSET = {n1,n2};
   set IJK {n in NSET} = {i in 0..n-1, j in 0..n-1, k in 0..n-1: i + j + k = n-1};
   set NODES {n in NSET} = 0..card(IJK[n])-1;
   num id init 0;
   num node_id {n in NSET, IJK[n]};
   num i_node {n in NSET, NODES[n]};
   num j_node {n in NSET, NODES[n]};
   num k_node {n in NSET, NODES[n]};
   str node_label {n in NSET, NODES[n]};
   num x {n in NSET, NODES[n]};
   num y {n in NSET, NODES[n]};

   set EDGES {n in NSET} = {u in NODES[n], v in NODES[n] diff {u}: u < v and (
      i_node[n,u] = i_node[n,v] or j_node[n,u] = j_node[n,v] or k_node[n,u] = k_node[n,v]
   )
   };

   var NumColors {n in NSET} integer >= 1 <= card(NODES[n]);
   var Color {n in NSET, NODES[n]} integer >= 0 <= card(NODES[n])-1;
   con Alldiff_i {n in NSET, i in 0..n-1}:
      alldiff({u in NODES[n]: i_node[n,u] = i} Color[n,u]);
   con Alldiff_j {n in NSET, j in 0..n-1}:
      alldiff({u in NODES[n]: j_node[n,u] = j} Color[n,u]);
   con Alldiff_k {n in NSET, k in 0..n-1}:
      alldiff({u in NODES[n]: k_node[n,u] = k} Color[n,u]);
   con UseColor {n in NSET, u in NODES[n]}:
      Color[n,u] + 1 <= NumColors[n];

   num mincount {n in NSET} = floor((n+1)/2);
   num maxcount {n in NSET} = ceil((n+1)/2);
*   con GccCon {n in NSET}:
      GCC({u in NODES[n]} Color[n,u], setof {k in 0..n-1} <k,mincount[n],maxcount[n]>);

   for {n in NSET} do;
      fix NumColors[n] = n;
      put n=;
      id = 0;
      for {<i,j,k> in IJK[n]} do;
         node_id[n,i,j,k] = id;
         i_node[n,id] = i;
         j_node[n,id] = j;
         k_node[n,id] = k;
         node_label[n,id] = '('||i||','||j||','||k||')';
         x[n,id] = (i + 2*j)/2;
         y[n,id] = sqrt(3)*i/2;
         id = id + 1;
      end;
      /* fix bottom row */
      for {u in 0..n-1} fix Color[n,u] = u;
   end;

   /* works for odd n */
   for {u in NODES[n1]} fix Color[n1,u] = mod(j_node[n1,u] + 2*i_node[n1,u], n1);

/*   var Surplus {NODES[n1]} integer >= 0 <= n2-1;*/
/*   var Slack   {NODES[n1]} integer >= 0 <= n2-1;*/
/*   num mapping {u in NODES[n1]} = node_id[n2,i_node[n1,u],j_node[n1,u],n2-1-i_node[n1,u]-j_node[n1,u]];*/
/*   con AbsCon {u in NODES[n1]}:*/
/*      Color[n1,u] - Color[n2,mapping[u]] = Surplus[u] - Slack[u];*/
/*   min TotalPerturbation = sum {u in NODES[n1]} (Surplus[u] + Slack[u]);*/

   var IsDiff {NODES[n1]} binary;
   num mapping {u in NODES[n1]} = node_id[n2,i_node[n1,u],j_node[n1,u],n2-1-i_node[n1,u]-j_node[n1,u]];
   con ReifyCon {u in NODES[n1]}:
      reify(IsDiff[u], Color[n1,u] ne Color[n2,mapping[u]]);
   min NumDiff = sum {u in NODES[n1]} IsDiff[u];

   /* perturb only the top of the n1 solution */
   fix Color[n2,card(NODES[n2])-3] = n2 - 1;

   solve with CLP / showprogress maxsolns=5;*findallsolns;

   for {s in 1.._NSOL_} do;
      for {n in NSET} do;
         create data node_data from [node]={u in NODES[n]} x[n,u] y[n,u] node_label[n,u] Color[n,u].sol[s];
         submit s n;
            title "s = &s, n = &n";
            proc sgplot data=node_data noautolegend aspect=1;
               scatter x=x y=y / datalabel=Color group=Color;
               xaxis display=none;
               yaxis display=none;
            run;
         endsubmit;
      end;
   end;
quit;

/*
NOTE: Problem generation will use 4 threads.
NOTE: The problem has 101 variables (0 free, 16 fixed).
NOTE: The problem has 4 binary and 97 integer variables.
NOTE: The problem has 78 linear constraints (57 LE, 21 EQ, 0 GE, 0 range).
NOTE: The problem has 198 linear constraint coefficients.
NOTE: The problem has 0 nonlinear constraints (0 LE, 0 EQ, 0 GE, 0 range).
NOTE: The problem has 44 predicate constraints.
NOTE: The OPTMODEL presolver is disabled for problems with predicates.
NOTE: Required number of solutions found (1).
NOTE: Minimal objective value found: 8.
...
NOTE: PROCEDURE OPTMODEL used (Total process time):
      real time           19:16.39
      cpu time            19:12.69
*/
