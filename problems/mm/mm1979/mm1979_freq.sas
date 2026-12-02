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

   set COLORS = setof {u in NODES} Color[u].sol;
   num freq {NODES, COLORS} init 0;
   num max_freq {NODES} init 0;
   num argmax_freq {NODES};
   num c_this;
   do n = 6 to 6;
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
      fix Color[20] = 2;
      fix Color[14] = 0;
      fix Color[15] = 5;
      solve with CLP / varselect=FIFO allsolns showprogress;
/*      for {u in NODES} Color[u] = (sum {s in 1.._NSOL_} Color[u].sol[s]) / _NSOL_;*/
      /* number of times node u is color c among all solutions */
      for {s in 1.._NSOL_, u in NODES} do;
         c_this = Color[u].sol[s];
         freq[u,c_this] = freq[u,c_this] + 1;
         if max_freq[u] < freq[u,c_this] then do;
            max_freq[u] = freq[u,c_this];
            argmax_freq[u] = c_this;
         end;
      end;
      print freq;
      for {u in NODES} Color[u] = argmax_freq[u];
      create data node_data from [node] x y node_label Color;
      submit n;
         title "n = &n";
         proc sgplot data=node_data noautolegend aspect=1;
            scatter x=x y=y / datalabel=Color group=Color;
            xaxis display=none;
            yaxis display=none;
         run;
      endsubmit;
   end;
quit;
