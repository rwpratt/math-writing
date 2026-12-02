proc optmodel printlevel=0;
   num n;
   set IJK = {i in 0..n-1, j in 0..n-1, k in 0..n-1: i + j + k = n-1};
   set NODES = 0..card(IJK)-1;
   num id init 0;
   num node_id {IJK};
   num i_node {NODES};
   num j_node {NODES};
   num k_node {NODES};
   str node_label {NODES};
   num x {NODES};
   num y {NODES};

   set EDGES = {u in NODES, v in NODES diff {u}: u < v and (
      i_node[u] = i_node[v] or j_node[u] = j_node[v] or k_node[u] = k_node[v]
   )
   };

   var NumColors integer >= 1 <= card(NODES);
   var Color {NODES} integer >= 0 <= card(NODES)-1;
   con Alldiff_i {i in 0..n-1}:
      alldiff({u in NODES: i_node[u] = i} Color[u]);
   con Alldiff_j {j in 0..n-1}:
      alldiff({u in NODES: j_node[u] = j} Color[u]);
   con Alldiff_k {k in 0..n-1}:
      alldiff({u in NODES: k_node[u] = k} Color[u]);
   con UseColor {u in NODES}:
      Color[u] + 1 <= NumColors;

   num mincount = floor((n+1)/2);
   num maxcount = ceil((n+1)/2);
   con GccCon:
      GCC(Color, setof {k in 0..n-1} <k,mincount,maxcount>);

   do n = 6 to 8 by 2;
      fix NumColors = n;
      put n=;
      id = 0;
      for {<i,j,k> in IJK} do;
         node_id[i,j,k] = id;
         i_node[id] = i;
         j_node[id] = j;
         k_node[id] = k;
         node_label[id] = '('||i||','||j||','||k||')';
         x[id] = (i + 2*j)/2;
         y[id] = sqrt(3)*i/2;
         id = id + 1;
      end;
      unfix Color;
      /* fix bottom row */
      for {u in 0..n-1} fix Color[u] = u;
      solve with CLP / varselect=FIFO allsolns showprogress;
      create data ('soldata'||n) from [s]=(1.._NSOL_) {u in NODES} <col('C'||u)=Color[u].sol[s]>;
   end;
quit;
